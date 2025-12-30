class AppConstants {
  // API Configuration
  static const String graphqlEndpoint = 'http://localhost:8081/graphql';
  static const String graphqlWsEndpoint = 'ws://localhost:8081/graphql';

  // Secure Storage Keys
  static const String authTokenKey = 'auth_token';
  static const String userIdKey = 'user_id';

  // French Categories
  static const List<String> categories = [
    'TRANSPORT',
    'ALIMENTATION',
    'HEBERGEMENT',
    'ACHATS',
    'SERVICES',
    'ENERGIE',
    'SANTE',
    'LOISIRS',
    'TECH',
    'MODE',
    'EDUCATION',
    'VERT',
    'AUTRE',
  ];

  // Category Display Names (French)
  static const Map<String, String> categoryNames = {
    'TRANSPORT': 'Transport',
    'ALIMENTATION': 'Alimentation',
    'HEBERGEMENT': 'Hébergement',
    'ACHATS': 'Achats',
    'SERVICES': 'Services',
    'ENERGIE': 'Énergie',
    'SANTE': 'Santé',
    'LOISIRS': 'Loisirs',
    'TECH': 'Technologie',
    'MODE': 'Mode',
    'EDUCATION': 'Éducation',
    'VERT': 'Vert',
    'AUTRE': 'Autre',
  };

  // Category Icons
  static const Map<String, String> categoryIcons = {
    'TRANSPORT': 'Car',
    'ALIMENTATION': 'Food',
    'HEBERGEMENT': 'Home',
    'ACHATS': 'Shop',
    'SERVICES': 'Service',
    'ENERGIE': 'Energy',
    'SANTE': 'Health',
    'LOISIRS': 'Leisure',
    'TECH': 'Tech',
    'MODE': 'Fashion',
    'EDUCATION': 'Education',
    'VERT': 'Green',
    'AUTRE': 'Other',
  };

  // Currencies
  static const List<String> currencies = ['EUR', 'USD', 'GBP'];

  // Pagination
  static const int defaultPageSize = 20;

  // Carbon Budget Default (in grams)
  static const double defaultCarbonBudget = 100000.0; // 100 kg CO2
}
