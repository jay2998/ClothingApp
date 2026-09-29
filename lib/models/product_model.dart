import '../core/constants/app_assets.dart';

class ProductModel {
  final dynamic id;
  final String title;
  final String slug;
  final String? description;
  final double price;
  final double? originalPrice;
  final String? image;
  final List<String> images;
  final int stockQuantity;
  final String? categoryName;
  final String? department; // 'Men', 'Women', 'Kids', 'Unisex'
  final double rating;
  final int reviewCount;
  final String? material;
  final String? care;
  final String? fit;
  final List<String> sizes;
  final List<String> colors;
  final String? tag; // 'Sale', 'New', 'Best Seller'
  final bool isFeatured;
  final bool isNewArrival;
  final bool isBestSeller;

  ProductModel({
    required this.id,
    required this.title,
    required this.slug,
    this.description,
    required this.price,
    this.originalPrice,
    this.image,
    this.images = const [],
    this.stockQuantity = 15,
    this.categoryName,
    this.department,
    this.rating = 5.0,
    this.reviewCount = 0,
    this.material,
    this.care,
    this.fit,
    this.sizes = const ['S', 'M', 'L', 'XL'],
    this.colors = const ['Black', 'Navy', 'Grey'],
    this.tag,
    this.isFeatured = false,
    this.isNewArrival = false,
    this.isBestSeller = false,
  });

  bool get isSoldOut => stockQuantity <= 0;

  bool get hasDiscount => originalPrice != null && originalPrice! > price;

  int get discountPercentage {
    if (!hasDiscount || originalPrice == 0 || originalPrice == null) return 0;
    return (((originalPrice! - price) / originalPrice!) * 100).round();
  }

  String get mainImage {
    if (image != null && image!.isNotEmpty) {
      if (image!.startsWith('http') || image!.startsWith('assets/')) return image!;
      if (image!.startsWith('/')) return 'https://api.clothing.waseeladiabesity.com$image';
      return 'https://api.clothing.waseeladiabesity.com/$image';
    }
    if (images.isNotEmpty) {
      final first = images.first;
      if (first.startsWith('http') || first.startsWith('assets/')) return first;
      if (first.startsWith('/')) return 'https://api.clothing.waseeladiabesity.com$first';
      return 'https://api.clothing.waseeladiabesity.com/$first';
    }
    return AppAssets.fallbackProductImage;
  }

  List<String> get allImages {
    final list = <String>[];
    if (image != null && image!.isNotEmpty) list.add(mainImage);
    for (final img in images) {
      final resolved = (img.startsWith('http') || img.startsWith('assets/'))
          ? img
          : (img.startsWith('/')
              ? 'https://api.clothing.waseeladiabesity.com$img'
              : 'https://api.clothing.waseeladiabesity.com/$img');
      if (!list.contains(resolved)) {
        list.add(resolved);
      }
    }
    if (list.isEmpty) list.add(AppAssets.fallbackProductImage);
    return list;
  }

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    List<String> parsedImages = [];
    if (json['images'] != null) {
      if (json['images'] is List) {
        parsedImages = (json['images'] as List).map((e) => e.toString().trim()).where((s) => s.isNotEmpty).toList();
      } else if (json['images'] is String && (json['images'] as String).trim().isNotEmpty) {
        parsedImages = (json['images'] as String).split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
      }
    }

    List<String> parsedSizes = ['S', 'M', 'L', 'XL'];
    if (json['sizes'] is List) {
      parsedSizes = (json['sizes'] as List).map((e) => e.toString().trim()).where((s) => s.isNotEmpty).toList();
    } else if (json['sizes'] is String && (json['sizes'] as String).trim().isNotEmpty) {
      parsedSizes = (json['sizes'] as String).split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
    }

    List<String> parsedColors = ['Black', 'Navy', 'Grey'];
    if (json['colors'] is List) {
      parsedColors = (json['colors'] as List).map((e) => e.toString().trim()).where((s) => s.isNotEmpty).toList();
    } else if (json['colors'] is String && (json['colors'] as String).trim().isNotEmpty) {
      parsedColors = (json['colors'] as String).split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
    }

    final double priceVal = double.tryParse(json['price']?.toString() ?? '0') ?? 0.0;
    final double? origVal = json['original_price'] != null
        ? double.tryParse(json['original_price'].toString())
        : (json['compare_at_price'] != null || json['compareAtPrice'] != null
            ? double.tryParse((json['compare_at_price'] ?? json['compareAtPrice']).toString())
            : null);

    return ProductModel(
      id: json['id'] ?? json['_id'],
      title: json['name'] ?? json['title'] ?? '',
      slug: json['slug'] ?? (json['id']?.toString() ?? ''),
      description: json['description'],
      price: priceVal,
      originalPrice: origVal,
      image: json['image_url'] ?? json['image'] ?? json['thumbnail'] ?? json['primary_image'] ?? json['img1'],
      images: parsedImages,
      stockQuantity: int.tryParse(json['stock_quantity']?.toString() ?? '15') ?? 15,
      categoryName: json['category_name'] ?? json['category'],
      department: json['department'],
      rating: double.tryParse(json['avg_rating']?.toString() ?? json['rating']?.toString() ?? '5.0') ?? 5.0,
      reviewCount: int.tryParse(json['review_count']?.toString() ?? json['total_reviews']?.toString() ?? '0') ?? 0,
      material: json['material'],
      care: json['care'],
      fit: json['fit'],
      sizes: parsedSizes.isNotEmpty ? parsedSizes : ['S', 'M', 'L', 'XL'],
      colors: parsedColors.isNotEmpty ? parsedColors : ['Black', 'Navy', 'Grey'],
      tag: json['tag'] ?? json['badge'],
      isFeatured: json['is_featured'] == true || json['is_featured'] == 1,
      isNewArrival: json['is_new_arrival'] == true || json['is_new'] == true || json['tag'] == 'New',
      isBestSeller: json['is_best_seller'] == true || json['is_best_seller'] == 1,
    );
  }
}
