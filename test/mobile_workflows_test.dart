import 'package:l_f_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:l_f_app/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:l_f_app/features/auth/domain/usecases/logout_usecase.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mocktail/mocktail.dart';
import 'package:l_f_app/core/network/api_client.dart';
import 'package:l_f_app/features/auth/domain/entities/user_entity.dart';
import 'package:l_f_app/features/auth/presentation/controllers/auth_controller.dart';
import 'package:l_f_app/features/main_navigation/chat/chat_tab.dart';
import 'package:l_f_app/features/main_navigation/home/inbox.dart';
import 'package:l_f_app/features/main_navigation/profile/profile_tab.dart';
import 'package:l_f_app/features/ai/ai_api.dart';

class MockApi extends Mock implements ApiClient {}

class MockRepo extends Mock implements AuthRepository {}

class MockGet extends Mock implements GetCurrentUserUseCase {}

class MockLogout extends Mock implements LogoutUseCase {}

void main() {
  const user = UserEntity(id: 'me', name: 'Sam', email: 'sam@example.org');
  final api = MockApi();
  final item = {
    'id': 'wallet',
    'type': 'LOST',
    'name': 'Black wallet',
    'status': 'OPEN',
    'createdAt': '2026-01-01T00:00:00Z',
    'owner': {'id': 'other', 'name': 'Kim'},
  };
  void page(String path, List<Json> rows) {
    when(() => api.get(path, query: any(named: 'query'))).thenAnswer(
      (_) async => {
        'data': {'content': rows, 'hasNext': false},
      },
    );
  }

  setUp(() {
    Get.put<ApiClient>(api);
    final auth = AuthController(MockRepo(), MockGet(), MockLogout())
      ..setUser(user);
    Get.put<AuthController>(auth);
  });
  tearDown(Get.reset);

  testWidgets('inbox marks an unread notification and refreshes', (
    tester,
  ) async {
    page('/api/notifications/cursor', [
      {'id': 'n', 'message': 'Possible match', 'isRead': false},
    ]);
    when(
      () => api.patch('/api/notifications/n/read'),
    ).thenAnswer((_) async => {});
    await tester.pumpWidget(const MaterialApp(home: Inbox()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Possible match'));
    await tester.pumpAndSettle();
    verify(() => api.patch('/api/notifications/n/read')).called(1);
    verify(
      () => api.get('/api/notifications/cursor', query: any(named: 'query')),
    ).called(2);
  });

  testWidgets('chat opens, marks incoming messages read and sends a draft', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    const path = '/api/conversations/c/messages';
    page('/api/conversations/cursor', [
      {
        'id': 'c',
        'item': item,
        'userA': {'id': 'me', 'name': 'Sam'},
        'userB': {'id': 'other', 'name': 'Kim'},
        'unreadCount': 1,
      },
    ]);
    when(
      () => api.get('/api/items/wallet'),
    ).thenAnswer((_) async => {'data': item});
    page('$path/cursor', [
      {'id': 'm', 'senderId': 'other', 'text': 'Is this yours?'},
    ]);
    when(() => api.put('$path/m/read')).thenAnswer((_) async => {});
    when(
      () => api.post(path, data: any(named: 'data')),
    ).thenAnswer((_) async => {});
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: ChatTab())));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kim'));
    await tester.pumpAndSettle();
    expect(find.text('Is this yours?'), findsOneWidget);
    verify(() => api.put('$path/m/read')).called(1);
    await tester.enterText(find.byType(TextField), 'Yes');
    await tester.tap(find.byTooltip('Send message'));
    await tester.pumpAndSettle();
    final sent =
        verify(
              () => api.post(path, data: captureAny(named: 'data')),
            ).captured.single
            as Json;
    expect(sent['text'], 'Yes');
    expect(sent['clientRequestId'], isNotEmpty);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('profile groups returned and active reports separately', (
    tester,
  ) async {
    when(() => api.get('/api/users/me')).thenAnswer(
      (_) async => {
        'data': {'name': 'Sam', 'ratingAvg': 4.5},
      },
    );
    page('/api/items/my/cursor', [
      item,
      {...item, 'id': 'returned', 'status': 'RETURNED', 'name': 'Red bag'},
    ]);
    await tester.pumpWidget(
      GetMaterialApp(
        home: Scaffold(
          body: ProfileTab(user: user, onOpenSettings: () {}),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('My reports'));
    await tester.pumpAndSettle();
    expect(find.text('Black wallet'), findsOneWidget);
    await tester.tap(find.text('Closed'));
    await tester.pumpAndSettle();
    expect(find.text('Red bag'), findsOneWidget);
  });
}
