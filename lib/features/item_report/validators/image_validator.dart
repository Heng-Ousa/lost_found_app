import 'package:image_picker/image_picker.dart';

class ImageValidator {
  ImageValidator._();

  static const int maxFileSize = 5 * 1024 * 1024;

  static const Set<String> allowedExtensions = {
    'jpg',
    'jpeg',
    'png',
    'webp',
  };

  static Future<String?> validate(XFile image) async {
    final size = await image.length();

    if (size == 0) {
      return 'Image cannot be empty';
    }

    if (size > maxFileSize) {
      return 'Image must not exceed 5 MiB';
    }

    final extension = image.name.split('.').last.toLowerCase();

    if (!allowedExtensions.contains(extension)) {
      return 'Only JPEG, PNG and WebP images are supported';
    }

    return null;
  }
}