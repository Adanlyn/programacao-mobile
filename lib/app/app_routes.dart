// lib/app/app_routes.dart
import 'package:api_dummyjson_app/modules/receitas/receitas_page.dart';
import 'package:flutter/widgets.dart';
import '../modules/splash/splash_page.dart';
import '../modules/login/login_page.dart';
import '../modules/receitas/receita_detalhe_page.dart';

// deps (confira os caminhos!)
import '../modules/auth/service/auth_service.dart';
import '../modules/auth/repositories/auth_repository.dart';

class AppRoutes {
  static const String home = '/';
  static const String splash = '/splash';
  static const String login = '/login';
  static const String receitaDetalhe = '/receita/detalhe';

  static Future<Map<String, WidgetBuilder>> getRoutes() async {
    final authService = AuthService();
    final authRepository = AuthRepository();

    return {
      splash: (_) => SplashPage(authRepository: authRepository),
      login: (_) =>
          LoginPage(authService: authService, authRepository: authRepository),
      home: (_) => ReceitasPage(authRepository: authRepository),
      receitaDetalhe: (context) {
        final id = ModalRoute.of(context)!.settings.arguments as int;
        return ReceitaDetalhePage(id: id);
      },
    };
  }
}
