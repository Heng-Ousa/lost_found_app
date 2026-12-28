import 'dart:convert';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:l_f_app/features/location/models/location_visibility.dart';
import 'package:l_f_app/features/map/report_area.dart';
import 'package:l_f_app/features/ai/ai_api.dart';
import 'package:l_f_app/features/main_navigation/home/home_report_card.dart';
import 'package:l_f_app/features/item/models/item_model.dart';
import 'package:l_f_app/features/saved_item/widgets/bookmark_button.dart';
import 'dart:typed_data';
import 'package:image_picker/image_picker.dart';
import 'package:l_f_app/features/item_report/controllers/item_report_controller.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart' hide FormData, Response;
import 'package:mocktail/mocktail.dart';
import 'package:l_f_app/core/network/dio_client.dart';
import 'package:l_f_app/features/ai/assistant_sheet.dart';
import 'package:l_f_app/features/ai/matches_screen.dart';
import 'package:l_f_app/core/network/api_client.dart';
import 'package:l_f_app/features/item_report/models/create_item_request.dart';
import 'package:l_f_app/features/item_report/services/item_service.dart';

import 'package:l_f_app/features/item_report/bindings/item_report_binding.dart';
import 'package:l_f_app/features/item_report/views/item_report_page.dart';
import 'package:l_f_app/features/saved_item/controllers/saved_item_controller.dart';
import 'package:l_f_app/features/saved_item/repositories/saved_item_repository.dart';

import 'package:l_f_app/features/main_navigation/search/search_tab.dart';
import 'support/test_location.dart';

class MockSaved extends Mock implements SavedItemRepository {}

class MockClient extends Mock implements DioClient {}

