import 'package:dio/dio.dart';

import '../config/app_config.dart';
import '../auth/token_storage.dart';

class ApiClient {
  ApiClient({
    required this.config,
    TokenStorage? tokenStorage,
    void Function()? onSessionExpired,
  }) : _tokens = tokenStorage ?? TokenStorage() {
    if (config.isDemo) return;
    _dio = Dio(
      BaseOptions(
        baseUrl: config.baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 15),
        headers: {'Content-Type': 'application/json'},
      ),
    );
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _tokens.accessToken();
          if (token != null) options.headers['Authorization'] = 'Bearer $token';
          handler.next(options);
        },
        onError: (error, handler) async {
          if (error.response?.statusCode != 401 ||
              error.requestOptions.path.startsWith('/auth/') ||
              error.requestOptions.extra['kaksekarRetried'] == true) {
            return handler.next(error);
          }
          final refresh = await _tokens.refreshToken();
          if (refresh == null) {
            if (error.requestOptions.headers.containsKey('Authorization')) {
              onSessionExpired?.call();
            }
            return handler.next(error);
          }
          try {
            final response = await Dio(BaseOptions(baseUrl: config.baseUrl))
                .post('/auth/refresh', data: {'refreshToken': refresh});
            await _tokens.save(
              access: response.data['accessToken'] as String,
              refresh: response.data['refreshToken'] as String,
            );
            final retry = await _dio.fetch(
              error.requestOptions.copyWith(
                extra: {...error.requestOptions.extra, 'kaksekarRetried': true},
                headers: {
                  ...error.requestOptions.headers,
                  'Authorization': 'Bearer ${response.data['accessToken']}',
                },
              ),
            );
            handler.resolve(retry);
          } on DioException catch (refreshError) {
            final status = refreshError.response?.statusCode;
            if ((status == 401 || status == 403) &&
                await _tokens.refreshToken() == refresh) {
              await _tokens.clear();
              onSessionExpired?.call();
            }
            handler.next(error);
          } catch (_) {
            handler.next(error);
          }
        },
      ),
    );
  }
  final AppConfig config;
  final TokenStorage _tokens;
  late final Dio _dio;
  Dio get dio {
    if (config.isDemo) {
      throw StateError('DEMO mode does not use the live API client');
    }
    return _dio;
  }
}
