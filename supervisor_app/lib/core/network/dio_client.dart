import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'api_config.dart';

class DioClient {
  late Dio _dio;

  DioClient() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConfig.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Check if the request is an auth request (login/register)
          // For these, we don't need to send the token
          bool isAuthRequest = options.path.contains(ApiConfig.login) || 
                              options.path.contains(ApiConfig.register);

          if (!isAuthRequest) {
            final prefs = await SharedPreferences.getInstance();
            final token = prefs.getString('supervisor_token');
            if (token != null) {
              options.headers['Authorization'] = 'Bearer $token';
            }
          }
          
          return handler.next(options);
        },
        onError: (DioException e, handler) {
          if (e.response?.statusCode == 401) {
            // Handle token expiration / unauthorized
            print('Unauthorized request: ${e.requestOptions.path}');
          }
          return handler.next(e);
        },
      ),
    );

    // Logging for Debugging
    _dio.interceptors.add(LogInterceptor(
      requestHeader: true,
      requestBody: true,
      responseHeader: false,
      responseBody: true,
      error: true,
    ));
  }

  Dio get dio => _dio;
}
