// lib/api_client.dart
import 'package:dio/dio.dart';
import 'dart:async';
import 'task_api_service.dart';

class ApiClient {
  late final Dio _dio;
  late final TaskApiService taskService;

  ApiClient() {
    _dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 5),
        receiveTimeout: const Duration(seconds: 5),
        sendTimeout: const Duration(seconds: 5),
        headers: {'Content-Type': 'application/json'},
      ),
    );

    // 🔹 Logging interceptor agar mudah debugging
    _dio.interceptors.add(LogInterceptor(responseBody: true));

    // 🔹 Retry mekanisme sederhana
    _dio.interceptors.add(
      InterceptorsWrapper(
        onError: (e, handler) async {
          if (e.type == DioExceptionType.connectionTimeout ||
              e.type == DioExceptionType.receiveTimeout) {
            print('⚠️ Timeout terjadi, mencoba ulang...');
            try {
              final response = await _dio.request(
                e.requestOptions.path,
                options: Options(method: e.requestOptions.method),
                data: e.requestOptions.data,
              );
              return handler.resolve(response);
            } catch (_) {
              return handler.next(e);
            }
          }
          return handler.next(e);
        },
      ),
    );

    // 🔹 Inisialisasi Retrofit service
    taskService = TaskApiService(_dio);
  }

  /// Helper untuk menangani error dengan aman
  Future<T?> safeCall<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on DioException catch (e) {
      print('❌ API Error: ${e.message}');
      return null;
    } catch (e) {
      print('❌ Unexpected Error: $e');
      return null;
    }
  }
}
