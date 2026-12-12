/// An invitation opened before signing in, waiting to be accepted once the
/// person has an account (root docs/29 §6.5: "Not signed in → sign in or
/// create an account first, then accept").
///
/// In memory only: an invitation token is a credential of sorts and the
/// round trip it waits for is one sign-in, not one launch.
class PendingInvitation {
  String? _token;

  void hold(String token) => _token = token;

  /// The token, once: whoever takes it is responsible for showing it.
  String? take() {
    final token = _token;
    _token = null;
    return token;
  }
}
