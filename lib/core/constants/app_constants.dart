class AppConstants {
  // App Branding
  static const String appName = 'KMT Shop';

  // API Configuration
  static const String baseUrl = 'https://fakestoreapi.com';
  
  // Endpoints
  static const String productsEndpoint = '/products';
  static const String categoriesEndpoint = '/products/categories';
  static const String loginEndpoint = '/auth/login';
  static const String usersEndpoint = '/users';

  static String productByIdEndpoint(int id) => '$productsEndpoint/$id';
  static String productsByCategoryEndpoint(String category) => '$productsEndpoint/category/$category';
  static String userByIdEndpoint(int id) => '$usersEndpoint/$id';

  // Local Storage (Hive) Boxes & Keys
  static const String sessionBoxName = 'session_box';
  static const String cartBoxName = 'cart_box';
  static const String productsBoxName = 'products_box';

  static const String tokenKey = 'auth_token';
  static const String userKey = 'auth_user';
  static const String cartItemsKey = 'cart_items';
  static const String productsKey = 'cached_products';
  static const String categoriesKey = 'cached_categories';

  // Default Test Credentials
  static const String demoUsername = 'Kidus';
  static const String demoPassword = '83r5^_';

  // Networking Timeouts
  static const Duration connectTimeout = Duration(seconds: 15);
}
