import 'package:flipside/features/auth/data/auth_service.dart';

/// Stands in for a server. Nothing is sent anywhere.
class DemoAuthService implements AuthService {
  const DemoAuthService();

  /// The address that shows what happens without a connection.
  static const failingEmail = 'offline@example.com';

  @override
  Future<void> sendLink(String email, {required bool signUp}) async {
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (email == failingEmail) throw Exception('No connection');
  }
}
