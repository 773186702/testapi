class CategoryModel {
  final int? id;
  final String name;
  final String? description;
  final double price;
  final bool isAvailable;

  CategoryModel({
    this.id,
    required this.name,
    this.description,
    this.price = 0,
    this.isAvailable = true,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    final rawPrice = json['price'];
    final parsedPrice = rawPrice is num
        ? rawPrice.toDouble()
        : double.tryParse(rawPrice?.toString() ?? '') ?? 0.0;

    return CategoryModel(
      id: json['id'] is int ? json['id'] as int : int.tryParse('${json['id']}'),
      name: (json['title'] ?? json['name'] ?? '').toString(),
      description: json['description']?.toString(),
      price: parsedPrice,
      isAvailable: json['is_available'] is bool ? json['is_available'] as bool : true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': name,
      'description': description,
      'price': price,
      'is_available': isAvailable,
    };
  }
}
