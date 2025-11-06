// lib/modules/auth/models/auth_models.dart
class LoginRequest {
  final String username;
  final String password;

  const LoginRequest({required this.username, required this.password});

  Map<String, dynamic> toJson() => {
    'username': username,
    'password': password,
    // 'expiresInMins': 60, // opcional
  };
}

class AuthResponse {
  final String accessToken;
  final String refreshToken;
  final int? id;
  final String? name;
  final String? email;

  const AuthResponse({
    required this.accessToken,
    required this.refreshToken,
    this.id,
    this.name,
    this.email,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      accessToken: json['accessToken'] as String,
      refreshToken: json['refreshToken'] as String,
      id: json['id'] as int?,
      name: (json['firstName'] != null && json['lastName'] != null)
          ? '${json['firstName']} ${json['lastName']}'
          : null,
      email: json['email'] as String?,
    );
  }
}
