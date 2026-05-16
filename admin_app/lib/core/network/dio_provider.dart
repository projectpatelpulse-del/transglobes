import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api_interceptor.dart';
import 'deploy_hosts.dart';

String _resolveAdminApiBaseUrl() {
  const String prodUrl = 
  // 'http://localhost:8082/api/';
  'https://api.transgloble.com/api/';
  // const String localUrl = 'http://localhost:8082/api/';

  if (isVpsDeployedWeb) {
    return '$kVpsApiOrigin/api/';
  }

  return prodUrl; // For local development on web/mobile
}

final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: _resolveAdminApiBaseUrl(),
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {
        'Content-Type': 'application/json',
      },
    ),
  );

  // Auth Interceptor for adding Bearer tokens
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        final prefs = await SharedPreferences.getInstance();
        final token = prefs.getString('token');
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        return handler.next(options);
      },
    ),
  );

  // Centralized Logger Interceptor for all APIs
  dio.interceptors.add(ApiInterceptor(ref));

  return dio;
});