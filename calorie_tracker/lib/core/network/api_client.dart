import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'package:calorie_tracker/core/config/app_env.dart';
import 'package:calorie_tracker/core/errors/app_exception.dart';

typedef TokenProvider = Future<String?> Function();

class ApiClient {
  ApiClient({Dio? dio, TokenProvider? getAuthToken})
    : _dio =
          dio ??
          createDio(baseUrl: AppEnv.apiBaseUrl, getAuthToken: getAuthToken);

  final Dio _dio;

  static Dio createDio({
    required String baseUrl,
    TokenProvider? getAuthToken,
    Duration connectTimeout = AppEnv.connectTimeout,
    Duration receiveTimeout = AppEnv.receiveTimeout,
  }) {
    final dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: connectTimeout,
        receiveTimeout: receiveTimeout,
        headers: const {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );

    if (getAuthToken != null) {
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) async {
            final token = await getAuthToken();
            if (token != null && token.isNotEmpty) {
              options.headers['Authorization'] = 'Bearer $token';
            }
            handler.next(options);
          },
        ),
      );
    }

    if (kDebugMode) {
      dio.interceptors.add(
        LogInterceptor(
          requestBody: true,
          responseBody: true,
          logPrint: (obj) => debugPrint(obj.toString()),
        ),
      );
    }

    return dio;
  }

  Future<T> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) => _request(
    () => _dio.get<T>(
      path,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
    ),
  );

  Future<T> post<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) => _request(
    () => _dio.post<T>(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
    ),
  );

  Future<T> put<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) => _request(
    () => _dio.put<T>(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
    ),
  );

  Future<T> patch<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) => _request(
    () => _dio.patch<T>(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
    ),
  );

  Future<T> delete<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) => _request(
    () => _dio.delete<T>(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
    ),
  );

  Future<T> _request<T>(Future<Response<T>> Function() call) async {
    try {
      final response = await call();
      return response.data as T;
    } on DioException catch (e) {
      throw _mapDioException(e);
    } on AppException {
      rethrow;
    } catch (e) {
      throw UnknownException(
        'Unexpected error while communicating with server.',
        e,
      );
    }
  }

  AppException _mapDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const TimeoutException();
      case DioExceptionType.connectionError:
        return const NetworkException();
      case DioExceptionType.cancel:
        return const RequestCancelledException();
      case DioExceptionType.badCertificate:
        return ServerException('SSL certificate validation failed.', cause: e);
      case DioExceptionType.badResponse:
        return _mapStatusCode(e.response?.statusCode, e.response?.data, e);
      case DioExceptionType.unknown:
        return UnknownException('Network request failed. Please try again.', e);
    }
  }

  AppException _mapStatusCode(int? statusCode, Object? data, Object cause) {
    final serverMessage = _extractErrorMessage(data);
    return switch (statusCode) {
      400 || 422 => ValidationException(
        serverMessage ?? 'Invalid request data.',
        statusCode: statusCode,
      ),
      401 => UnauthorizedException(
        serverMessage ?? 'Your session has expired. Please sign in again.',
      ),
      403 => ServerException(
        serverMessage ?? 'You do not have permission to perform this action.',
        statusCode: 403,
        cause: cause,
      ),
      404 => ServerException(
        serverMessage ?? 'The requested resource was not found.',
        statusCode: 404,
        cause: cause,
      ),
      final code? when code >= 500 => ServerException(
        serverMessage ?? 'Server error ($code). Please try again later.',
        statusCode: code,
        cause: cause,
      ),
      _ => ServerException(
        serverMessage ?? 'Request failed (${statusCode ?? 'unknown'}).',
        statusCode: statusCode,
        cause: cause,
      ),
    };
  }

  String? _extractErrorMessage(Object? data) {
    if (data is Map<String, dynamic>) {
      final msg = data['message'] ?? data['error'];
      if (msg is String && msg.trim().isNotEmpty) {
        return msg.trim();
      }
    }
    return null;
  }
}
