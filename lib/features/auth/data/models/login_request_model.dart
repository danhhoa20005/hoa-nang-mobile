/// Mô hình dữ liệu gửi lên `POST /api/auth/login`.
class LoginRequestModel {
  const LoginRequestModel({required this.username, required this.password});

  final String username;
  final String password;

  Map<String, dynamic> toJson() {
    return {'username': username.trim(), 'password': password};
  }
}
