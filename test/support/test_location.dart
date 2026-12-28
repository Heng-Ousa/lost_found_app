import 'package:get/get.dart';
import 'package:l_f_app/core/storage/local_storage_service.dart';
import 'package:l_f_app/features/location/controllers/location_controller.dart';
import 'package:l_f_app/features/location/models/location_result.dart';
import 'package:l_f_app/features/location/services/location_service.dart';
import 'package:mocktail/mocktail.dart';

class _Storage extends Mock implements LocalStorageService {}

class _LocationService extends LocationService {
  @override
  Future<AreaResult> getArea({
    bool requestPermission = false,
    String? localeIdentifier,
  }) async => const AreaResult(LocationStatus.denied);
}

void registerTestLocation() {
  Get.put(LocationController(_LocationService(), _Storage()), permanent: true);
}
