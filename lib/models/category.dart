class DishCategory { // Đổi tên class để tránh conflict
  final int id;
  final String name;

  DishCategory({
    required this.id,
    required this.name,
  });

  factory DishCategory.fromJson(Map<String, dynamic> json) {
    // Debug print để kiểm tra structure của JSON
    print('Category JSON: $json');
    
    return DishCategory(
      id: json['id'] ?? 0,
      name: json['attributes']?['name'] ?? json['name'] ?? '', // Handle both cases
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
    };
  }
}