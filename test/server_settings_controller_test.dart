import 'package:flutter_test/flutter_test.dart';
import 'package:smartpass_mobile/app/core/storage/server_address_store.dart';
import 'package:smartpass_mobile/app/modules/server_settings/server_health_probe.dart';
import 'package:smartpass_mobile/app/modules/server_settings/server_settings_controller.dart';

class _FakeStore implements ServerAddressStore {
  _FakeStore([this.stored]);

  String? stored;
  bool failRead = false;
  bool failWrite = false;
  final writes = <String>[];

  @override
  Future<String?> read() async {
    if (failRead) throw Exception('storage gagal dibaca');
    return stored;
  }

  @override
  Future<void> write(String value) async {
    writes.add(value);
    if (failWrite) throw Exception('storage gagal ditulis');
    stored = value;
  }

  @override
  Future<void> clear() async {
    stored = null;
  }
}

void main() {
  const defaultUrl = 'http://192.168.1.15:8000';
  const tunnelUrl = 'https://contoh-acak.trycloudflare.com';

  late List<String> order;

  ServerSettingsController build({
    _FakeStore? store,
    Future<void> Function(String)? probe,
    Future<void> Function()? clearLocalData,
    List<String>? applied,
  }) {
    return ServerSettingsController(
      store: store ?? _FakeStore(),
      defaultBaseUrl: defaultUrl,
      probe: (url) async {
        order.add('probe:$url');
        await probe?.call(url);
      },
      clearLocalData: () async {
        order.add('clear');
        await clearLocalData?.call();
      },
      applyBaseUrl: (url) {
        order.add('apply:$url');
        applied?.add(url);
      },
    );
  }

  setUp(() {
    order = [];
  });

  test('load memakai alamat tersimpan yang valid', () async {
    final applied = <String>[];
    final controller = build(
      store: _FakeStore('$tunnelUrl/'),
      applied: applied,
    );

    await controller.load();

    expect(controller.baseUrl.value, tunnelUrl);
    expect(controller.isCustom, isTrue);
    expect(applied, [tunnelUrl]);
  });

  test('load mengabaikan alamat tersimpan yang tidak valid', () async {
    final applied = <String>[];
    final controller = build(
      store: _FakeStore('http://bukan-https.test'),
      applied: applied,
    );

    await controller.load();

    expect(controller.baseUrl.value, defaultUrl);
    expect(controller.isCustom, isFalse);
    expect(applied, [defaultUrl]);
  });

  test('load tetap memakai alamat bawaan saat penyimpanan gagal', () async {
    final store = _FakeStore()..failRead = true;
    final applied = <String>[];
    final controller = build(store: store, applied: applied);

    await controller.load();

    expect(controller.baseUrl.value, defaultUrl);
    expect(applied, [defaultUrl]);
  });

  test(
    'connect memeriksa koneksi sebelum menghapus data lalu menyimpan',
    () async {
      final store = _FakeStore();
      final applied = <String>[];
      final controller = build(store: store, applied: applied);

      final changed = await controller.connect('$tunnelUrl/');

      expect(changed, isTrue);
      expect(controller.baseUrl.value, tunnelUrl);
      expect(store.stored, tunnelUrl);
      expect(applied, [tunnelUrl]);
      expect(order, ['probe:$tunnelUrl', 'clear', 'apply:$tunnelUrl']);
      expect(store.writes, [tunnelUrl]);
    },
  );

  test('connect menolak HTTP tanpa memeriksa atau menghapus data', () async {
    final store = _FakeStore();
    final controller = build(store: store);

    await expectLater(
      controller.connect('http://bukan-https.test'),
      throwsA(isA<ServerConfigException>()),
    );

    expect(order, isEmpty);
    expect(store.writes, isEmpty);
    expect(controller.baseUrl.value, defaultUrl);
  });

  test('connect tidak menghapus sesi bila uji koneksi gagal', () async {
    final store = _FakeStore();
    final controller = build(
      store: store,
      probe: (_) async =>
          throw const ServerConfigException('Tunnel belum siap.'),
    );

    await expectLater(
      controller.connect(tunnelUrl),
      throwsA(
        isA<ServerConfigException>().having(
          (error) => error.message,
          'message',
          'Tunnel belum siap.',
        ),
      ),
    );

    expect(order, ['probe:$tunnelUrl']);
    expect(store.writes, isEmpty);
    expect(controller.baseUrl.value, defaultUrl);
  });

  test('connect ke alamat yang sama tidak mengubah apa pun', () async {
    final store = _FakeStore(tunnelUrl);
    final controller = build(store: store);
    await controller.load();
    order.clear();

    final changed = await controller.connect('$tunnelUrl/');

    expect(changed, isFalse);
    expect(order, isEmpty);
    expect(store.writes, isEmpty);
  });

  test('connect alamat bawaan HTTP tetap diizinkan', () async {
    final store = _FakeStore(tunnelUrl);
    final controller = build(store: store);
    await controller.load();
    order.clear();

    final changed = await controller.connect(defaultUrl);

    expect(changed, isTrue);
    expect(controller.baseUrl.value, defaultUrl);
    expect(controller.isCustom, isFalse);
    expect(order, ['probe:$defaultUrl', 'clear', 'apply:$defaultUrl']);
  });

  test('testConnection tidak mengubah server maupun data lokal', () async {
    final store = _FakeStore();
    final controller = build(store: store);

    await controller.testConnection(tunnelUrl);

    expect(order, ['probe:$tunnelUrl']);
    expect(store.writes, isEmpty);
    expect(controller.baseUrl.value, defaultUrl);
  });

  test('gagal menyimpan alamat tidak mengganti server aktif', () async {
    final store = _FakeStore()..failWrite = true;
    final controller = build(store: store);

    await expectLater(
      controller.connect(tunnelUrl),
      throwsA(
        isA<ServerConfigException>().having(
          (error) => error.message,
          'message',
          contains('gagal disimpan'),
        ),
      ),
    );

    expect(controller.baseUrl.value, defaultUrl);
    expect(order, ['probe:$tunnelUrl', 'clear']);
  });
}
