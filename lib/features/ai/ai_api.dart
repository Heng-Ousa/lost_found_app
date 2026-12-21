import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:get/get.dart' show Get, Inst;
import 'package:image_picker/image_picker.dart';

import '../../core/errors/api_exception.dart';
import '../../core/network/dio_client.dart';

typedef Json = Map<String, dynamic>;

class ItemPhoto {
  final String name;
  final Uint8List bytes;
  final DioMediaType type;
  ItemPhoto(this.name, this.bytes, this.type);

  static Future<ItemPhoto?> pick() async {
    final image = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 2200,
      maxHeight: 2200,
      imageQuality: 88,
    );
    if (image == null) return null;
    return fromFile(image);
  }

  static Future<ItemPhoto> fromFile(XFile image) async {
    if (await image.length() > 5 * 1024 * 1024) {
      throw const ApiException('Choose a photo smaller than 5 MiB.');
    }
    final bytes = await image.readAsBytes();
    final format = bytes.length >= 3 && bytes[0] == 255 && bytes[1] == 216
        ? 'jpeg'
        : bytes.length >= 8 && bytes[0] == 137 && bytes[1] == 80
        ? 'png'
        : bytes.length >= 12 &&
              ascii.decode(bytes.sublist(8, 12), allowInvalid: true) == 'WEBP'
        ? 'webp'
        : null;
    if (format == null) {
      throw const ApiException('Choose a JPEG, PNG, or WebP photo.');
    }
    return ItemPhoto('item.$format', bytes, DioMediaType('image', format));
  }

  MultipartFile part() =>
      MultipartFile.fromBytes(bytes, filename: name, contentType: type);
}

class Listing {
  final Json raw;
  final String id, name, type, description, category;
  final List<String> photos;
  final double? photoScore;
  Listing.fromJson(Json json, {this.photoScore})
    : raw = json,
      id = json['id'] as String,
      name = json['name'] as String,
      type = json['type'] as String,
      description = json['description'] as String? ?? '',
      category = json['category']?['name'] as String? ?? '',
      photos = List<String>.from(json['photoUrls'] ?? []);
}

class ItemMatch {
  final String lostName, foundName, foundId;
  final DateTime? foundAt;

  ItemMatch.fromJson(Json json)
    : lostName = json['lostName'] as String,
      foundName = json['foundName'] as String,
      foundId = json['foundId'] as String,
      foundAt = DateTime.tryParse(json['foundAt'] as String? ?? '')?.toLocal();
}

class AiApi {
  Dio get _dio => Get.find<DioClient>().dio;

  Future<dynamic> _request(
    String path, {
    Object? body,
    CancelToken? cancel,
  }) async {
    final response = await _dio.request<Json>(
      path,
      data: body,
      cancelToken: cancel,
      options: Options(
        method: body == null ? 'GET' : 'POST',
        contentType: body is FormData
            ? Headers.multipartFormDataContentType
            : Headers.jsonContentType,
        receiveTimeout: const Duration(minutes: 3),
      ),
    );
    return response.data?['data'];
  }

  Future<List<Json>> categories() async =>
      List<Json>.from(await _request('/api/categories'));

  Future<List<ItemMatch>> matches() async {
    final data = await _request('/api/item-matches') as List;
    return data.map((row) => ItemMatch.fromJson(row as Json)).toList();
  }

  Future<List<Listing>> search({
    required String query,
    ItemPhoto? photo,
    String? categoryId,
    String? type,
    required CancelToken cancel,
  }) async {
    final args = <String, dynamic>{'limit': 20, 'categoryId': ?categoryId};
    final data = photo == null
        ? await _request(
            '/api/items/search/hybrid',
            body: {...args, 'query': query, 'type': type},
            cancel: cancel,
          )
        : await _request(
            '/api/items/search/photo',
            body: FormData.fromMap({...args, 'file': photo.part()}),
            cancel: cancel,
          );
    final results = (data['matches'] as List).map((row) {
      final score = photo == null ? null : (row['score'] as num?)?.toDouble();
      return Listing.fromJson(row['item'] as Json, photoScore: score);
    }).toList();
    if (photo != null) {
      results.sort(
        (a, b) => (b.photoScore ?? -2).compareTo(a.photoScore ?? -2),
      );
    }
    return results;
  }

  // These are ordinary listings, never scored photo matches.
  Future<List<Listing>> otherFoundItems(
    String categoryId,
    List<Listing> ranked,
    CancelToken cancel,
  ) async {
    final response = await _dio.get<Json>(
      '/api/items/cursor',
      queryParameters: {
        'type': 'FOUND',
        'status': 'OPEN',
        'categoryId': categoryId,
        'size': 20,
      },
      cancelToken: cancel,
    );
    final seen = ranked.map((item) => item.id).toSet();
    final rows = response.data?['data']?['content'] as List;
    return rows
        .cast<Json>()
        .where(
          (row) =>
              row['type'] == 'FOUND' &&
              row['status'] == 'OPEN' &&
              row['category']?['id'] == categoryId,
        )
        .map(Listing.fromJson)
        .where((item) => seen.add(item.id))
        .take(6)
        .toList();
  }

  Future<Listing> listing(String id) async =>
      Listing.fromJson(await _request('/api/items/$id') as Json);

  Future<Json> chat(
    String message,
    List<Json> history,
    CancelToken cancel,
  ) async =>
      await _request(
            '/api/ai/chatbot',
            body: {'message': message, 'history': history},
            cancel: cancel,
          )
          as Json;

  Future<Json> suggest(ItemPhoto photo, List<Json> categories) async {
    final options = categories
        .map((c) => {'id': c['id'], 'name': c['name']})
        .toList();
    final data = await _request(
      '/api/ai/suggestions/items',
      body: FormData.fromMap({
        'file': photo.part(),
        'categories': jsonEncode(options),
      }),
    );
    return data['suggestion'] as Json;
  }

  Future<Json> moderate(String title, String description) async =>
      await _request(
            '/api/ai/moderation/items',
            body: {'title': title, 'description': description},
          )
          as Json;
}

String aiError(Object error) {
  if (error is DioException && error.error is ApiException) {
    return (error.error as ApiException).message;
  }
  if (error is ApiException) return error.message;
  return 'Could not complete the request. Please try again.';
}
