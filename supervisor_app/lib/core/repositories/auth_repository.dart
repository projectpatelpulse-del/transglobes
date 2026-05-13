import '../services/api_service.dart';
import '../network/api_config.dart';

class AuthRepository {
  final ApiService _api = ApiService();

  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await _api.post(
      ApiConfig.login,
      data: {'email': email, 'password': password},
    );
    return response.data;
  }

  Future<Map<String, dynamic>> register(String name, String email, String password) async {
    final response = await _api.post(
      ApiConfig.register,
      data: {'name': name, 'email': email, 'password': password},
    );
    return response.data;
  }
}
