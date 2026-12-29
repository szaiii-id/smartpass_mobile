import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';

/// Persists and exposes the app's theme mode: follow the system, force light,
/// or force dark.
class ThemeController extends GetxController {
  ThemeController({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static const _key = 'theme_mode';

  final FlutterSecureStorage _storage;
  final mode = ThemeMode.system.obs;

  /// Reads the saved preference once at startup. A non-secret preference, but
  /// secure storage is already a dependency, so no extra package is needed.
  Future<void> load() async {
    try {
      final saved = await _storage.read(key: _key);
      mode.value = _parse(saved);
    } catch (_) {
      mode.value = ThemeMode.system;
    }
  }

  Future<void> setMode(ThemeMode value) async {
    mode.value = value;
    try {
      await _storage.write(key: _key, value: value.name);
    } catch (_) {
      // The UI still switches for this session even if persisting fails.
    }
  }

  static ThemeMode _parse(String? raw) => switch (raw) {
    'light' => ThemeMode.light,
    'dark' => ThemeMode.dark,
    _ => ThemeMode.system,
  };
}
