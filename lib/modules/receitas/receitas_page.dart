// lib/modules/receitas/receitas_page.dart
import 'package:flutter/material.dart';
import '../../app/app_routes.dart' as routes;
import '../../core/style/brand.dart';
import '../../modules/auth/repositories/auth_repository.dart';
import '../../shared/widgets/glass_card.dart';
import 'receitas_repository.dart';

class ReceitasPage extends StatefulWidget {
  final AuthRepository authRepository;
  const ReceitasPage({super.key, required this.authRepository});

  @override
  State<ReceitasPage> createState() => _ReceitasPageState();
}

class _ReceitasPageState extends State<ReceitasPage> {
  final _repo = ReceitasRepository();

  final _items = <ReceitaItem>[];
  bool _loadingInitial = true;
  bool _loadingMore = false;
  String? _error;

  static const int _pageSize = 12;
  int _skip = 0;
  int _total = 0;

  final _scrollCtrl = ScrollController();

  @override
  void initState() {
    super.initState();
    _fetchInitial();
    _scrollCtrl.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _logout() async {
    await widget.authRepository.clearToken();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(
      context,
      routes.AppRoutes.splash,
      (_) => false,
    );
  }

  Future<void> _fetchInitial() async {
    setState(() {
      _loadingInitial = true;
      _error = null;
      _items.clear();
      _skip = 0;
      _total = 0;
    });

    try {
      final page = await _repo.listar(limit: _pageSize, skip: 0);
      setState(() {
        _items.addAll(page.items);
        _total = page.total;
        _skip = page.skip + page.items.length;
      });
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loadingInitial = false);
    }
  }

  Future<void> _loadMore() async {
    if (_loadingMore || _items.length >= _total) return;
    setState(() => _loadingMore = true);
    try {
      final page = await _repo.listar(limit: _pageSize, skip: _skip);
      setState(() {
        _items.addAll(page.items);
        _skip += page.items.length;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Falha ao carregar mais: $e')));
      }
    } finally {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  void _onScroll() {
    if (_scrollCtrl.position.pixels >=
        _scrollCtrl.position.maxScrollExtent * 0.95) {
      _loadMore();
    }
  }

  PreferredSizeWidget _appBar() => AppBar(
    automaticallyImplyLeading: false,
    backgroundColor: Colors.transparent,
    elevation: 0,
    title: const Text('Receitas'),
    actions: [
      IconButton(
        onPressed: _logout,
        icon: const Icon(Icons.logout),
        tooltip: 'Sair',
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Fundo com gradient (mesmo mood do login)
      extendBodyBehindAppBar: true,
      appBar: _appBar(),
      body: Container(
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
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (_loadingInitial) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: GlassCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _error!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: _fetchInitial,
                  child: const Text('Tentar novamente'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (_items.isEmpty) {
      return Center(
        child: GlassCard(
          padding: const EdgeInsets.all(18),
          child: TextButton(
            onPressed: _fetchInitial,
            child: const Text('Sem resultados. Tocar para recarregar'),
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _fetchInitial,
      child: ListView.separated(
        controller: _scrollCtrl,
        padding: const EdgeInsets.fromLTRB(16, kToolbarHeight + 24, 16, 24),
        itemCount: _items.length + 1,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          if (index == _items.length) {
            if (_items.length >= _total) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: Text('• fim da lista •'),
                ),
              );
            }
            return Padding(
              padding: const EdgeInsets.all(12),
              child: Center(
                child: _loadingMore
                    ? const CircularProgressIndicator(strokeWidth: 2)
                    : const SizedBox.shrink(),
              ),
            );
          }

          final r = _items[index];
          return _RecipeTile(
            item: r,
            onTap: () {
              Navigator.pushNamed(
                context,
                routes.AppRoutes.receitaDetalhe,
                arguments: r.id,
              );
            },
          );
        },
      ),
    );
  }
}

class _RecipeTile extends StatelessWidget {
  final ReceitaItem item;
  final VoidCallback onTap;
  const _RecipeTile({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: EdgeInsets.zero,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Row(
          children: [
            _Thumb(url: item.image),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.star_rate_rounded, size: 18),
                        const SizedBox(width: 2),
                        Text(
                          // rating não vem no item básico -> só mostra preço/calorias
                          // se você incluiu no item, troque aqui:
                          'Calorias: ${item.caloriesPerServing} kcal',
                          style: TextStyle(
                            color: Colors.black.withOpacity(0.7),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right),
            const SizedBox(width: 8),
          ],
        ),
      ),
    );
  }
}

class _Thumb extends StatelessWidget {
  final String? url;
  const _Thumb({this.url});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.only(
        topLeft: Radius.circular(18),
        bottomLeft: Radius.circular(18),
      ),
      child: SizedBox(
        width: 96,
        height: 86,
        child: url == null
            ? Container(
                color: Colors.black12,
                child: const Center(child: Icon(Icons.image_not_supported)),
              )
            : Image.network(url!, fit: BoxFit.cover),
      ),
    );
  }
}
