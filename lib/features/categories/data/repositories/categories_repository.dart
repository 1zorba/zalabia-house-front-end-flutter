import 'package:zalabia_house/core/errors/api_error_handler.dart';
import 'package:zalabia_house/features/categories/data/models/category_model.dart';
import 'package:zalabia_house/features/categories/data/services/categories_service.dart';

class CategoriesRepository {
  final CategoriesService _service;

  CategoriesRepository(this._service);

  Future<List<CategoryModel>> getCategories() async {
    try {
      final data = await _service.getCategories();

      return data.map((category) {
        if (category is! Map) {
          throw const FormatException('Invalid category data format');
        }

        return CategoryModel.fromJson(Map<String, dynamic>.from(category));
      }).toList();
    } catch (error) {
      throw ApiErrorHandler.handle(error);
    }
  }
}
