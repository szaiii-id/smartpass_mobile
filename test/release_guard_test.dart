import 'package:flutter_test/flutter_test.dart';
import 'package:smartpass_mobile/app/core/config/release_guard.dart';

void main() {
  test('release menolak BASE_URL non-HTTPS', () {
    expect(
      () => assertSecureBaseUrl(
        baseUrl: 'http://10.0.2.2:8000',
        allowInsecure: false,
        releaseMode: true,
      ),
      throwsStateError,
    );
  });

  test('release mengizinkan opt-in eksplisit untuk demo lokal', () {
    assertSecureBaseUrl(
      baseUrl: 'http://10.0.2.2:8000',
      allowInsecure: true,
      releaseMode: true,
    );
  });

  test('release menerima HTTPS', () {
    assertSecureBaseUrl(
      baseUrl: 'https://api.smartpass.id',
      allowInsecure: false,
      releaseMode: true,
    );
  });

  test('debug tidak dibatasi', () {
    assertSecureBaseUrl(
      baseUrl: 'http://10.0.2.2:8000',
      allowInsecure: false,
      releaseMode: false,
    );
  });
}
