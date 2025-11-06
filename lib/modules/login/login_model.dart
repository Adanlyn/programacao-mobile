// lib/modules/login/login_model.dart
class LoginModel {
  String username;
  String password;

  LoginModel({this.username = '', this.password = ''});

  bool get isValid => username.trim().isNotEmpty && password.isNotEmpty;
}
