
class ProductVariantModel {
  final int id;
  final int productId;
  final String name;
  final double price;
  final bool isActive;

  const ProductVariantModel({
    required this.id,
    required this.productId,
    required this.name,
    required this.price,
    required this.isActive,
  });

  factory ProductVariantModel.fromJson(Map<String, dynamic> json) {
    final rawPrice = json['price'];
    final parsedPrice = rawPrice is num
        ? rawPrice.toDouble()
        : double.tryParse(rawPrice?.toString() ?? '');

    if (parsedPrice == null) {
      throw const FormatException(
        'Invalid product variant price',
      );
    }

    return ProductVariantModel(
      id: json['id'] as int,
      productId: json['product_id'] as int,
      name: json['name'] as String,
      price: parsedPrice,
      isActive: json['is_active'] as bool? ?? false,
    );
  }
}
