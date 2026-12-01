# Authentication, Onboarding, and Startup Flow

This document describes the app's current startup and authentication behavior:
first-launch onboarding, session restoration, login, signup, and logout.

## Flow chart

```mermaid
flowchart TD
    A([App starts]) --> B["main(): initialize Flutter bindings"]
    B --> C["Load environment, GetStorage, translations"]
    C --> D["Open /splash"]
    D --> E["SplashController.onReady() runs"]
    E --> F{"onboarding_done is true?"}

    F -- No --> G["Open /onboarding"]
    G --> H{"Skip or finish all 3 pages?"}
    H -- No --> G
    H -- Yes --> I["Persist onboarding_done = true"]
    I --> J["Restore session"]

    F -- Yes --> J
    J --> K{"Secure access token exists?"}
    K -- No --> L["Set in-memory user to null"]
    L --> M["Open /login"]
    K -- Yes --> N["GET /api/auth/me with Bearer token"]
    N --> O{"Current-user request succeeds?"}
    O -- Yes --> P["Store returned user in AuthController"]
    P --> Q["Open /home"]
    O -- No --> R["Clear in-memory user and local tokens"]
    R --> M
    J -- "Unexpected exception" --> S["Log error and show message"]
    S --> M

    M --> T{"Login or signup succeeds?"}
    T -- No --> U["Show API/error message; stay on auth screen"]
    U --> M
    T -- "Login succeeds" --> V["Save tokens; set in-memory user"]
    T -- "Signup succeeds" --> V
    V --> Q

    Q --> W["User chooses logout"]
    W --> X["Attempt remote logout; clear secure storage"]
    X --> Y["Clear in-memory user"]
    Y --> M
```

## Step-by-step behavior

### 1. App initialization

1. `main()` initializes Flutter.
2. `AppInitializer` loads the selected `.env` file, initializes `GetStorage`,
   and loads translations.
3. `App` creates the GetX app and opens the `/splash` route.
4. The global binding registers storage, networking, and the permanent
   `AuthController`.
5. `SplashBinding` eagerly creates `SplashController`. This is important:
   its `onReady()` starts the startup flow.

### 2. First launch and onboarding

1. `SplashController` reads `onboarding_done` from `GetStorage`.
2. If the value is absent or false, splash replaces the route with `/onboarding`.
   Session restoration is deferred until onboarding is skipped or completed.
3. Onboarding contains three pages. The user can move through them, skip them,
   or select **Get started** on the final page.
4. Completing or skipping writes `onboarding_done = true`. This setting is
   separate from authentication tokens and remains set after logout.
5. The app then restores any existing session. A valid session goes to `/home`;
   otherwise the user goes to `/login`.

### 3. Later launches and session restoration

1. If `onboarding_done` is true, splash skips onboarding and calls
   `AuthController.restoreSession()`.
2. If secure storage has no access token, the in-memory user is set to null and
   the app opens `/login`.
3. If an access token exists, the app requests `GET /api/auth/me`.
4. `AuthInterceptor` attaches the access token as a Bearer token. If the server
   returns 401, the interceptor attempts a refresh when a refresh token exists,
   saves the refreshed tokens, and retries the request.
5. If `/me` succeeds, the returned user is stored in memory and splash opens
   `/home`.
6. If `/me` fails, the current implementation clears the in-memory user and
   clears local tokens without making another remote logout request, then
   opens `/login`.
7. An unexpected exception during startup is logged; the app navigates to
   `/login` and displays an error message.

The access and refresh tokens are stored in `FlutterSecureStorage`. The current
user is held in memory by `AuthController`; it is not reconstructed from a
local user cache.

### 4. Login

1. The login form validates its input.
2. `LoginController` trims the email and calls `LoginUseCase`.
3. The repository sends the request to `POST /api/auth/login`.
4. On success, the repository saves the returned tokens in secure storage and
   returns the user.
5. `LoginController` sets the user in `AuthController` and replaces the route
   stack with `/home`.
6. On failure, the controller displays the returned error and remains on the
   login screen.

### 5. Signup

1. The signup form validates its input.
2. `SignupController` trims the name and email and calls `SignupUseCase`.
3. The repository sends the request to `POST /api/auth/register`.
4. On success, the repository saves the returned tokens; the controller sets
   the returned user in `AuthController` and navigates to `/home`.
5. On failure, the controller displays the returned error and remains on the
   signup screen.

### 6. Logout

1. The home screen calls `AuthController.logout()`.
2. The repository attempts `POST /api/auth/logout`. A remote logout failure is
   ignored so local credentials are still cleared.
3. The repository clears secure storage.
4. The controller clears the in-memory user and replaces the route stack with
   `/login`.
5. The onboarding completion flag is not cleared, so onboarding is not shown
   again after logout.

## Routes and guards

| Route | Purpose | Current guard behavior |
| --- | --- | --- |
| `/splash` | Startup and session restoration | Starts through `SplashBinding` |
| `/onboarding` | First-launch introduction | No auth guard |
| `/login` | Authenticate an existing account | `GuestMiddleware` sends an already authenticated user to `/home` |
| `/signup` | Create an account | `GuestMiddleware` sends an already authenticated user to `/home` |
| `/home` | Authenticated landing screen | No middleware is currently attached |

`AuthMiddleware` exists and redirects unauthenticated users to `/login`, but it
is not currently attached to `/home` or another route in `AppPages`. Therefore,
the current route table does not itself enforce authentication on the home
route. Attach the guard to routes that must only be available to authenticated
users.

## Storage and network summary

| Data | Storage | Used for |
| --- | --- | --- |
| `onboarding_done` | `GetStorage` | Decides whether first-launch onboarding should be shown |
| `access_token` | `FlutterSecureStorage` | Authenticates API requests and indicates a saved session |
| `refresh_token` | `FlutterSecureStorage` | Refreshes an expired access token |
| Current `UserEntity` | In-memory `AuthController` | Determines whether the current session is authenticated |

Authentication endpoints currently used:

- `POST /api/auth/login`
- `POST /api/auth/register`
- `POST /api/auth/logout`
- `GET /api/auth/me`
- `POST /api/auth/refresh` (called by the interceptor when required)

## Important current behavior

- Session restoration waits for `/api/auth/me`; the configured connection and
  receive timeouts are 20 seconds.
- Any failure returned by `/api/auth/me` currently clears the local session,
  including a temporary network/server failure. This is simple and safe against
  stale credentials, but a production app may want to distinguish an expired
  or unauthorized session from a temporary connectivity error.
- The home route is not currently protected by `AuthMiddleware`; route-level
  protection should be added before treating it as an authorization boundary.