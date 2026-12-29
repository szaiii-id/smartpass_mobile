import 'package:flutter_test/flutter_test.dart';
import 'package:smartpass_mobile/app/core/network/dio_client.dart';

void main() {
  test('parseCertificatePins menormalkan hex dan mendukung backup pin', () {
    final pins = parseCertificatePins('AA:BB:CC, dd:ee:ff ,,');

    expect(pins, {'aabbcc', 'ddeeff'});
  });

  test('parseCertificatePins kosong saat tidak dikonfigurasi', () {
    expect(parseCertificatePins(''), isEmpty);
    expect(parseCertificatePins('  , : '), isEmpty);
  });

  test('pinning hanya berlaku untuk origin HTTPS bawaan', () {
    final pins = {'aabbcc'};

    expect(
      shouldPinServer(
        baseUrl: 'https://api.smartpass.id',
        pinnedBaseUrl: 'https://api.smartpass.id/',
        pins: pins,
      ),
      isTrue,
    );
    expect(
      shouldPinServer(
        baseUrl: 'https://acak.trycloudflare.com',
        pinnedBaseUrl: 'https://api.smartpass.id',
        pins: pins,
      ),
      isFalse,
    );
    expect(
      shouldPinServer(
        baseUrl: 'http://api.smartpass.id',
        pinnedBaseUrl: 'https://api.smartpass.id',
        pins: pins,
      ),
      isFalse,
    );
    expect(
      shouldPinServer(
        baseUrl: 'https://api.smartpass.id',
        pinnedBaseUrl: 'https://api.smartpass.id',
        pins: const {},
      ),
      isFalse,
    );
  });
}
