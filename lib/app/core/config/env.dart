import 'package:envied/envied.dart';

part 'env.g.dart';

/// Compile-time environment values. `BASE_URL` is never hard-coded in UI or
/// provider code; change it in `.env` and regenerate with build_runner.
@Envied(path: '.env', obfuscate: true)
abstract class Env {
  @EnviedField(varName: 'BASE_URL')
  static final String baseUrl = _Env.baseUrl;

  /// SHA-256 fingerprint of the pinned leaf certificate, in hex without
  /// separators. Empty disables pinning. Public data, not a secret.
  @EnviedField(varName: 'CERT_PIN_SHA256', defaultValue: '')
  static final String certPinSha256 = _Env.certPinSha256;

  /// Explicit opt-in for release builds that must talk to a local HTTP
  /// backend (demo only). Never enable for a distributed app.
  @EnviedField(varName: 'ALLOW_INSECURE_BASE_URL', defaultValue: false)
  static final bool allowInsecureBaseUrl = _Env.allowInsecureBaseUrl;
}
