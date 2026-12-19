import 'package:l_f_app/features/item_report/models/category_model.dart';
import 'package:l_f_app/features/item_report/services/category_service.dart';

class CategoryRepository {
  final CategoryService _service;

  CategoryRepository(this._service);

  Future<List<CategoryModel>> getCategories() async {
    final response = await _service.getCategories();

    final data = response['data'] as List;

    return data
        .map((item) => CategoryModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
