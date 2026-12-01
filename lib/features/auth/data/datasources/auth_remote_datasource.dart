import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../models/auth_response_model.dart';
import '../models/login_request_model.dart';
import '../models/signup_request_model.dart';

abstract class AuthRemoteDataSource {
  Future<AuthResponseModel> login(LoginRequestModel req);
  Future<AuthResponseModel> signup(SignupRequestModel req);
  Future<void> logout();
  Future<UserModel> getCurrentUser();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final ApiClient _api;
  AuthRemoteDataSourceImpl(this._api);

  @override
  Future<AuthResponseModel> login(LoginRequestModel req) async {
    final res = await _api.post(ApiEndpoints.login, data: req.toJson());
    return AuthResponseModel.fromJson(res['data']);
  }

  @override
  Future<AuthResponseModel> signup(SignupRequestModel req) async {
    final res = await _api.post(ApiEndpoints.signup, data: req.toJson());
    return AuthResponseModel.fromJson(res['data']);
  }

  @override
  Future<void> logout() => _api.post(ApiEndpoints.logout);

  @override
  Future<UserModel> getCurrentUser() async {
    final res = await _api.get(ApiEndpoints.me);
    final data = res['data'];
    if (data is! Map) {
      throw Exception('Invalid /api/auth/me response');
    }
    final user = data['user'];
    if (user is! Map) {
      throw Exception('Invalid /api/auth/me user payload');
    }
    return UserModel.fromJson(user.cast<String, dynamic>());
  }
}
