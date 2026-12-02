# Authentication

This Flutter app uses the **GetX + Clean Architecture** structure below for
email/password authentication:

```text
Presentation
  LoginController / SignupController / AuthController
  LoginScreen / SignupScreen

Domain
  AuthRepository
  LoginUseCase / SignupUseCase / LogoutUseCase / GetCurrentUserUseCase
  UserEntity

Data
  AuthRemoteDataSource
  AuthRepositoryImpl
  LoginRequestModel / SignupRequestModel / AuthResponseModel

Infrastructure
  DioClient / AuthInterceptor
  SecureStorageService
  AuthMiddleware / GuestMiddleware
```

## 1. Backend API contract

The client expects a JSON response with this shape:

```json
{
  "success": true,
  "message": "OK",
  "data": {
    "access_token": "eyJ...",
    "refresh_token": "eyJ...",
    "user": {
      "id": "123",
      "name": "Example User",
      "email": "user@example.com",
      "avatar": null
    }
  }
}
```

Required endpoints:

| Method | Endpoint | Purpose |
|---|---|---|
| `POST` | `/api/auth/register` | Create an account |
| `POST` | `/api/auth/login` | Start a session |
| `POST` | `/api/auth/logout` | Revoke the server session |
| `POST` | `/api/auth/refresh` | Exchange a refresh token |
| `GET` | `/api/auth/me` | Restore the current user |

Registration accepts `name`, `email`, and `password`, plus an optional `phone`
field when provided.

Registration and login should return the same `data` shape. Refresh should
return:

```json
{
  "data": {
    "access_token": "new-access-token",
    "refresh_token": "new-refresh-token"
  }
}
```

The refresh endpoint must accept:

```json
{
  "refresh_token": "eyJ..."
}
```

Error responses should use:

```json
{
  "success": false,
  "message": "Invalid credentials",
  "errors": {
    "email": ["The email is not valid"]
  }
}
```

## 2. Environment configuration

Create an environment file:

```text
# .env.development
ENV=development
BASE_URL=https://api.example.com
```

Initialize it before `runApp`:

```dart
import 'package:flutter/material.dart';

import 'app/app.dart';
import 'app/app_initializer.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  const env = String.fromEnvironment(
    'ENV',
    defaultValue: 'development',
  );

  await AppInitializer.init(env);
  runApp(const App());
}
```

Run with an environment override:

```powershell
flutter run --dart-define=ENV=development
flutter run --dart-define=ENV=production
```

For production, build `BASE_URL` through a platform-safe secret/remote config
system. Never commit real credentials or signing secrets to the repository.

## 3. Dependency registration

The app registers services and auth components once at startup:

```dart
import 'package:get/get.dart';

import '../../core/network/api_client.dart';
import '../../core/network/dio_client.dart';
import '../../core/storage/local_storage_service.dart';
import '../../core/storage/secure_storage_service.dart';
import '../../features/auth/data/datasources/auth_remote_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/get_current_user_usecase.dart';
import '../../features/auth/domain/usecases/login_usecase.dart';
import '../../features/auth/domain/usecases/logout_usecase.dart';
import '../../features/auth/domain/usecases/signup_usecase.dart';
import '../../features/auth/presentation/controllers/auth_controller.dart';
import '../../core/network/network_info.dart';

class GlobalBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(SecureStorageService(), permanent: true);
    Get.put(LocalStorageService(), permanent: true);
    Get.put(NetworkInfo(), permanent: true);

    Get.put(DioClient(Get.find()), permanent: true);
    Get.put(ApiClient(Get.find()), permanent: true);

    Get.lazyPut<AuthRemoteDataSource>(
      () => AuthRemoteDataSourceImpl(Get.find()),
      fenix: true,
    );
    Get.lazyPut<AuthRepository>(
      () => AuthRepositoryImpl(Get.find(), Get.find()),
      fenix: true,
    );
    Get.lazyPut(() => LoginUseCase(Get.find()), fenix: true);
    Get.lazyPut(() => SignupUseCase(Get.find()), fenix: true);
    Get.lazyPut(() => LogoutUseCase(Get.find()), fenix: true);
    Get.lazyPut(
      () => GetCurrentUserUseCase(Get.find()),
      fenix: true,
    );
    Get.put(
      AuthController(Get.find(), Get.find(), Get.find()),
      permanent: true,
    );
  }
}
```

## 4. Secure token storage

The access and refresh tokens are stored in platform secure storage:

