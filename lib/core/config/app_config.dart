/// Central runtime configuration, mirroring the web app's `src/config/appConfig.ts`.
///
/// Every value is overridable at build/run time via `--dart-define`, e.g.
/// `flutter run --dart-define=API_BASE_URL=https://api.katkat.com`. The defaults target the
/// same dockerized backend the web app's `.env.docker` profile points at, so the mobile app
/// can be exercised against the exact same running stack.
class AppConfig {
  AppConfig._();

  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8080',
  );

  static const String authAuthority = String.fromEnvironment(
    'AUTH_AUTHORITY',
    defaultValue: 'http://localhost:8080',
  );

  static const String signalrHubUrl = String.fromEnvironment(
    'SIGNALR_HUB_URL',
    defaultValue: 'http://localhost:8080/signalr-hubs/katkat',
  );

  static const String oauthClientId = String.fromEnvironment(
    'OAUTH_CLIENT_ID',
    defaultValue: 'KatKat_App',
  );

  /// Every KatKat-specific endpoint lives under this prefix - matches the backend's
  /// `KatKatRemoteServiceConsts.RoutePathPrefix`.
  static const String apiRoutePrefix = '/api/katkat';

  static const String oauthScope = 'KatKat';

  static String apiUrl(String path) => '$apiBaseUrl$apiRoutePrefix$path';

  static String tokenEndpoint({String? tenantId}) {
    final base = '$authAuthority/connect/token';
    if (tenantId == null || tenantId.isEmpty) return base;
    return '$base?__tenant=$tenantId';
  }

  static String get abpApplicationConfigurationUrl => '$apiBaseUrl/api/abp/application-configuration';
}
