import 'package:zalabia_house/core/constants/api_constants.dart';
import 'package:zalabia_house/core/network/api_client.dart';

class CategoriesService {
  final ApiClient _apiClient;

  CategoriesService(this._apiClient);

  Future<List<dynamic>> getCategories() async {
    final response = await _apiClient.get(ApiConstants.categories);

    // التأكد أن استجابة الخادم عبارة عن قائمة
    if (response is! List) {
      throw const FormatException('Invalid categories response format');
    }

    return response;
  }
}
