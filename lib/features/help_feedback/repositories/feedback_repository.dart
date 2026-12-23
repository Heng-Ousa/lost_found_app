import 'package:image_picker/image_picker.dart';
import 'package:l_f_app/features/help_feedback/services/feedback_service.dart';

class FeedbackRepository {
  final FeedbackService _service;

  FeedbackRepository(this._service);

  Future<void> sendFeedback(String message, {XFile? image}) async {
    await _service.sendFeedback(message.trim(), image: image);
  }
}