```dart
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../constants/storage_keys.dart';

class SecureStorageService {
  final _storage = const FlutterSecureStorage();

  Future<void> saveTokens({
    required String access,
    String? refresh,
  }) async {
    await _storage.write(
      key: StorageKeys.accessToken,
      value: access,
    );

    if (refresh != null) {
      await _storage.write(
        key: StorageKeys.refreshToken,
        value: refresh,
      );
    }
  }

  Future<String?> get accessToken =>
      _storage.read(key: StorageKeys.accessToken);

  Future<String?> get refreshToken =>
      _storage.read(key: StorageKeys.refreshToken);

  Future<void> clear() => _storage.deleteAll();
}
```

Use secure storage for credentials and tokens. Do not store passwords or
refresh tokens in plain `GetStorage`, SharedPreferences, SQLite, or logs.
Login and registration also cache the returned user profile in secure storage.
On startup, `/api/auth/me` refreshes that profile. If the request fails for a
non-authentication reason, the cached profile keeps the existing session
available; an unauthorized response clears the profile and tokens. Logging
out clears both.

## 5. Auth controller

`AuthController` is the global source of truth for the current session:

```dart
class AuthController extends GetxController {
  final AuthRepository repo;
  final GetCurrentUserUseCase getCurrentUser;
  final LogoutUseCase logoutUseCase;

  AuthController(this.repo, this.getCurrentUser, this.logoutUseCase);

  final Rxn<UserEntity> user = Rxn<UserEntity>();

  bool get isLoggedIn => user.value != null;

  Future<void> restoreSession() async {
    if (!await repo.hasToken()) {
      user.value = null;
      return;
    }

    final cachedUser = await repo.getCachedUser();
    final result = await getCurrentUser(const NoParams());
    await result.fold<Future<void>>(
      (failure) async {
        if (failure is UnauthorizedFailure) {
          user.value = null;
          await repo.clearLocalSession();
        } else {
          user.value = cachedUser;
        }
      },
      (currentUser) async {
        user.value = currentUser;
        await repo.cacheUser(currentUser);
      },
    );
  }

  void setUser(UserEntity value) => user.value = value;

  Future<void> logout() async {
    await logoutUseCase(const NoParams());
    user.value = null;
    Get.offAllNamed(AppRoutes.login);
  }
}
```

## 6. Session restore

The splash screen should restore the token-backed session before routing:

```dart
import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../presentation/controllers/auth_controller.dart';

class SplashController extends GetxController {
  @override
  void onReady() {
    super.onReady();
    boot();
  }

  Future<void> boot() async {
    final auth = Get.find<AuthController>();
    await auth.restoreSession();

    Get.offAllNamed(
      auth.isLoggedIn ? AppRoutes.home : AppRoutes.login,
    );
  }
}
```

If `/api/auth/me` returns `401`, the auth interceptor attempts a refresh and
the controller clears the local session if authentication still fails. Other
server or connectivity failures retain the cached profile and token so a
temporary outage does not force the user to sign in again.

## 7. Login

### Request model

```dart
class LoginRequestModel {
  final String email;
  final String password;

  const LoginRequestModel({
    required this.email,
    required this.password,
  });

  Map<String, dynamic> toJson() => {
        'email': email,
        'password': password,
      };
}
```

### Controller

```dart
class LoginController extends GetxController {
  final LoginUseCase loginUseCase;

  LoginController(this.loginUseCase);

  final formKey = GlobalKey<FormState>();
  final emailCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();
  final isLoading = false.obs;
  final obscure = true.obs;

  Future<void> submit() async {
    if (!(formKey.currentState?.validate() ?? false)) return;

    isLoading.value = true;
    final result = await loginUseCase(
      LoginParams(
        emailCtrl.text.trim(),
        passwordCtrl.text,
      ),
    );
    isLoading.value = false;

    result.fold(
      (failure) => AppDialog.showError(failure.message),
      (user) {
        Get.find<AuthController>().setUser(user);
        Get.offAllNamed(AppRoutes.home);
      },
    );
  }
}
```

### Form validation

```dart
class FormValidator {
  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required';
    }

    final valid = RegExp(
      r'^[\w.-]+@([\w-]+\.)+[\w-]{2,}$',
    ).hasMatch(value.trim());

    return valid ? null : 'Enter a valid email';
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 12) {
      return 'Minimum 12 characters';
    }
    return null;
  }
}
```

Disable the submit button and show a loader while `isLoading` is true.

## 8. Sign up

Registration uses the same flow but sends a name:

