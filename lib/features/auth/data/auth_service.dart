/// The connection to a server.
abstract interface class AuthService {
  /// Sends a link to log in, or to finish a new account.
  Future<void> sendLink(String email, {required bool signUp});
}
