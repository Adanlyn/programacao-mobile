// lib/modules/splash/splash_page.dart
import 'package:flutter/material.dart';
import '../auth/repositories/auth_repository.dart';
import '../../app/app_routes.dart' as routes;

class SplashPage extends StatefulWidget {
  final AuthRepository authRepository;
  const SplashPage({super.key, required this.authRepository});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    // pequena fila para garantir contexto montado
    Future.microtask(_decideStartRoute);
  }

  Future<void> _decideStartRoute() async {
    final logged = await widget.authRepository.isLoggedIn();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(
      context,
      logged ? routes.AppRoutes.home : routes.AppRoutes.login,
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
