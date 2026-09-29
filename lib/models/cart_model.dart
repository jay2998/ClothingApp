import '../core/constants/app_assets.dart';

class CartItemModel {
  final dynamic id;
  final dynamic productId;
  final String title;
  final String? slug;
  final double price;
  final String? image;
  int quantity;
  final int maxStock;
  final String? selectedSize;
  final String? selectedColor;
  final String? category;

  CartItemModel({
    required this.id,
    required this.productId,
    required this.title,
    this.slug,
    required this.price,
    this.image,
    required this.quantity,
    this.maxStock = 10,
    this.selectedSize,
    this.selectedColor,
    this.category,
  });

  String get resolvedImage {
    if (image != null && image!.isNotEmpty) {
      if (image!.startsWith('http') || image!.startsWith('assets/')) return image!;
      if (image!.startsWith('/')) return 'https://api.clothing.waseeladiabesity.com$image';
      return 'https://api.clothing.waseeladiabesity.com/$image';
    }
    return AppAssets.fallbackProductImage;
  }

  double get itemTotal => price * quantity;

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    return CartItemModel(
      id: json['id'] ?? json['cart_item_id'] ?? json['product_id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
      productId: json['product_id'] ?? json['productId'] ?? json['id'],
      title: json['title'] ?? json['name'] ?? '',
      slug: json['slug'],
      price: double.tryParse(json['price']?.toString() ?? '0') ?? 0.0,
      image: json['image_url'] ?? json['image'] ?? json['primary_image'] ?? json['thumbnail'] ?? json['img1'],
      quantity: int.tryParse(json['quantity']?.toString() ?? '1') ?? 1,
      maxStock: int.tryParse(json['stock_quantity']?.toString() ?? '15') ?? 15,
      selectedSize: json['selected_size'] ?? json['size'] ?? 'M',
      selectedColor: json['selected_color'] ?? json['color'],
      category: json['category'] ?? json['category_name'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'product_id': productId,
      'title': title,
      'slug': slug,
      'price': price,
      'image': image,
      'quantity': quantity,
      'stock_quantity': maxStock,
      'selected_size': selectedSize,
      'selected_color': selectedColor,
      'category': category,
    };
  }
}

class CartModel {
  final List<CartItemModel> items;

  CartModel({required this.items});

  double get subtotal => items.fold(0.0, (sum, item) => sum + item.itemTotal);

  int get totalQuantity => items.fold(0, (sum, item) => sum + item.quantity);

  factory CartModel.fromJson(dynamic json) {
    List<CartItemModel> itemsList = [];
    if (json is List) {
      itemsList = json.map((e) => CartItemModel.fromJson(e as Map<String, dynamic>)).toList();
    } else if (json is Map<String, dynamic>) {
      final list = json['items'] ?? json['data'];
      if (list is List) {
        itemsList = list.map((e) => CartItemModel.fromJson(e as Map<String, dynamic>)).toList();
      }
    }
    return CartModel(items: itemsList);
  }
}
