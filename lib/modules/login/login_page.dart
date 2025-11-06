import 'dart:ui';
import 'package:flutter/material.dart';
import '../../app/app_routes.dart' as routes;
import '../auth/repositories/auth_repository.dart';
import '../auth/service/auth_service.dart';
import '../auth/models/auth_models.dart';
import '../../core/exceptions/app_exceptions.dart';
import '../../core/style/brand.dart';
import 'login_model.dart';
import 'login_controller.dart';

class LoginPage extends StatefulWidget {
  final AuthService authService;
  final AuthRepository authRepository;
  const LoginPage({
    super.key,
    required this.authService,
    required this.authRepository,
  });

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage>
    with SingleTickerProviderStateMixin {
  final _userCtrl = TextEditingController(text: 'emilys'); // demo
  final _passCtrl = TextEditingController(text: 'emilyspass'); // demo
  final _formKey = GlobalKey<FormState>();

  late final LoginController _controller;
  bool _loading = false;
  String? _error;
  bool _obscure = true;

  late final AnimationController _anim;
  late final Animation<double> _fadeIn;

  @override
  void initState() {
    super.initState();
    _controller = LoginController(
      service: widget.authService,
      repository: widget.authRepository,
    );
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeIn = CurvedAnimation(parent: _anim, curve: Curves.easeOutCubic);
    _anim.forward();
  }

  @override
  void dispose() {
    _userCtrl.dispose();
    _passCtrl.dispose();
    _anim.dispose();
    super.dispose();
  }

  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Campo obrigatório' : null;

  Future<void> _onSubmit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _error = null;
      _loading = true;
    });

    final model = LoginModel(
      username: _userCtrl.text,
      password: _passCtrl.text,
    );
    try {
      await _controller.doLogin(model);
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(
        context,
        routes.AppRoutes.home,
        (_) => false,
      );
    } on UnauthorizedException catch (e) {
      setState(() => _error = e.message);
    } on NetworkException catch (e) {
      setState(() => _error = e.message);
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    } catch (_) {
      setState(() => _error = 'Erro inesperado. Tente novamente.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      // Gradient de fundo
      body: Stack(
        fit: StackFit.expand,
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Brand.primary.withOpacity(0.9),
                  Brand.primary.withOpacity(0.6),
                  Brand.accent.withOpacity(0.5),
                ],
              ),
            ),
          ),
          // bolhas decorativas
          Positioned(
            top: -80,
            left: -60,
            child: _bubble(180, Brand.accent.withOpacity(0.25)),
          ),
          Positioned(
            bottom: -60,
            right: -40,
            child: _bubble(140, Colors.white.withOpacity(0.15)),
          ),

          // Conteúdo scrollável (teclado seguro)
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: FadeTransition(
                  opacity: _fadeIn,
                  child: _GlassCard(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: size.width < 420 ? size.width : 420,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Logo/Title
                              const SizedBox(height: 12),
                              const Icon(
                                Icons.restaurant_menu_rounded,
                                size: 54,
                                color: Brand.primary,
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Bem-vinda(o)!',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Entre para explorar receitas incríveis',
                                style: TextStyle(
                                  color: Colors.black.withOpacity(0.65),
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 18),

                              // Banner de erro
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 250),
                                child: (_error == null)
                                    ? const SizedBox.shrink()
                                    : Container(
                                        key: const ValueKey('error'),
                                        margin: const EdgeInsets.only(
                                          bottom: 12,
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 10,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFFFE2E2),
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                          border: Border.all(
                                            color: const Color(0xFFFF9D9D),
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            const Icon(
                                              Icons.error_outline,
                                              color: Colors.redAccent,
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                _error!,
                                                style: const TextStyle(
                                                  color: Colors.red,
                                                ),
                                              ),
                                            ),
                                            IconButton(
                                              onPressed: () =>
                                                  setState(() => _error = null),
                                              icon: const Icon(
                                                Icons.close,
                                                size: 18,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                              ),

                              // Campos
                              TextFormField(
                                controller: _userCtrl,
                                enabled: !_loading,
                                textInputAction: TextInputAction.next,
                                decoration: const InputDecoration(
                                  labelText: 'Usuário',
                                  hintText: 'ex.: emilys',
                                  prefixIcon: Icon(Icons.person_outline),
                                ),
                                validator: _required,
                              ),
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: _passCtrl,
                                enabled: !_loading,
                                obscureText: _obscure,
                                onFieldSubmitted: (_) => _onSubmit(),
                                decoration: InputDecoration(
                                  labelText: 'Senha',
                                  hintText: 'ex.: emilyspass',
                                  prefixIcon: const Icon(Icons.lock_outline),
                                  suffixIcon: IconButton(
                                    onPressed: () =>
                                        setState(() => _obscure = !_obscure),
                                    icon: Icon(
                                      _obscure
                                          ? Icons.visibility_off
                                          : Icons.visibility,
                                    ),
                                  ),
                                ),
                                validator: _required,
                              ),
                              const SizedBox(height: 16),

                              // Botão
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: _loading ? null : _onSubmit,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Brand.primary,
                                    foregroundColor: Colors.white,
                                  ),
                                  child: _loading
                                      ? const SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                          ),
                                        )
                                      : const Text('Entrar'),
                                ),
                              ),

                              const SizedBox(height: 10),

                              // Ajuda (exemplo)
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bubble(double size, Color color) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(shape: BoxShape.circle, color: color),
  );
}

class _GlassCard extends StatelessWidget {
  final Widget child;
  const _GlassCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.65),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white.withOpacity(0.5)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 24,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}
