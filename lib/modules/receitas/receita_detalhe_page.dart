// lib/modules/receitas/receita_detalhe_page.dart
import 'package:flutter/material.dart';
import 'receitas_repository.dart';

class ReceitaDetalhePage extends StatefulWidget {
  final int id;
  const ReceitaDetalhePage({super.key, required this.id});

  @override
  State<ReceitaDetalhePage> createState() => _ReceitaDetalhePageState();
}

class _ReceitaDetalhePageState extends State<ReceitaDetalhePage> {
  final _repo = ReceitasRepository();
  ReceitaDetalhe? _data;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final d = await _repo.detalhe(widget.id);
      setState(() => _data = d);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Detalhes da Receita')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? _ErrorView(message: _error!, onRetry: _fetch)
          : _data == null
          ? const Center(child: Text('Receita não encontrada'))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _HeroImage(url: _data!.image),
                  const SizedBox(height: 16),
                  Text(
                    _data!.name,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      _ChipInfo(
                        icon: Icons.timer_outlined,
                        label:
                            '${_data!.prepTimeMinutes + _data!.cookTimeMinutes} min',
                      ),
                      _ChipInfo(
                        icon: Icons.local_fire_department_outlined,
                        label: '${_data!.caloriesPerServing} kcal',
                      ),
                      _ChipInfo(
                        icon: Icons.people_alt_outlined,
                        label: '${_data!.servings} porções',
                      ),
                      _ChipInfo(
                        icon: Icons.star_rate_rounded,
                        label: _data!.rating.toStringAsFixed(1),
                      ),
                      if (_data!.cuisine != null)
                        _ChipInfo(icon: Icons.public, label: _data!.cuisine!),
                      if (_data!.mealType.isNotEmpty)
                        _ChipInfo(
                          icon: Icons.restaurant,
                          label: _data!.mealType.join(', '),
                        ),
                      _ChipInfo(
                        icon: Icons.leaderboard,
                        label: _data!.difficulty,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text('Ingredientes', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 6),
                  ..._data!.ingredients.map((i) => Text('• $i')),
                  const SizedBox(height: 16),
                  Text('Modo de preparo', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 6),
                  ..._data!.instructions.asMap().entries.map(
                    (e) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text('${e.key + 1}. ${e.value}'),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.red),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: onRetry,
              child: const Text('Tentar novamente'),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroImage extends StatelessWidget {
  final String? url;
  const _HeroImage({this.url});

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: url == null
            ? Container(
                color: Colors.black12,
                child: const Center(
                  child: Icon(Icons.image_not_supported, size: 48),
                ),
              )
            : Image.network(url!, fit: BoxFit.cover),
      ),
    );
  }
}

class _ChipInfo extends StatelessWidget {
  final IconData icon;
  final String label;
  const _ChipInfo({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Chip(avatar: Icon(icon, size: 18), label: Text(label));
  }
}
