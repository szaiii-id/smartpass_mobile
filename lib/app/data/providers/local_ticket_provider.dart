import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_sqlcipher/sqflite.dart' as sqflite;

import '../models/event_model.dart';
import '../models/ticket_model.dart';

typedef TicketDbOpen = Future<sqflite.Database> Function(
  String path, {
  required String password,
  required int version,
  required sqflite.OnDatabaseCreateFn onCreate,
});

typedef TicketDbDelete = Future<void> Function(String path);

Future<String> _defaultDatabasesPath() => sqflite.getDatabasesPath();

Future<void> _defaultDeleteDatabase(String path) =>
    sqflite.deleteDatabase(path);

Future<sqflite.Database> _openEncryptedDatabase(
  String path, {
  required String password,
  required int version,
  required sqflite.OnDatabaseCreateFn onCreate,
}) {
  return sqflite.openDatabase(
    path,
    password: password,
    version: version,
    onCreate: onCreate,
  );
}

/// Offline cache for the ticket wallet. It stores only what the UI needs to
/// render the QR code and event summary without a network connection.
///
/// The database is encrypted with SQLCipher; its random key lives in the
/// platform keystore-backed secure storage, never in the APK or the DB file.
///
/// The path, open and delete operations are injectable so unit tests can run
/// the real schema and queries through `sqflite_common_ffi` without the native
/// SQLCipher plugin.
class LocalTicketProvider {
  LocalTicketProvider({
    FlutterSecureStorage? secureStorage,
    Future<String> Function()? databasesPath,
    TicketDbOpen? openDatabase,
    TicketDbDelete? deleteDatabase,
  }) : _secureStorage = secureStorage ?? const FlutterSecureStorage(),
       _databasesPath = databasesPath ?? _defaultDatabasesPath,
       _openDatabase = openDatabase ?? _openEncryptedDatabase,
       _deleteDatabase = deleteDatabase ?? _defaultDeleteDatabase;

  static const _dbName = 'smartpass_secure.db';
  static const _legacyDbName = 'smartpass.db';
  static const _keyName = 'local_ticket_db_key';

  final FlutterSecureStorage _secureStorage;
  final Future<String> Function() _databasesPath;
  final TicketDbOpen _openDatabase;
  final TicketDbDelete _deleteDatabase;

  sqflite.Database? _database;
  Future<sqflite.Database>? _opening;

  Future<sqflite.Database> get _db {
    final existing = _database;
    if (existing != null) return Future.value(existing);
    // Concurrent callers share one open attempt instead of racing on the
    // same database file.
    return _opening ??= _openDatabaseFile()
        .then((database) {
          _database = database;
          return database;
        })
        .whenComplete(() => _opening = null);
  }

  Future<sqflite.Database> _openDatabaseFile() async {
    final directory = await _databasesPath();
    final path = p.join(directory, _dbName);

    // The pre-encryption cache is a disposable copy of server data: delete it
    // instead of migrating it.
    await _deleteDatabase(p.join(directory, _legacyDbName));

    final password = await _databaseKey();
    try {
      return await _open(path, password);
    } on sqflite.DatabaseException {
      // The cache is useless when the stored key no longer matches the file
      // (for example after a partial backup restore). Recreate it.
      await _deleteDatabase(path);
      return _open(path, password);
    }
  }

  Future<sqflite.Database> _open(String path, String password) {
    return _openDatabase(
      path,
      password: password,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE tickets (
            id INTEGER PRIMARY KEY,
            user_id INTEGER NOT NULL,
            ticket_code TEXT NOT NULL,
            status TEXT NOT NULL,
            used_at TEXT,
            event_id INTEGER NOT NULL,
            event_title TEXT NOT NULL,
            event_date TEXT NOT NULL,
            event_location TEXT NOT NULL,
            cached_at TEXT NOT NULL
          )
        ''');
        await db.execute(
          'CREATE INDEX idx_tickets_user_id ON tickets(user_id)',
        );
      },
    );
  }

  Future<String> _databaseKey() async {
    final existing = await _secureStorage.read(key: _keyName);
    if (existing != null && existing.isNotEmpty) return existing;

    final random = Random.secure();
    final key = List<int>.generate(
      32,
      (_) => random.nextInt(256),
    ).map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();
    await _secureStorage.write(key: _keyName, value: key);
    return key;
  }

  Future<void> replaceTickets(int userId, List<TicketModel> tickets) async {
    final db = await _db;
    final cachedAt = DateTime.now().toIso8601String();
    await db.transaction((txn) async {
      await txn.delete('tickets', where: 'user_id = ?', whereArgs: [userId]);
      final batch = txn.batch();
      for (final ticket in tickets) {
        batch.insert('tickets', {
          'id': ticket.id,
          'user_id': userId,
          'ticket_code': ticket.ticketCode,
          'status': ticket.status,
          'used_at': ticket.usedAt?.toIso8601String(),
          'event_id': ticket.event.id,
          'event_title': ticket.event.title,
          'event_date': ticket.event.eventDate.toIso8601String(),
          'event_location': ticket.event.location,
          'cached_at': cachedAt,
        });
      }
      await batch.commit(noResult: true);
    });
  }

  Future<List<TicketModel>> getTickets(int userId) async {
    final db = await _db;
    final rows = await db.query(
      'tickets',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'id DESC',
    );
    return rows.map(_fromRow).toList(growable: false);
  }

  Future<void> clearAll() async {
    final db = await _db;
    await db.delete('tickets');
  }

  /// Closes the open connection (used by tests and when resetting the cache).
  Future<void> close() async {
    final pending = _opening;
    if (pending != null) {
      try {
        await pending;
      } catch (_) {
        // A failed open leaves nothing to close.
      }
    }
    final db = _database;
    _database = null;
    if (db != null) await db.close();
  }

  TicketModel _fromRow(Map<String, Object?> row) {
    final rawDate = row['event_date']?.toString() ?? '';
    final rawUsedAt = row['used_at']?.toString();
    return TicketModel(
      id: (row['id'] as num?)?.toInt() ?? 0,
      ticketCode: row['ticket_code']?.toString() ?? '',
      status: row['status']?.toString() ?? 'paid',
      usedAt: rawUsedAt == null || rawUsedAt.isEmpty
          ? null
          : DateTime.tryParse(rawUsedAt),
      event: EventModel(
        id: (row['event_id'] as num?)?.toInt() ?? 0,
        title: row['event_title']?.toString() ?? '-',
        eventDate:
            DateTime.tryParse(rawDate) ??
            DateTime.fromMillisecondsSinceEpoch(0),
        location: row['event_location']?.toString() ?? '-',
        price: 0,
        quota: 0,
        quotaRemaining: 0,
      ),
    );
  }
}
