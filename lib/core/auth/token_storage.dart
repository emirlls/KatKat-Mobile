import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// The stored token set - mirrors the web app's `tokenStorage.ts` shape exactly
/// (`{ accessToken, refreshToken, expiresAt }`, `expiresAt` as epoch milliseconds).
class StoredTokens {
  final String accessToken;
  final String? refreshToken;
  final int expiresAt;

  const StoredTokens({required this.accessToken, required this.refreshToken, required this.expiresAt});

  bool get isExpired => DateTime.now().millisecondsSinceEpoch >= expiresAt;

  Map<String, dynamic> toJson() => {
        'accessToken': accessToken,
        'refreshToken': refreshToken,
        'expiresAt': expiresAt,
      };

  factory StoredTokens.fromJson(Map<String, dynamic> json) => StoredTokens(
        accessToken: json['accessToken'] as String,
        refreshToken: json['refreshToken'] as String?,
        expiresAt: json['expiresAt'] as int,
      );
}

/// Persists the current session's tokens on-device - the mobile equivalent of the web app's
/// single `localStorage` key, but using secure/encrypted storage since a JWT and refresh token
/// are sensitive enough to warrant it on a device that isn't a locked-down browser tab.
class TokenStorage {
  static const _key = 'katkat.auth.tokens';
  final FlutterSecureStorage _storage;

  TokenStorage({FlutterSecureStorage? storage}) : _storage = storage ?? const FlutterSecureStorage();

  Future<StoredTokens?> read() async {
    final raw = await _storage.read(key: _key);
    if (raw == null) return null;
    try {
      return StoredTokens.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> write(StoredTokens tokens) => _storage.write(key: _key, value: jsonEncode(tokens.toJson()));

  Future<void> clear() => _storage.delete(key: _key);
}
