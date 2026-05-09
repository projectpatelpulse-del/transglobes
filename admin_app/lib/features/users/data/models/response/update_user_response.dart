import 'user_list_response.dart';

class UpdateUserResponse {
  final bool success;
  final String message;
  final UserData? user;

  UpdateUserResponse({
    required this.success,
    required this.message,
    this.user,
  });

  factory UpdateUserResponse.fromJson(Map<String, dynamic> json) {
    return UpdateUserResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      user: json['user'] != null ? UserData.fromJson(json['user']) : null,
    );
  }
}
