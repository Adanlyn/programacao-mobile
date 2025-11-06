// lib/main.dart
import 'package:flutter/material.dart';
import 'app/app_routes.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final routes = await AppRoutes.getRoutes(); // cria as rotas com deps
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      initialRoute: AppRoutes.splash,
      routes: routes,
    ),
  );
}