```dart
class SignupParams {
  final String name;
  final String email;
  final String password;
  final String? phone;

  const SignupParams(this.name, this.email, this.password, {this.phone});
}

Future<void> submit() async {
  if (!(formKey.currentState?.validate() ?? false)) return;

  isLoading.value = true;
  final result = await signupUseCase(
    SignupParams(
      nameCtrl.text.trim(),
      emailCtrl.text.trim(),
      passwordCtrl.text,
      phone: phoneCtrl.text.trim().isEmpty ? null : phoneCtrl.text.trim(),
    ),
  );
  isLoading.value = false;

  result.fold(
    (failure) => AppDialog.showError(failure.message),
    (user) {
      Get.find<AuthController>().setUser(user);
      Get.offAllNamed(AppRoutes.home);
    },
  );
}
```

Common validation rules:

```text
Name:       required
Email:      required and syntactically valid
Phone:      optional; if provided, use 7-15 digits
Password:   at least 12 characters
Consent:    Terms and Privacy Policy must be accepted
```

Backend validation is mandatory. Never rely on the UI validation alone.

## 9. Repository

The repository converts remote/token operations into `Either<Failure, Value>`:

```dart
class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remote;
  final SecureStorageService storage;

  AuthRepositoryImpl(this.remote, this.storage);

  @override
  Future<Either<Failure, UserEntity>> login(
    String email,
    String password,
  ) async {
    try {
      final response = await remote.login(
        LoginRequestModel(email: email, password: password),
      );

      await storage.saveTokens(
        access: response.accessToken,
        refresh: response.refreshToken,
      );

      return Right(response.user);
    } catch (error) {
      return Left(ErrorHandler.toFailure(error));
    }
  }

  @override
  Future<Either<Failure, Unit>> logout() async {
    try {
      await remote.logout();
    } catch (_) {
      // Always clear the local session even if logout is offline.
    }

    await storage.clear();
    return const Right(unit);
  }
}
```

## 10. Adding Bearer tokens and refresh

`AuthInterceptor` adds the access token to each request:

```dart
options.headers['Authorization'] = 'Bearer $accessToken';
```

On `401`, it may exchange the refresh token and retry once:

```dart
class AuthInterceptor extends QueuedInterceptor {
  final Dio dio;
  final SecureStorageService storage;

  AuthInterceptor(this.dio, this.storage);

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final accessToken = await storage.accessToken;
    if (accessToken != null) {
      options.headers['Authorization'] = 'Bearer $accessToken';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException error,
    ErrorInterceptorHandler handler,
  ) async {
    final isAuthCall =
        error.requestOptions.path.contains('/api/auth/');

    if (error.response?.statusCode != 401 || isAuthCall) {
      handler.next(error);
      return;
    }

    final refreshToken = await storage.refreshToken;
    if (refreshToken == null) {
      await storage.clear();
      handler.next(error);
      return;
    }

    try {
      final refreshDio = Dio(
        BaseOptions(baseUrl: AppConfig.baseUrl),
      );

      final response = await refreshDio.post(
        ApiEndpoints.refreshToken,
        data: {'refresh_token': refreshToken},
      );

      final data =
          (response.data as Map<String, dynamic>)['data']
              as Map<String, dynamic>;

      await storage.saveTokens(
        access: data['access_token'] as String,
        refresh: data['refresh_token'] as String?,
      );

      final options = error.requestOptions;
      options.headers['Authorization'] =
          'Bearer ${data['access_token']}';

      handler.resolve(await dio.fetch(options));
    } catch (_) {
      await storage.clear();
      handler.next(error);
    }
  }
}
```

The clean refresh `Dio` instance avoids recursively invoking auth interceptors.
Mark refresh requests with a retry guard if upgrading this implementation.

## 11. Route protection

Protect private routes with `AuthMiddleware`:

```dart
class AuthMiddleware extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    final auth = Get.find<AuthController>();

    return auth.isLoggedIn
        ? null
        : const RouteSettings(name: AppRoutes.login);
  }
}
```

Protect login and registration routes with `GuestMiddleware`:

```dart
class GuestMiddleware extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    final auth = Get.find<AuthController>();

    return auth.isLoggedIn
        ? const RouteSettings(name: AppRoutes.home)
        : null;
  }
}
```

Then enable the appropriate middleware:

```dart
GetPage(
  name: AppRoutes.login,
  page: () => const LoginScreen(),
  binding: AuthBinding(),
  middlewares: [GuestMiddleware()],
),

GetPage(
  name: AppRoutes.home,
  page: () => const HomeScreen(),
  middlewares: [AuthMiddleware()],
),
```

The home route and its screen must exist before route middleware can be enabled
for that page.

## 12. Logout

Logout should revoke the server session and then clear local state:

