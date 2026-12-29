import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:smartpass_mobile/app/data/models/event_model.dart';
import 'package:smartpass_mobile/app/data/models/ticket_model.dart';
import 'package:smartpass_mobile/app/data/providers/local_ticket_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart' as ffi;

class _MemorySecureStorage extends FlutterSecureStorage {
  final Map<String, String> values = {};

  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => values[key];

  @override
  Future<void> write({
    required String key,
    required String? value,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    if (value == null) {
      values.remove(key);
    } else {
      values[key] = value;
    }
  }
}

EventModel _event(int id, String title) => EventModel(
  id: id,
  title: title,
  eventDate: DateTime(2026, 12, 21, 19),
  location: 'Gedung Serba Guna Banjarmasin',
  price: 150000,
  quota: 100,
  quotaRemaining: 80,
);

TicketModel _ticket(
  int id, {
  int eventId = 1,
  String title = 'Konser Musik Nusantara',
  String status = 'paid',
  DateTime? usedAt,
}) => TicketModel(
  id: id,
  ticketCode: 'ticket-$id',
  status: status,
  usedAt: usedAt,
  event: _event(eventId, title),
);

void main() {
  late Directory tempDir;
  late _MemorySecureStorage storage;
  late List<LocalTicketProvider> opened;

  setUpAll(ffi.sqfliteFfiInit);

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('smartpass_tickets_');
    storage = _MemorySecureStorage();
    opened = [];
  });

  tearDown(() async {
    for (final provider in opened) {
      await provider.close();
    }
    await tempDir.delete(recursive: true);
  });

  LocalTicketProvider createProvider() {
    final provider = LocalTicketProvider(
      secureStorage: storage,
      databasesPath: () async => tempDir.path,
      openDatabase:
          (path, {required password, required version, required onCreate}) {
            return ffi.databaseFactoryFfi.openDatabase(
              path,
              options: ffi.OpenDatabaseOptions(
                version: version,
                onCreate: onCreate,
              ),
            );
          },
      deleteDatabase: (path) => ffi.databaseFactoryFfi.deleteDatabase(path),
    );
    opened.add(provider);
    return provider;
  }

  test('round-trips flat rows back into nested ticket models', () async {
    final provider = createProvider();
    final usedAt = DateTime(2026, 12, 20, 20, 15);

    await provider.replaceTickets(1, [
      _ticket(11, title: 'Konser Musik Nusantara'),
      _ticket(
        12,
        eventId: 2,
        title: 'Festival Kuliner Banjar',
        status: 'used',
        usedAt: usedAt,
      ),
    ]);

    final tickets = await provider.getTickets(1);

    expect(tickets.map((t) => t.id), [12, 11]);
    expect(tickets.first.isUsed, isTrue);
    expect(tickets.first.usedAt, usedAt);
    expect(tickets.first.ticketCode, 'ticket-12');
    expect(tickets.first.event.id, 2);
    expect(tickets.first.event.title, 'Festival Kuliner Banjar');
    expect(tickets.first.event.location, 'Gedung Serba Guna Banjarmasin');
    expect(tickets.first.event.eventDate, DateTime(2026, 12, 21, 19));
    expect(tickets.last.isUsed, isFalse);
    expect(tickets.last.usedAt, isNull);
    expect(
      File(p.join(tempDir.path, 'smartpass_secure.db')).existsSync(),
      isTrue,
    );
  });

  test('keeps each user wallet isolated and replaces atomically', () async {
    final provider = createProvider();

    await provider.replaceTickets(1, [_ticket(1), _ticket(2)]);
    await provider.replaceTickets(2, [_ticket(3)]);

    expect((await provider.getTickets(1)).map((t) => t.id), [2, 1]);
    expect((await provider.getTickets(2)).map((t) => t.id), [3]);

    // Replacing user 1's wallet must not duplicate rows or touch user 2.
    await provider.replaceTickets(1, [_ticket(1)]);
    expect((await provider.getTickets(1)).map((t) => t.id), [1]);
    expect((await provider.getTickets(2)).map((t) => t.id), [3]);

    await provider.clearAll();
    expect(await provider.getTickets(1), isEmpty);
    expect(await provider.getTickets(2), isEmpty);
  });

  test('stores the encryption key in secure storage and reuses it', () async {
    final provider = createProvider();

    expect(await provider.getTickets(1), isEmpty);
    final key = storage.values['local_ticket_db_key'];
    expect(key, matches(RegExp(r'^[0-9a-f]{64}$')));

    await provider.replaceTickets(1, [_ticket(1)]);
    expect(storage.values['local_ticket_db_key'], key);
  });

  test('deletes the legacy plaintext database before opening', () async {
    final legacy = File(p.join(tempDir.path, 'smartpass.db'))
      ..writeAsStringSync('legacy cache');
    final provider = createProvider();

    await provider.getTickets(1);

    expect(legacy.existsSync(), isFalse);
  });
}
