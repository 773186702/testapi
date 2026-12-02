class AuthResponseModel {
  final String accessToken;
  final String? refreshToken;
  final String? email;

  AuthResponseModel({
    required this.accessToken,
    this.refreshToken,
    this.email,
  });

  factory AuthResponseModel.fromJson(Map<String, dynamic> json) {
    return AuthResponseModel(
      accessToken: json['token'] ?? json['accessToken'] ?? json['access_token'] ?? '',
      refreshToken: json['refreshToken'] ?? json['refresh_token'],
      email: json['email'] ?? json['userEmail'],
    );
  }
}