```dart
Future<Either<Failure, Unit>> logout() async {
  try {
    await remote.logout();
  } catch (_) {
    // Network failure must not leave a stale signed-in UI.
  }

  await storage.clear();
  return const Right(unit);
}
```

In the UI:

```dart
await Get.find<AuthController>().logout();
```

The controller navigates to login with `Get.offAllNamed`, removing the private
route stack.

## 13. Dio/API error handling

Convert Dio failures to application failures:

```dart
static ApiException fromDio(DioException error) {
  switch (error.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
      return const ApiException(
        'Connection timed out. Please try again.',
      );
    case DioExceptionType.connectionError:
      return const ApiException('No internet connection.');
    case DioExceptionType.badResponse:
      final data = error.response?.data;
      final statusCode = error.response?.statusCode;

      if (data is Map<String, dynamic>) {
        return ApiException(
          (data['message'] ?? 'Something went wrong').toString(),
          statusCode: statusCode,
          errors: data['errors'] is Map<String, dynamic>
              ? data['errors'] as Map<String, dynamic>
              : null,
        );
      }
      return ApiException(
        'Server error ($statusCode)',
        statusCode: statusCode,
      );
    default:
      return const ApiException('Unexpected error occurred.');
  }
}
```

## 14. Security checklist

- Never store passwords after successful login or signup.
- Use HTTPS in development and production.
- Store access/refresh tokens in secure storage.
- Prefer short-lived access tokens and revocable refresh tokens.
- Rotate refresh tokens if the backend supports rotation.
- Revoke refresh tokens and invalidate server sessions on logout.
- Add rate limiting and account lockout/risk controls on the backend.
- Hash passwords with Argon2id, scrypt, or bcrypt with unique salts.
- Use constant-time password verification.
- Reject invalid JSON and enforce strict request size limits.
- Validate and normalize email addresses on the backend.
- Use CSRF protection for cookie-based web authentication.
- For web, use secure, HTTP-only cookies rather than JavaScript-readable
  local storage when possible.
- Redact authorization headers and passwords from logs.
- Pin certificates or use platform network security controls where appropriate.
- Do not place secrets in Dart constants, `.env` files bundled with the app,
  or source control.
- Implement MFA/OTP, recovery codes, and account recovery only with
  expiration and abuse controls.

## 15. Testing

Test the public behavior, not implementation details.

### Repository login test

```dart
test('login saves tokens and returns the user', () async {
  // Arrange a fake remote datasource and fake secure storage.
  final result = await repository.login(
    'user@example.com',
    'password123',
  );

  result.fold(
    (failure) => fail(failure.message),
    (user) {
      expect(user.email, 'user@example.com');
    },
  );

  expect(await storage.accessToken, 'access-token');
});
```

Test these cases:

- Empty/invalid email
- Short password
- Password mismatch during signup
- Login success
- Login `401`
- Network timeout
- Malformed successful response
- Access token attached to private requests
- `401` refresh success and original request retry
- Refresh failure clears session
- Logout succeeds
- Logout fails but local session clears
- Session restore succeeds
- Session restore fails
- Logged-in guest route redirects home
- Logged-out private route redirects login

Use dependency injection and fake implementations; do not call a real backend
from widget/unit tests.

## 16. Required implementation wiring

The source currently contains an auth architecture, but these items must be
enabled or completed for it to run end to end:

1. Register storage, networking, repository, use cases, and `AuthController`
   in `GlobalBinding`.
2. Initialize dotenv and GetStorage in `main`.
3. Restore the session in `SplashController`.
4. Create and register a `/home` page.
5. Add a real `BASE_URL` to `.env.development`.
6. Match backend field names exactly (`access_token`, `refresh_token`,
   `user`, `name`, `email`, `avatar`).
7. Enable `GuestMiddleware` and `AuthMiddleware` only after the home route
   exists.
8. Confirm secure-storage behavior on every target platform.

## 17. Complete login flow

```text
User submits form
  -> validate locally
  -> LoginUseCase
  -> AuthRepository.login
  -> AuthRemoteDataSource.login
  -> POST /api/auth/login
  -> save access/refresh tokens
  -> set AuthController.user
  -> navigate to /home
```

## 18. Complete signup flow

```text
User submits registration form
  -> validate name/email/optional phone/password and required consent locally
  -> SignupUseCase
  -> AuthRepository.signup
  -> AuthRemoteDataSource.signup
  -> POST /api/auth/register with optional phone
  -> save access/refresh tokens
  -> set AuthController.user
  -> navigate to /home
```

## 19. Complete restore flow

```text
App starts
  -> splash boot
  -> read access token
  -> GET /api/auth/me
  -> set current user or clear failed session
  -> route to /home or /login
```