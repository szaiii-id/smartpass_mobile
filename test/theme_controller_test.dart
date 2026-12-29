import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:smartpass_mobile/app/core/theme/theme_controller.dart';

class MockSecureStorage extends Mock implements FlutterSecureStorage {}

void main() {
  test('load membaca preferensi tersimpan', () async {
    final storage = MockSecureStorage();
    when(() => storage.read(key: 'theme_mode')).thenAnswer((_) async => 'dark');

    final controller = ThemeController(storage: storage);
    await controller.load();

    expect(controller.mode.value, ThemeMode.dark);
  });

  test('tanpa preferensi, mode mengikuti tema HP', () async {
    final storage = MockSecureStorage();
    when(() => storage.read(key: 'theme_mode')).thenAnswer((_) async => null);

    final controller = ThemeController(storage: storage);
    await controller.load();

    expect(controller.mode.value, ThemeMode.system);
  });

  test('setMode mengubah state dan menyimpannya', () async {
    final storage = MockSecureStorage();
    when(
      () => storage.write(
        key: any(named: 'key'),
        value: any(named: 'value'),
      ),
    ).thenAnswer((_) async {});

    final controller = ThemeController(storage: storage);
    await controller.setMode(ThemeMode.light);

    expect(controller.mode.value, ThemeMode.light);
    verify(() => storage.write(key: 'theme_mode', value: 'light')).called(1);
  });
}
