import 'product_model.dart';

class CategoryModel {
  final int id;
  final String name;
  final List<ProductModel> products;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.products,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    final productsJson = json['products'];

    if (productsJson != null && productsJson is! List) {
      throw const FormatException('Invalid category products format');
    }

    return CategoryModel(
      id: json['id'] as int,
      name: json['name'] as String,
      products: (productsJson as List? ?? [])
          .map(
            (product) => ProductModel.fromJson(
              Map<String, dynamic>.from(product as Map),
            ),
          )
          .toList(),
    );
  }
}
