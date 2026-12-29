/// Small bridge from the network layer to the session layer. DioClient must not
/// import an auth module, so it notifies this callback instead; AuthController
/// registers the handler that clears the in-memory user.
abstract class SessionEvents {
  static void Function()? onUnauthorized;

  static void notifyUnauthorized() => onUnauthorized?.call();
}
