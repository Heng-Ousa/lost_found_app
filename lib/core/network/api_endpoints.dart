class ApiEndpoints {
  ApiEndpoints._();

  // Auth
  static const login = '/api/auth/login';
  static const googleMobile = '/api/auth/google/mobile';
  static const signup = '/api/auth/register';
  static const logout = '/api/auth/logout';
  static const refreshToken = '/api/auth/refresh';
  static const me = '/api/users/me';
  static const pushInstallations = '$me/push-installations';
  static const forgotPassword = '/api/auth/forgot-password';

  // Products
  static const products = '/products';
  static String productDetail(String id) => '/products/$id';
}
