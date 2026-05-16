import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/providers/auth_provider.dart';

class ApiInterceptor extends Interceptor {
  final Ref _ref;

  ApiInterceptor(this._ref);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (kDebugMode) {
      final url = '${options.baseUrl}${options.path}';
      print('\n🚀 API REQUEST');
      print('🌐 URL: $url');
      print('📌 METHOD: ${options.method}');
      print('📦 REQUEST BODY:');
      print(_prettyJson(options.data));
      print('--------------------------------------------------\n');
    }
    return super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (kDebugMode) {
      print('\n✅ API RESPONSE');
      print('🌐 URL: ${response.requestOptions.baseUrl}${response.requestOptions.path}');
      print('📌 STATUS CODE: ${response.statusCode}');
      print('📥 RESPONSE DATA:');
      print(_prettyJson(response.data));
      print('==================================================\n');
    }
    return super.onResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (kDebugMode) {
      print('\n❌ API ERROR');
      print('🌐 URL: ${err.requestOptions.baseUrl}${err.requestOptions.path}');
      print('📌 STATUS CODE: ${err.response?.statusCode}');
      print('🛑 ERROR: ${err.message}');
      print('📥 ERROR RESPONSE:');
      print(_prettyJson(err.response?.data));
      print('xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx\n');
    }

    // Handle 401 Unauthorized - redirect to login
    if (err.response?.statusCode == 401) {
      print('⚠️ 401 Unauthorized detected. Redirecting to login...');
      _ref.read(authStateProvider.notifier).logout();
    }

    return super.onError(err, handler);
  }

  String _prettyJson(dynamic data) {
    try {
      if (data == null) return 'EMPTY';
      return const JsonEncoder.withIndent('  ').convert(data);
    } catch (e) {
      return data.toString();
    }
  }
}
