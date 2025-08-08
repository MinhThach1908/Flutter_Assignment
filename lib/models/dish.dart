import 'category.dart'; // Import với alias để tránh conflict

class Dish {
  final int? id;
  final String? documentId; // Thêm documentId cho Strapi v4/v5
  final String name;
  final String description;
  final double price;
  final String? imageUrl;
  final DishCategory? category; // Sử dụng DishCategory thay vì Category

  Dish({
    this.id,
    this.documentId,
    required this.name,
    required this.description,
    required this.price,
    this.imageUrl,
    this.category,
  });

  factory Dish.fromJson(Map<String, dynamic> json) {
    // Debug print để kiểm tra structure của JSON
    print('Dish JSON: $json');
    
    final attributes = json['attributes'];
    
    return Dish(
      id: json['id'] ?? 0,
      documentId: json['documentId'], // Lấy documentId từ response
      name: attributes?['name'] ?? json['name'] ?? '', // Handle both cases
      description: attributes?['description'] ?? json['description'] ?? '',
      price: ((attributes?['price'] ?? json['price']) ?? 0).toDouble(),
      imageUrl: attributes?['image']?['url'] ??
          json['image']?['url'],
      category: attributes?['category']?['data'] != null
          ? DishCategory.fromJson(attributes['category']['data'])
          : (json['category']?['data'] != null 
              ? DishCategory.fromJson(json['category']['data'])
              : null),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'price': price,
      'category': category?.id,
    };
  }
}