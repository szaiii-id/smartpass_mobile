/// Fails fast when a release build would point at a non-HTTPS backend without
/// an explicit opt-in. Debug and profile builds are unrestricted so local
/// development against `http://10.0.2.2:8000` keeps working.
///
/// The opt-in exists for demo builds only; never set it for a distributed app.
void assertSecureBaseUrl({
  required String baseUrl,
  required bool allowInsecure,
  required bool releaseMode,
}) {
  if (!releaseMode) return;
  final isHttps = baseUrl.toLowerCase().startsWith('https://');
  if (!isHttps && !allowInsecure) {
    throw StateError(
      'BASE_URL harus HTTPS pada build release. '
      'Set ALLOW_INSECURE_BASE_URL=true hanya untuk demo lokal.',
    );
  }
}
