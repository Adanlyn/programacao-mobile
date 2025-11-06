class Env {
  static const String baseUrl = 'https://dummyjson.com';

  /// Endpoints
  static const String loginEndpoint = '/user/login';
  static const String recipesEndpoint = '/recipes';

  /// Timeout padrão (s)
  static const int requestTimeout = 10;

  /// Chaves de storage
  static const String tokenKey = 'auth_token';

  /// Lista/Paginação
  static const int defaultPageSize = 20;

  /// Mensagens padrão
  static const String genericError = 'Algo deu errado. Tente novamente.';
}
