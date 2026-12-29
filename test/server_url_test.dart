import 'package:flutter_test/flutter_test.dart';
import 'package:smartpass_mobile/app/core/config/server_url.dart';

void main() {
  group('normalizeServerBaseUrl', () {
    test('menerima alamat HTTPS dan membuang garis miring di akhir', () {
      expect(
        normalizeServerBaseUrl('  https://contoh-acak.trycloudflare.com/ '),
        'https://contoh-acak.trycloudflare.com',
      );
    });

    test('mempertahankan port khusus dan menormalkan host', () {
      expect(
        normalizeServerBaseUrl('https://API.Example.com:8443/'),
        'https://api.example.com:8443',
      );
    });

    test('menolak HTTP, path, query, fragmen, dan kredensial', () {
      for (final input in [
        'http://contoh.trycloudflare.com',
        'https://contoh.trycloudflare.com/api',
        'https://contoh.trycloudflare.com/?x=1',
        'https://contoh.trycloudflare.com/#masuk',
        'https://user:rahasia@contoh.trycloudflare.com',
        '',
        'bukan-alamat',
      ]) {
        expect(
          normalizeServerBaseUrl(input),
          isNull,
          reason: 'Seharusnya ditolak: $input',
        );
      }
    });
  });

  test('serverBaseUrlError menjelaskan alasan alamat ditolak', () {
    expect(serverBaseUrlError(''), 'Alamat server wajib diisi.');
    expect(serverBaseUrlError('http://contoh.test'), contains('HTTPS'));
    expect(
      serverBaseUrlError('https://contoh.test/api'),
      'Cukup alamat dasar server, tanpa path atau parameter.',
    );
    expect(serverBaseUrlError('https://contoh.test'), isNull);
  });

  test('serverHostLabel hanya menampilkan host dan port non-bawaan', () {
    expect(
      serverHostLabel('https://contoh-acak.trycloudflare.com'),
      'contoh-acak.trycloudflare.com',
    );
    expect(serverHostLabel('https://contoh.test:8443'), 'contoh.test:8443');
  });
}
