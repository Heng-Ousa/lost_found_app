import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart' hide Response;
import 'package:mocktail/mocktail.dart';
import 'package:l_f_app/core/network/dio_client.dart';
import 'package:l_f_app/features/ai/assistant_sheet.dart';
import 'package:l_f_app/features/ai/matches_screen.dart';
import 'package:l_f_app/features/ai/report_screen.dart';
import 'package:l_f_app/features/main_navigation/search/search_tab.dart';

class MockClient extends Mock implements DioClient {}

void main() {
  final requests = <RequestOptions>[];

  setUp(() {
    requests.clear();
    final dio = Dio();
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          requests.add(options);
          final Object data = switch (options.path) {
            '/api/item-matches' => [
              {
                'lostName': 'My backpack',
                'foundName': 'Blue school bag',
                'foundId': 'bag',
                'foundAt': null,
              },
            ],
            '/api/items/bag' => {
              'id': 'bag',
              'name': 'Blue school bag',
              'type': 'FOUND',
              'description': 'Found near the library',
            },
            '/api/categories' => [
              {'id': 'wallets', 'name': 'Wallets'},
            ],
            '/api/items/search/hybrid' => {
              'matches': [
                {
                  'item': {
                    'id': 'one',
                    'name': 'Black wallet',
                    'type': 'FOUND',
                    'category': {'name': 'Wallets'},
                    'photoUrls': [],
                  },
                },
              ],
            },
            '/api/ai/chatbot' => {
              'answer': 'Open Search to find a listing.',
              'itemIds': [],
            },
            '/api/ai/moderation/items' => {
              'decision': 'rejected',
              'reason': 'Remove the private number.',
            },
            _ => throw StateError('Unexpected request ${options.path}'),
          };
          handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 200,
              data: {'data': data},
            ),
          );
        },
      ),
    );
    final client = MockClient();
    when(() => client.dio).thenReturn(dio);
    Get.put<DioClient>(client);
  });
  tearDown(Get.reset);

  testWidgets('possible matches opens the found report', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: MatchesScreen()));
    await tester.pumpAndSettle();
    expect(requests.single.path, '/api/item-matches');
    await tester.tap(find.text('Blue school bag'));
    await tester.pumpAndSettle();
    expect(requests.last.path, '/api/items/bag');
    expect(find.text('Found near the library'), findsOneWidget);
  });

  testWidgets(
    'typing uses hybrid search and the photo action is inside the field',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: SearchTab())),
      );
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(TextField),
          matching: find.byTooltip('Search by photo'),
        ),
        findsOneWidget,
      );
      await tester.enterText(find.byType(TextField), 'wallet');
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();
      expect(requests.last.path, '/api/items/search/hybrid');
      expect(requests.last.data['query'], 'wallet');
      await tester.tap(find.text('Black wallet'));
      await tester.pumpAndSettle();
      expect(find.text('Black wallet'), findsNWidgets(2));
    },
  );

  testWidgets('assistant sheet sends history through the gateway', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: AssistantSheet())),
    );
    await tester.enterText(find.byType(TextField), 'Where do I search?');
    await tester.tap(find.byTooltip('Send'));
    await tester.pumpAndSettle();
    expect(find.text('Open Search to find a listing.'), findsOneWidget);
    expect(requests.single.data['history'], isEmpty);
  });

  testWidgets('moderation feedback keeps the editable draft open', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: ReportScreen()));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Item name'),
      'Wallet',
    );
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Wallets').last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Description'),
      'Private number',
    );
    final submit = find.text('Check report text');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await Scrollable.ensureVisible(tester.element(submit), alignment: 0.5);
    await tester.pumpAndSettle();
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(find.textContaining('Remove the private number.'), findsOneWidget);
    expect(requests.last.path, '/api/ai/moderation/items');
  });
}
