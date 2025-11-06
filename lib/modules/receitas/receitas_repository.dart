import 'package:api_dummyjson_app/core/api_client.dart';

class ReceitaItem {
  final int id;
  final String name;
  final String? image;
  final double rating;
  final int caloriesPerServing;

  ReceitaItem({
    required this.id,
    required this.name,
    required this.rating,
    required this.caloriesPerServing,
    this.image,
  });

  factory ReceitaItem.fromMap(Map<String, dynamic> map) {
    return ReceitaItem(
      id: map['id'] as int,
      name: map['name'] as String,
      image: map['image'] as String?,
      rating: (map['rating'] as num?)?.toDouble() ?? 0.0,
      caloriesPerServing: (map['caloriesPerServing'] as num?)?.toInt() ?? 0,
    );
  }
}

class ReceitasPageResult {
  final List<ReceitaItem> items;
  final int total;
  final int skip;
  final int limit;

  ReceitasPageResult({
    required this.items,
    required this.total,
    required this.skip,
    required this.limit,
  });
}

class ReceitaDetalhe {
  final int id;
  final String name;
  final String? image;
  final double rating;
  final String? cuisine;
  final List<String> mealType; // ex.: ["Breakfast","Snack"]
  final int caloriesPerServing;
  final int prepTimeMinutes;
  final int cookTimeMinutes;
  final int servings;
  final String difficulty; // ex.: "Easy"
  final List<String> ingredients;
  final List<String> instructions; // passos

  ReceitaDetalhe({
    required this.id,
    required this.name,
    this.image,
    required this.rating,
    this.cuisine,
    required this.mealType,
    required this.caloriesPerServing,
    required this.prepTimeMinutes,
    required this.cookTimeMinutes,
    required this.servings,
    required this.difficulty,
    required this.ingredients,
    required this.instructions,
  });

  factory ReceitaDetalhe.fromMap(Map<String, dynamic> map) {
    List<String> _asList(dynamic v) =>
        (v is List) ? v.whereType<String>().toList() : const <String>[];

    return ReceitaDetalhe(
      id: map['id'] as int,
      name: map['name'] as String,
      image: map['image'] as String?,
      rating: (map['rating'] as num?)?.toDouble() ?? 0,
      cuisine: map['cuisine'] as String?,
      mealType: _asList(map['mealType']),
      caloriesPerServing: (map['caloriesPerServing'] as num?)?.toInt() ?? 0,
      prepTimeMinutes: (map['prepTimeMinutes'] as num?)?.toInt() ?? 0,
      cookTimeMinutes: (map['cookTimeMinutes'] as num?)?.toInt() ?? 0,
      servings: (map['servings'] as num?)?.toInt() ?? 1,
      difficulty: map['difficulty'] as String? ?? '–',
      ingredients: _asList(map['ingredients']),
      instructions: _asList(map['instructions']),
    );
  }
}

class ReceitasRepository {
  final ApiClient _api;
  ReceitasRepository({ApiClient? api}) : _api = api ?? ApiClient();

  Future<ReceitasPageResult> listar({
    int limit = 10,
    int skip = 0,
    String? q,
  }) async {
    final query = <String, String>{
      'limit': '$limit',
      'skip': '$skip',
      if (q != null && q.isNotEmpty) 'q': q,
    };

    final json = await _api.getJson('/recipes', query: query);
    final list = (json['recipes'] as List).cast<Map<String, dynamic>>();
    final items = list.map(ReceitaItem.fromMap).toList();

    return ReceitasPageResult(
      items: items,
      total: (json['total'] as num?)?.toInt() ?? items.length,
      skip: (json['skip'] as num?)?.toInt() ?? skip,
      limit: (json['limit'] as num?)?.toInt() ?? limit,
    );
  }

  Future<ReceitaDetalhe> detalhe(int id) async {
    final json = await _api.getJson('/recipes/$id');
    return ReceitaDetalhe.fromMap(json);
  }
}
