class ApiEndpoints {
  ApiEndpoints._();

  // Auth
  static const login = '/api/auth/login';
  static const signup = '/api/auth/register';
  static const logout = '/api/auth/logout';
  static const refreshToken = '/api/auth/refresh';
  static const me = '/api/auth/me';

  // Products
  static const products = '/products';
  static String productDetail(String id) => '/products/$id';
}
