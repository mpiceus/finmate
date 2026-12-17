import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/app_session.dart';
import '../config/app_config.dart';
import 'api_exception.dart';

final dioProvider = Provider<Dio>((ref) {
  final session = ref.watch(appSessionProvider);
  final dio = Dio(
    BaseOptions(
      baseUrl: AppConfig.apiBaseUrl,
      connectTimeout: AppConfig.connectTimeout,
      receiveTimeout: AppConfig.receiveTimeout,
      sendTimeout: AppConfig.sendTimeout,
      headers: const {'Accept': 'application/json'},
    ),
  );
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        if (session.token case final token?) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onError: (error, handler) async {
        if (error.response?.statusCode == 401 && session.isAuthenticated) {
          await session.clear();
        }
        handler.next(error);
      },
    ),
  );
  return dio;
});

final apiClientProvider = Provider<ApiClient>(
  (ref) => ApiClient(ref.watch(dioProvider)),
);

class ApiClient {
  const ApiClient(this._dio);
  final Dio _dio;

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? query,
  }) => _request(() => _dio.get<Object?>(path, queryParameters: query));
  Future<Map<String, dynamic>> post(String path, {Object? data}) =>
      _request(() => _dio.post<Object?>(path, data: data));
  Future<Map<String, dynamic>> postMultipart(
    String path, {
    required FormData data,
    required CancelToken cancelToken,
    required Duration timeout,
  }) async {
    try {
      final response = await _dio.post<Object?>(
        path,
        data: data,
        cancelToken: cancelToken,
        options: Options(receiveTimeout: timeout, sendTimeout: timeout),
      );
      if (response.data is Map<String, dynamic>) {
        return response.data! as Map<String, dynamic>;
      }
      throw const FormatException('Invalid scan response');
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      if (status == 502 || status == 503 || status == 504) {
        throw ScanApiException(statusCode: status);
      }
      if ({
        DioExceptionType.connectionTimeout,
        DioExceptionType.sendTimeout,
        DioExceptionType.receiveTimeout,
      }.contains(error.type)) {
        throw const ScanApiException(timeout: true);
      }
      throw _map(error);
    }
  }

  Future<Map<String, dynamic>> patch(String path, {Object? data}) =>
      _request(() => _dio.patch<Object?>(path, data: data));
  Future<void> delete(String path, {Object? data}) async {
    try {
      await _dio.delete<Object?>(path, data: data);
    } on DioException catch (error) {
      throw _map(error);
    }
  }

  Future<Map<String, dynamic>> _request(
    Future<Response<Object?>> Function() action,
  ) async {
    try {
      final data = (await action()).data;
      return data is Map<String, dynamic> ? data : const {};
    } on DioException catch (error) {
      throw _map(error);
    }
  }

  ApiException _map(DioException error) {
    final status = error.response?.statusCode;
    final body = error.response?.data;
    final message = body is Map<String, dynamic> && body['message'] is String
        ? body['message'] as String
        : null;
    if (status == 401) {
      return UnauthorizedApiException(
        message ?? 'Phiên đăng nhập không hợp lệ.',
      );
    }
    if (status == 409) {
      return ConflictApiException(
        message ?? 'Dữ liệu xung đột với trạng thái hiện tại.',
      );
    }
    if (status == 422) {
      final errors = <String, List<String>>{};
      if (body is Map<String, dynamic> && body['errors'] is Map) {
        for (final entry in (body['errors'] as Map).entries) {
          final value = entry.value;
          errors[entry.key.toString()] = value is List
              ? value.map((e) => e.toString()).toList()
              : [value.toString()];
        }
      }
      return ValidationApiException(message ?? 'Dữ liệu chưa hợp lệ.', errors);
    }
    if (status == 429) {
      return RateLimitApiException(message ?? 'Bạn thao tác quá nhanh.');
    }
    if (status != null && status >= 400 && status < 500) {
      return ClientApiException(
        message ?? 'Yêu cầu bị từ chối bởi máy chủ (HTTP $status).',
        status,
      );
    }
    if (status != null && status >= 500) {
      return const ServerApiException();
    }
    if ({
      DioExceptionType.connectionError,
      DioExceptionType.connectionTimeout,
      DioExceptionType.receiveTimeout,
      DioExceptionType.sendTimeout,
    }.contains(error.type)) {
      return const NetworkApiException();
    }
    if (error.error is SocketException ||
        error.error is HandshakeException ||
        error.error is TlsException) {
      return const NetworkApiException();
    }
    return UnknownApiException(
      message ??
          (status == null
              ? 'Không nhận được phản hồi hợp lệ từ máy chủ.'
              : 'Máy chủ trả về phản hồi không hợp lệ (HTTP $status).'),
    );
  }
}
