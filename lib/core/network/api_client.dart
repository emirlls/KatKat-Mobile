import 'package:dio/dio.dart';

import '../auth/auth_service.dart';
import '../config/app_config.dart';

/// Thrown for any failed `/api/katkat/*` call - mirrors the web app's `ApiError` class
/// (`src/services/api.ts`): carries the backend's own message plus the HTTP status and any
/// extra `data` the error envelope included.
class ApiException implements Exception {
  final String message;
  final int status;
  final dynamic data;

  ApiException(this.message, this.status, [this.data]);

  @override
  String toString() => message;
}

/// Wraps every `/api/katkat/*` call: unwraps the `{message, success, status, data}` response
/// envelope, attaches the bearer token, and transparently refreshes+retries once on a 401 -
/// mirrors the web app's `httpClient` (axios instance) in `src/services/api.ts` exactly,
/// including de-duplicating concurrent refreshes behind a single shared future.
class ApiClient {
  final AuthService _authService;
  late final Dio _dio;
  Future<String?>? _pendingRefresh;

  ApiClient(this._authService) {
    _dio = Dio(BaseOptions(baseUrl: '${AppConfig.apiBaseUrl}${AppConfig.apiRoutePrefix}'));
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final token = _authService.getValidAccessToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          final requestOptions = error.requestOptions;
          final alreadyRetried = requestOptions.extra['retried'] == true;

          if (error.response?.statusCode == 401 && !alreadyRetried) {
            requestOptions.extra['retried'] = true;
            _pendingRefresh ??= _authService.refreshAccessToken().whenComplete(() {
              _pendingRefresh = null;
            });
            final newToken = await _pendingRefresh;

            if (newToken != null) {
              requestOptions.headers['Authorization'] = 'Bearer $newToken';
              try {
                final retryResponse = await _dio.fetch(requestOptions);
                handler.resolve(retryResponse);
                return;
              } catch (_) {
                // Falls through to the normal error handling below.
              }
            } else {
              await _authService.logout();
            }
          }

          handler.next(error);
        },
      ),
    );
  }

  Future<dynamic> get(String path, {Map<String, dynamic>? params}) =>
      _unwrap(_dio.get(path, queryParameters: params));

  Future<dynamic> post(String path, {dynamic body}) => _unwrap(_dio.post(path, data: body));

  Future<dynamic> put(String path, {dynamic body, Map<String, dynamic>? params}) =>
      _unwrap(_dio.put(path, data: body, queryParameters: params));

  Future<dynamic> delete(String path) => _unwrap(_dio.delete(path));

  Future<dynamic> _unwrap(Future<Response> request) async {
    try {
      final response = await request;
      final envelope = response.data;
      if (envelope is Map<String, dynamic>) {
        return envelope['data'];
      }
      return envelope;
    } on DioException catch (error) {
      final envelope = error.response?.data;
      final status = error.response?.statusCode ?? 0;
      if (envelope is Map<String, dynamic>) {
        final message = envelope['message'] as String? ?? _fallbackMessage(error);
        throw ApiException(message, status, envelope['data']);
      }
      throw ApiException(_fallbackMessage(error), status);
    }
  }

  String _fallbackMessage(DioException error) {
    if (error.type == DioExceptionType.connectionError || error.type == DioExceptionType.connectionTimeout) {
      return 'Sunucuya bağlanılamadı.';
    }
    return error.message ?? 'Beklenmeyen bir hata oluştu.';
  }
}
