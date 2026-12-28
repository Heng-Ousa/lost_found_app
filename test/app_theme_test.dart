import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l_f_app/core/constants/storage_keys.dart';
import 'package:l_f_app/core/storage/local_storage_service.dart';
import 'package:l_f_app/core/theme/theme_controller.dart';
import 'package:mocktail/mocktail.dart';

class _Storage extends Mock implements LocalStorageService {}

void main() {
  test('restores a saved theme and persists a new selection', () async {
    final storage = _Storage();
    when(() => storage.read<String>(StorageKeys.themeMode)).thenReturn('dark');
    when(
      () => storage.write(StorageKeys.themeMode, 'light'),
    ).thenAnswer((_) async {});
    final controller = ThemeController(storage)..onInit();
    expect(controller.themeMode.value, ThemeMode.dark);
    await controller.setThemeMode(ThemeMode.light);
    expect(controller.themeMode.value, ThemeMode.light);
    verify(() => storage.write(StorageKeys.themeMode, 'light')).called(1);
  });
}
