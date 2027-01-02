import 'package:zalabia_house/core/constants/api_constants.dart';
import 'product_variant_model.dart';

class ProductModel {
  final int id;
  final int categoryId;
  final String name;
  final String? description;
  final String? image;
  final bool isActive;
  final List<ProductVariantModel> variants;

  const ProductModel({
    required this.id,
    required this.categoryId,
    required this.name,
    this.description,
    this.image,
    required this.isActive,
    required this.variants,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    final variantsJson = json['variants'];

    if (variantsJson != null && variantsJson is! List) {
      throw const FormatException('Invalid product variants format');
    }

    return ProductModel(
      id: json['id'] as int,
      categoryId: json['category_id'] as int,
      name: json['name'] as String,
      description: json['description'] as String?,
      image: json['image'] as String?,
      isActive: json['is_active'] as bool? ?? false,
      variants: (variantsJson as List? ?? [])
          .map(
            (variant) => ProductVariantModel.fromJson(
              Map<String, dynamic>.from(variant as Map),
            ),
          )
          .toList(),
    );
  }

  String? get imageUrl {
    if (image == null || image!.isEmpty) {
      return null;
    }

    if (image!.startsWith('http://') || image!.startsWith('https://')) {
      return image;
    }

    return '${ApiConstants.storageUrl}/$image';
  }

  List<ProductVariantModel> get activeVariants {
    return variants.where((variant) => variant.isActive).toList();
  }
}
