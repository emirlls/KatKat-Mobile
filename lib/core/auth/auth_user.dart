import 'package:jwt_decoder/jwt_decoder.dart';

/// The authenticated user, decoded straight from the access token's claims - mirrors the web
/// app's `AuthUser` (`src/types/auth.ts`).
class AuthUser {
  final String id;
  final String userName;
  final List<String> roles;

  const AuthUser({required this.id, required this.userName, required this.roles});

  /// `role` may be a single string or a JSON array claim depending on how many roles the user
  /// holds - always normalized to a list here, matching the web app's `normalizeRole`.
  factory AuthUser.fromAccessToken(String accessToken) {
    final claims = JwtDecoder.decode(accessToken);
    final sub = claims['sub'] as String? ?? '';
    final rawRole = claims['role'];
    final roles = switch (rawRole) {
      List<dynamic> list => list.map((r) => r.toString()).toList(),
      String role => [role],
      _ => <String>[],
    };
    return AuthUser(
      id: sub,
      userName: claims['preferred_username'] as String? ?? sub,
      roles: roles,
    );
  }

  bool get isAdmin => roles.contains('admin');
}
