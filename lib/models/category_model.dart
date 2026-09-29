class CategoryModel {
  final dynamic id;
  final String name;
  final String? slug;
  final String? description;
  final String? icon;

  CategoryModel({
    required this.id,
    required this.name,
    this.slug,
    this.description,
    this.icon,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'],
      name: json['name'] ?? '',
      slug: json['slug'],
      description: json['description'],
      icon: json['icon'],
    );
  }
}
