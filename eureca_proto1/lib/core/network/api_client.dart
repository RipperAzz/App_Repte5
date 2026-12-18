import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_config.dart';

/// Exception thrown by [ApiClient] when a network or HTTP error occurs.
class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() =>
      'ApiException(statusCode: $statusCode, message: $message)';
}

/// Configured Dio HTTP client with timeouts and optional bearer authentication.
class ApiClient {
  ApiClient(AppConfig config, {Dio? dio, String? dynamicToken})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: config.baseUrl,
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 15),
              sendTimeout: const Duration(seconds: 10),
              headers: const {
                'Accept': 'application/json',
                'Content-Type': 'application/json',
              },
            ),
          ) {
    final token = (dynamicToken != null && dynamicToken.isNotEmpty)
        ? dynamicToken
        : config.apiToken;
    if (token.isNotEmpty) {
      _dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            options.headers['Authorization'] = 'Bearer $token';
            handler.next(options);
          },
        ),
      );
    }
  }

  final Dio _dio;

  Future<Map<String, dynamic>> getJson(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await _dio.get<dynamic>(
        path,
        queryParameters: queryParameters,
      );
      return _extractMap(response.data);
    } on DioException catch (e) {
      throw _mapDioError(e);
    }
  }

  Future<List<Map<String, dynamic>>> getJsonList(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await _dio.get<dynamic>(
        path,
        queryParameters: queryParameters,
      );
      final data = response.data;
      if (data is List) {
        return data
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
      }
      if (data is Map && data['items'] is List) {
        return (data['items'] as List)
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
      }
      throw const ApiException('Format de resposta inesperat del servidor.');
    } on DioException catch (e) {
      throw _mapDioError(e);
    }
  }

  Future<Uint8List> getBytes(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await _dio.get<List<int>>(
        path,
        queryParameters: queryParameters,
        options: Options(responseType: ResponseType.bytes),
      );
      return Uint8List.fromList(response.data ?? const <int>[]);
    } on DioException catch (e) {
      throw _mapDioError(e);
    }
  }

  Future<Map<String, dynamic>> postJson(
    String path, {
    Map<String, dynamic>? body,
  }) async {
    try {
      final response = await _dio.post<dynamic>(path, data: body);
      return _extractMap(response.data ?? <String, dynamic>{});
    } on DioException catch (e) {
      throw _mapDioError(e);
    }
  }

  Future<Map<String, dynamic>> putJson(
    String path, {
    required Map<String, dynamic> body,
  }) async {
    try {
      final response = await _dio.put<dynamic>(path, data: body);
      return _extractMap(response.data ?? <String, dynamic>{});
    } on DioException catch (e) {
      throw _mapDioError(e);
    }
  }

  Future<Map<String, dynamic>> patchJson(
    String path, {
    required Map<String, dynamic> body,
  }) async {
    try {
      final response = await _dio.patch<dynamic>(path, data: body);
      return _extractMap(response.data ?? <String, dynamic>{});
    } on DioException catch (e) {
      throw _mapDioError(e);
    }
  }

  Map<String, dynamic> _extractMap(dynamic data) {
    if (data is Map<String, dynamic>) {
      return data;
    }
    if (data is Map) {
      return Map<String, dynamic>.from(data);
    }
    throw const ApiException('Resposta JSON no vàlida del servidor.');
  }

  ApiException _mapDioError(DioException error) {
    final statusCode = error.response?.statusCode;
    final detail = _extractServerDetail(error.response?.data);

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return ApiException(
          'Temps d’espera esgotat en connectar amb el servidor.',
          statusCode: statusCode,
        );
      case DioExceptionType.connectionError:
        return ApiException(
          'Sense connexió amb el servidor FastAPI.',
          statusCode: statusCode,
        );
      case DioExceptionType.badResponse:
        return ApiException(
          detail ?? 'Error del servidor ($statusCode).',
          statusCode: statusCode,
        );
      default:
        return ApiException(
          detail ?? error.message ?? 'Error de xarxa inesperat.',
          statusCode: statusCode,
        );
    }
  }

  String? _extractServerDetail(dynamic data) {
    if (data is Map && data['detail'] != null) {
      return data['detail'].toString();
    }
    return null;
  }
}

/// Dynamic access token holder updated by [AuthNotifier].
class AuthTokenHolder extends Notifier<String> {
  @override
  String build() => '';

  void setToken(String token) => state = token;
}

final authTokenProvider = NotifierProvider<AuthTokenHolder, String>(
  AuthTokenHolder.new,
);

final apiClientProvider = Provider<ApiClient>((ref) {
  final config = ref.watch(appConfigProvider);
  final token = ref.watch(authTokenProvider);
  return ApiClient(config, dynamicToken: token);
});
