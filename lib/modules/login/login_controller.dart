// lib/modules/login/login_controller.dart
import '../auth/service/auth_service.dart';
import '../auth/repositories/auth_repository.dart';
import '../auth/models/auth_models.dart';
import '../../core/exceptions/app_exceptions.dart';
import 'login_model.dart';

class LoginController {
  final AuthService _service;
  final AuthRepository _repo;

  LoginController({
    required AuthService service,
    required AuthRepository repository,
  }) : _service = service,
       _repo = repository;

  /// Executa login e persiste o token. Lança exceções específicas para a UI tratar.
  Future<void> doLogin(LoginModel model) async {
    if (!model.isValid) {
      throw ApiException('Preencha usuário e senha');
    }
    final resp = await _service.login(
      LoginRequest(username: model.username.trim(), password: model.password),
    );
    await _repo.saveToken(resp.accessToken);
  }
}
