/// Validasi alamat server yang bisa diatur pengguna saat aplikasi berjalan.
///
/// Alamat kustom wajib HTTPS dan hanya berupa origin, tanpa path, query,
/// fragmen, atau kredensial. Alamat bawaan dari build tetap boleh berupa HTTP
/// lokal untuk pengembangan.
String? normalizeServerBaseUrl(String raw) {
  if (serverBaseUrlError(raw) != null) return null;
  final uri = Uri.parse(raw.trim());
  final port = uri.hasPort && uri.port != 443 ? uri.port : null;
  return Uri(
    scheme: 'https',
    host: uri.host.toLowerCase(),
    port: port,
  ).toString();
}

String? serverBaseUrlError(String raw) {
  final text = raw.trim();
  if (text.isEmpty) return 'Alamat server wajib diisi.';
  final uri = Uri.tryParse(text);
  if (uri == null || uri.scheme.toLowerCase() != 'https' || uri.host.isEmpty) {
    return 'Gunakan alamat HTTPS lengkap, misalnya https://nama.trycloudflare.com.';
  }
  if (uri.userInfo.isNotEmpty) {
    return 'Jangan sertakan nama pengguna atau kata sandi di alamat server.';
  }
  if (uri.hasQuery ||
      uri.hasFragment ||
      (uri.path.isNotEmpty && uri.path != '/')) {
    return 'Cukup alamat dasar server, tanpa path atau parameter.';
  }
  return null;
}

String serverHostLabel(String baseUrl) {
  final uri = Uri.tryParse(baseUrl.trim());
  if (uri == null || uri.host.isEmpty) return baseUrl.trim();
  final explicitPort = uri.hasPort && uri.port != 443 && uri.port != 80
      ? ':${uri.port}'
      : '';
  return '${uri.host}$explicitPort';
}
