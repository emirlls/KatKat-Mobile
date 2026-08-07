import 'package:dio/dio.dart';
import 'package:jwt_decoder/jwt_decoder.dart';

import '../config/app_config.dart';
import 'auth_user.dart';
import 'token_storage.dart';

/// Thrown when the OAuth token endpoint itself rejects a login/refresh - mirrors the web app's
/// `AuthError` (`src/services/authService.ts`).
class AuthException implements Exception {
  final String message;
  AuthException(this.message);
  @override
  String toString() => message;
}

/// Owns the whole login/refresh/logout lifecycle - mirrors `src/services/authService.ts` +
/// `src/context/AuthContext.tsx` combined (Flutter has no separate "context provider" needed
/// for the token cache itself; `AuthState` below layers the reactive/Riverpod side on top).
///
/// Tokens are cached in memory (populated once via [restoreSession] at app start, and kept in
/// sync on every login/refresh/logout) so [getValidAccessToken] can stay a synchronous read for
/// the API client's interceptor, the same way the web app's `localStorage`-backed read is
/// synchronous - `flutter_secure_storage` itself is async, so a durable-but-synchronous cache is
/// the mobile equivalent.
class AuthService {
  final TokenStorage _tokenStorage;
  final Dio _dio;
  StoredTokens? _cachedTokens;
  AuthUser? _cachedUser;

  AuthService({TokenStorage? tokenStorage, Dio? dio})
      : _tokenStorage = tokenStorage ?? TokenStorage(),
        _dio = dio ?? Dio();

  AuthUser? get currentUser => _cachedUser;

  String? getValidAccessToken() {
    final tokens = _cachedTokens;
    if (tokens == null || tokens.isExpired) return null;
    return tokens.accessToken;
  }

  /// Called once at app startup: restores a prior session from secure storage, silently
  /// refreshing if the stored access token has already expired. Returns the restored user, or
  /// null if there was nothing to restore (or the refresh failed).
  Future<AuthUser?> restoreSession() async {
    final tokens = await _tokenStorage.read();
    if (tokens == null) return null;
    _cachedTokens = tokens;

    if (!tokens.isExpired) {
      _cachedUser = AuthUser.fromAccessToken(tokens.accessToken);
      return _cachedUser;
    }

    await refreshAccessToken();
    return _cachedUser;
  }

  Future<AuthUser> login(String userName, String password) async {
    final tenantId = await _lookupTenantId(userName);
    final response = await _postTokenRequest(
      tenantId: tenantId,
      form: {
        'grant_type': 'password',
        'client_id': AppConfig.oauthClientId,
        'username': userName,
        'password': password,
        'scope': AppConfig.oauthScope,
      },
    );
    return _handleTokenResponse(response);
  }

  /// Returns the new access token on success, or null (after clearing the session) on failure -
  /// mirrors `authService.refreshAccessToken`.
  Future<String?> refreshAccessToken() async {
    final tokens = _cachedTokens ?? await _tokenStorage.read();
    if (tokens?.refreshToken == null) return null;

    String? tenantId;
    try {
      tenantId = JwtDecoder.decode(tokens!.accessToken)['tenantid'] as String?;
    } catch (_) {
      tenantId = null;
    }

    try {
      final response = await _postTokenRequest(
        tenantId: tenantId,
        form: {
          'grant_type': 'refresh_token',
          'client_id': AppConfig.oauthClientId,
          'refresh_token': tokens!.refreshToken!,
        },
      );
      await _handleTokenResponse(response);
      return _cachedTokens?.accessToken;
    } catch (_) {
      await logout();
      return null;
    }
  }

  Future<void> logout() async {
    _cachedTokens = null;
    _cachedUser = null;
    await _tokenStorage.clear();
  }

  Future<Response> _postTokenRequest({required String? tenantId, required Map<String, String> form}) {
    return _dio.post(
      AppConfig.tokenEndpoint(tenantId: tenantId),
      data: form,
      options: Options(
        contentType: Headers.formUrlEncodedContentType,
        validateStatus: (_) => true, // handle OAuth error bodies ourselves, not via DioException
      ),
    );
  }

  Future<AuthUser> _handleTokenResponse(Response response) async {
    final body = response.data;
    if (response.statusCode != 200 || body is! Map) {
      final message = (body is Map ? body['error_description'] as String? : null) ?? 'Giriş yapılamadı.';
      throw AuthException(message);
    }

    final accessToken = body['access_token'] as String;
    final refreshToken = body['refresh_token'] as String?;
    final expiresIn = body['expires_in'] as int;
    final tokens = StoredTokens(
      accessToken: accessToken,
      refreshToken: refreshToken,
      expiresAt: DateTime.now().millisecondsSinceEpoch + expiresIn * 1000,
    );

    _cachedTokens = tokens;
    await _tokenStorage.write(tokens);
    final user = AuthUser.fromAccessToken(accessToken);
    _cachedUser = user;
    return user;
  }

  /// Resolves which Tenant a username belongs to before any token/JWT exists - mirrors the
  /// `GET /account/tenant-lookup?userName=` call in `authService.ts`. Any failure here is
  /// silently treated as "no tenant" rather than aborting login, matching the web app.
  Future<String?> _lookupTenantId(String userName) async {
    try {
      final response = await _dio.get(
        AppConfig.apiUrl('/account/tenant-lookup'),
        queryParameters: {'userName': userName},
      );
      final envelope = response.data;
      if (envelope is Map<String, dynamic>) {
        return envelope['data'] as String?;
      }
      return null;
    } catch (_) {
      return null;
    }
  }
}
