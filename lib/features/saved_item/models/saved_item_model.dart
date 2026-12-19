import 'package:l_f_app/features/item/models/item_model.dart';

class SavedItemModel {
  final String id;
  final ItemModel item;
  final DateTime savedAt;

  const SavedItemModel({
    required this.id,
    required this.item,
    required this.savedAt,
  });

  factory SavedItemModel.fromJson(Map<String, dynamic> json) {
    return SavedItemModel(
      id: json['id'] as String,
      item: ItemModel.fromJson(
        json['item'] as Map<String, dynamic>,
      ),
      savedAt: DateTime.parse(json['savedAt'] as String),
    );
  }
}