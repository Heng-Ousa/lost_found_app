import 'package:get/get.dart';
import 'package:l_f_app/features/help_feedback/controllers/help_feedback_controller.dart';
import 'package:l_f_app/features/help_feedback/repositories/feedback_repository.dart';
import 'package:l_f_app/features/help_feedback/services/feedback_service.dart';

class HelpFeedbackBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<FeedbackService>(() => FeedbackService(Get.find()));
    Get.lazyPut<FeedbackRepository>(() => FeedbackRepository(Get.find()));
    Get.lazyPut<HelpFeedbackController>(
      () => HelpFeedbackController(Get.find()),
    );
  }
}