void main() {
  final requests = <RequestOptions>[];

  setUp(() {
    registerTestLocation();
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
              'createdAt': '2026-01-01T00:00:00Z',
              'status': 'OPEN',
              'description': 'Found near the library',
            },
            '/api/items/report' || '/api/items' => {'id': 'report'},
            '/api/ai/suggestions/items' => {
              'suggestion': {
                'categoryId': 'wallets',
                'name': 'Suggested wallet',
                'brand': 'New brand',
                'color': 'Black',
              },
            },
            '/api/categories' => [
              {'id': 'wallets', 'name': 'Wallets'},
              {'id': 'bags', 'name': 'Bags'},
              {'id': 'keys', 'name': 'Keys'},
              {'id': 'phones', 'name': 'Phones'},
            ],
            '/api/items/cursor' => {
              'content': [
                for (final id in ['0.42', 'Nike Backpack', 'Nike Backpack'])
                  {
                    'id': id,
                    'name': id,
                    'status': 'OPEN',
                    'type': 'FOUND',
                    'category': {'id': 'keys', 'name': 'Keys'},
                  },
              ],
            },
            '/api/items/search/photo' => {
              'matches': [
                for (final score in [0.42, 0.94, 0.74])
                  if (!(options.data as FormData).fields.any(
                        (entry) => entry.key == 'categoryId',
                      ) ||
                      score < 0.7)
                    {
                      'score': score,
                      'item': {
                        'id': '$score',
                        'name': 'Item $score',
                        'type': 'FOUND',
                        'status': 'OPEN',
                      },
                    },
              ],
            },
            '/api/items/search/hybrid' => {
              'matches': [
                {
                  'item': {
                    'id': 'one',
                    'name': 'Black wallet',
                    'type': 'FOUND',
                    'createdAt': '2026-01-01T00:00:00Z',
                    'status': 'OPEN',
                    'category': {'id': 'wallets', 'name': 'Wallets'},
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
    Get.put(ApiClient(client));
    ItemReportBinding().dependencies();
    Get.put(SavedItemController(MockSaved()));
  });
  tearDown(Get.reset);

  test(
    'lost and found create and update payloads exclude the opposite field',
    () async {
      for (final type in ['LOST', 'FOUND']) {
        final request = CreateItemRequest(
          type: type,
          name: 'Wallet',
          categoryId: 'wallets',
          rewardAmount: 10,
          storageLocation: 'Office',
          locationLat: 11.56,
          locationLng: 104.92,
        );
        final data = request.toJson();
        expect(data['locationLat'], 11.56);
        expect(data['locationLng'], 104.92);
        expect(data.containsKey('rewardAmount'), type == 'LOST');
        expect(data.containsKey('storageLocation'), type == 'FOUND');
        await ItemService(Get.find()).createItem(request, [], id: 'report');
        expect(requests.last.method, 'PUT');
        final update = requests.last.data as Map;
        expect(update['locationLat'], 11.56);
        expect(update['locationLng'], 104.92);
        expect(update.containsKey('type'), false);
        expect(update.containsKey('rewardAmount'), type == 'LOST');
        expect(update.containsKey('storageLocation'), type == 'FOUND');
      }
    },
  );

  test('hidden requests omit both coordinates even with a stale draft', () {
    const request = CreateItemRequest(
      name: 'Wallet',
      type: 'LOST',
      categoryId: 'wallets',
      locationVisibility: LocationVisibility.hidden,
      locationLat: 11.567843,
      locationLng: 104.891234,
    );
    expect(request.toJson()['locationVisibility'], 'HIDDEN');
    expect(request.toJson().keys, isNot(contains('locationLat')));
    expect(request.toJson().keys, isNot(contains('locationLng')));
    expect(
      areaCenter(const LatLng(-1.125, 104.891234)),
      const LatLng(-1.12, 104.89),
    );
  });

  test('hidden and resolved items cannot reappear on the public map', () {
    for (final status in ['OPEN', 'CLOSED', 'RETURNED']) {
      for (final mode in ['HIDDEN', 'APPROXIMATE', 'UNKNOWN']) {
        final item = ItemModel.fromJson({
          'id': 'report',
          'name': 'Wallet',
          'type': 'FOUND',
          'status': status,
          'createdAt': '2026-01-01T00:00:00Z',
          'locationVisibility': mode,
          'locationLat': 11.56,
          'locationLng': 104.92,
        });
        expect(item.showsPublicArea, mode == 'APPROXIMATE' && status == 'OPEN');
        if (mode != 'APPROXIMATE') expect(item.locationLat, isNull);
      }
    }
  });

  testWidgets(
    'reporter previews an area, removes the location and submits privately',
    (tester) async {
      tester.view.physicalSize = const Size(375, 1800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        GetMaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => Get.to(() => const ItemReportPage()),
              child: const Text('Create'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Create'));
      await tester.pumpAndSettle();
      final controller = Get.find<ItemReportController>();
      controller.nameController.text = 'Wallet';
      controller.selectCategory('wallets');
      controller.location.value = const LatLng(11.567843, 104.891234);
      await tester.pumpAndSettle();
      final map = tester.widget<GoogleMap>(find.byType(GoogleMap));
      expect(map.markers, isEmpty);
      expect(map.circles.single.center, const LatLng(11.57, 104.89));
      expect(map.circles.single.radius, 800);
      await tester.tap(find.text('Remove'));
      await tester.pumpAndSettle();
      expect(controller.location.value, isNull);
      expect(controller.visibility.value, LocationVisibility.hidden);
      expect(find.byType(GoogleMap), findsNothing);
      await tester.tap(find.text('Submit report'));
      await tester.pumpAndSettle();
      expect(requests.last.path, '/api/items');
      final body = requests.last.data as Map;
      expect(body['locationVisibility'], 'HIDDEN');
      expect(body.containsKey('locationLat'), isFalse);
      expect(body.containsKey('locationLng'), isFalse);
      expect(find.text('Create'), findsOneWidget);
    },
  );

  testWidgets('editing a located report sends an explicit removal on save', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 1650);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    Get.delete<ItemReportController>(force: true);
    final original = ItemModel.fromJson({
      'id': 'report',
      'type': 'FOUND',
      'name': 'Wallet',
      'status': 'OPEN',
      'createdAt': '2026-01-01T00:00:00Z',
      'category': {'id': 'wallets', 'name': 'Wallets'},
      'storageLocation': 'Locker 2',
      'locationVisibility': 'APPROXIMATE',
      'locationLat': 11.567843,
      'locationLng': 104.891234,
    });
    ItemReportBinding(original).dependencies();
    await tester.pumpWidget(
      GetMaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Get.to(() => const ItemReportPage()),
            child: const Text('Edit'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    expect(find.byType(GoogleMap), findsOneWidget);
    await tester.tap(find.text('Hidden'));
    await tester.pumpAndSettle();
    expect(find.textContaining('remove the saved coordinates'), findsOneWidget);
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();
    expect(requests.last.method, 'PUT');
    expect(requests.last.path, '/api/items/report');
    final update = requests.last.data as Map;
    expect(update['locationVisibility'], 'HIDDEN');
    expect(update['storageLocation'], 'Locker 2');
    expect(update.containsKey('locationLat'), isFalse);
    expect(update.containsKey('locationLng'), isFalse);
  });

  testWidgets('long names leave the bookmark accessible on small screens', (
    tester,
  ) async {
    final item = ItemModel(
      id: 'test',
      name: 'A very long name for a missing leather travel bag',
      type: 'FOUND',
      status: 'OPEN',
      photoUrls: const [],
      createdAt: DateTime(2026),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(width: 280, child: HomeReportCard(report: item)),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final button = find.byType(BookmarkButton);
    expect(tester.getSize(button), const Size.square(48));
    expect(
      tester.getTopLeft(button).dy,
      greaterThan(tester.getBottomLeft(find.byType(HomeStatusBadge)).dy),
    );
    expect(
      tester
          .getRect(find.byType(HomeReportCard))
          .contains(tester.getCenter(button)),
      isTrue,
    );
  });

  testWidgets('switching report type removes the hidden input', (tester) async {
    tester.view.physicalSize = const Size(320, 680);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: ItemReportPage()));
    await tester.pumpAndSettle();
    expect(find.textContaining('Reward'), findsOneWidget);
    expect(find.textContaining('Storage location'), findsNothing);
    expect(
      tester.getCenter(find.byIcon(Icons.check_rounded)).dx,
      lessThan(160),
    );
    await tester.tap(find.text('I found an item'));
    await tester.pumpAndSettle();
    expect(
      tester.getCenter(find.byIcon(Icons.check_rounded)).dx,
      greaterThan(160),
    );
    expect(find.textContaining('Storage location'), findsOneWidget);
    expect(find.textContaining('Reward'), findsNothing);
    await tester.tap(find.text('I lost an item'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Storage location'), findsNothing);
    expect(find.textContaining('Reward'), findsOneWidget);
  });

  testWidgets(
    'photo suggestions keep manual values and select a known category',
    (tester) async {
      await tester.pumpWidget(const MaterialApp(home: ItemReportPage()));
      await tester.pumpAndSettle();
      final controller = Get.find<ItemReportController>();
      controller.nameController.text = 'My wallet';
      controller.selectedImages.add(
        XFile.fromData(
          Uint8List.fromList([255, 216, 255, 217]),
          name: 'wallet.jpg',
        ),
      );
      await tester.runAsync(() => controller.assist(photo: true));
      controller.selectedImages.clear();
      await tester.pumpAndSettle();
      expect(controller.nameController.text, 'My wallet');
      expect(controller.colorController.text, 'Black');
      expect(controller.selectedCategoryId.value, 'wallets');
      expect(requests.last.path, '/api/ai/suggestions/items');
    },
  );

  testWidgets('possible matches opens the found report', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: MatchesScreen()));
    await tester.pumpAndSettle();
    expect(requests.single.path, '/api/item-matches');
    await tester.tap(find.text('Blue school bag'));
    await tester.pumpAndSettle();
    expect(requests.last.path, '/api/items/bag');
    expect(find.text('Found near the library'), findsOneWidget);
  });

  testWidgets('filter button toggles the full-width category grid inline', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: SearchTab())),
    );
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);
    final toggle = find.byTooltip('Category filters');
    expect(find.text('BROWSE CATEGORIES'), findsNothing);
    expect(find.byType(GridView), findsNothing);
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);
    expect(find.text('BROWSE CATEGORIES'), findsOneWidget);
    final tiles = find.descendant(
      of: find.byType(GridView),
      matching: find.byType(InkWell),
    );
    expect(tester.getTopLeft(tiles.first).dx, 20);
    expect(tester.getTopRight(tiles.last).dx, 370);
    await tester.tap(find.text('Keys'));
    await tester.pumpAndSettle();
    expect(find.byType(GridView), findsOneWidget);
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(find.text('BROWSE CATEGORIES'), findsNothing);
    expect(find.byType(GridView), findsNothing);
    await tester.enterText(find.byType(TextField), 'black');
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
    expect(requests.last.data['categoryId'], 'keys');
  });

  Future<ItemPhoto?> pickPhoto() async => ItemPhoto(
    'test.png',
    base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=',
    ),
    DioMediaType('image', 'png'),
  );

  testWidgets(
    'photo search keeps all ranked candidates and restores text filters',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: SearchTab(pickPhoto: pickPhoto)),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lost'));
      await tester.tap(find.byTooltip('Search by photo'));
      await tester.pumpAndSettle();
      expect(requests.last.path, '/api/items/search/photo');
      final form = requests.last.data as FormData;
      expect(form.files.single.key, 'file');
      expect(form.files.single.value.contentType.toString(), 'image/png');
      expect(find.text('Item 0.42'), findsOneWidget);
      expect(find.text('PHOTO RESULTS (3)'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Item 0.94')).dy,
        lessThan(tester.getTopLeft(find.text('Item 0.74')).dy),
      );
      expect(
        tester.getTopLeft(find.text('Item 0.74')).dy,
        lessThan(tester.getTopLeft(find.text('Item 0.42')).dy),
      );
      expect(requests.where((r) => r.path.endsWith('/photo')), hasLength(1));
      await tester.enterText(find.byType(TextField), 'wallet');
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();
      expect(requests.last.path, '/api/items/search/hybrid');
      expect(requests.last.data['type'], 'LOST');
      expect(find.text('Photo search'), findsNothing);
    },
  );

  testWidgets(
    'one photo result keeps unscored category suggestions separate and deduplicated',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: SearchTab(pickPhoto: pickPhoto)),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Category filters'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Keys'));
      await tester.tap(find.byTooltip('Category filters'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Search by photo'));
      await tester.pumpAndSettle();
      expect(find.text('PHOTO RESULTS (1)'), findsOneWidget);
      expect(find.text('Item 0.42'), findsOneWidget);
      expect(find.text('Nike Backpack'), findsOneWidget);
      expect(find.text('OTHER FOUND ITEMS IN THIS CATEGORY'), findsOneWidget);
      expect(requests.last.queryParameters['type'], 'FOUND');
      expect(requests.last.queryParameters['status'], 'OPEN');
      expect(requests.last.queryParameters['categoryId'], 'keys');
      await tester.tap(find.byTooltip('Clear category'));
      await tester.pumpAndSettle();
      expect(find.text('PHOTO RESULTS (3)'), findsOneWidget);
      expect(find.text('Nike Backpack'), findsNothing);
      await tester.tap(find.byTooltip('Remove search photo'));
      await tester.pumpAndSettle();
      expect(find.text('Photo search'), findsNothing);
      expect(find.text('Item 0.94'), findsNothing);
    },
  );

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
      expect(find.text('Black wallet'), findsOneWidget);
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
    await tester.pumpWidget(const MaterialApp(home: ItemReportPage()));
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
