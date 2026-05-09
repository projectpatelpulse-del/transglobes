import 'dart:convert';
import 'dart:developer' as developer;
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class ApiInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (kDebugMode) {
      developer.log('''
╔══════════════════════════════════════════════╗
║ 🚀 API REQUEST
╠══════════════════════════════════════════════╣
║ 🌐 URL: ${options.baseUrl}${options.path}
║ 📌 METHOD: ${options.method}
╠══════════════════════════════════════════════╣
║ 📤 HEADERS:
║ ${const JsonEncoder.withIndent('  ').convert(options.headers)}
╠══════════════════════════════════════════════╣
║ 📦 REQUEST BODY:
║ ${_prettyJson(options.data)}
╚══════════════════════════════════════════════╝
''', name: 'API_REQUEST');
    }
    return super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (kDebugMode) {
      developer.log('''
╔══════════════════════════════════════════════╗
║ ✅ API RESPONSE
╠══════════════════════════════════════════════╣
║ 🌐 URL: ${response.requestOptions.baseUrl}${response.requestOptions.path}
║ 📌 STATUS CODE: ${response.statusCode}
╠══════════════════════════════════════════════╣
║ 📥 RESPONSE DATA:
║ ${_prettyJson(response.data)}
╚══════════════════════════════════════════════╝
''', name: 'API_RESPONSE');
    }
    return super.onResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (kDebugMode) {
      developer.log('''
╔══════════════════════════════════════════════╗
║ ❌ API ERROR
╠══════════════════════════════════════════════╣
║ 🌐 URL: ${err.requestOptions.baseUrl}${err.requestOptions.path}
║ 📌 STATUS CODE: ${err.response?.statusCode}
║ 🛑 ERROR: ${err.message}
╠══════════════════════════════════════════════╣
║ 📥 ERROR RESPONSE:
║ ${_prettyJson(err.response?.data)}
╚══════════════════════════════════════════════╝
''', name: 'API_ERROR');
    }
    return super.onError(err, handler);
  }

  String _prettyJson(dynamic data) {
    try {
      return const JsonEncoder.withIndent('  ').convert(data);
    } catch (e) {
      return data.toString();
    }
  }
}
