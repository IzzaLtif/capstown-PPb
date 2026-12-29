enum ProductCategory {
  bijiKopi('Biji Kopi'),
  roasted('Roasted'),
  bubuk('Bubuk'),
  equipment('Equipment');

  const ProductCategory(this.label);
  final String label;

  static ProductCategory fromName(String raw) {
    return ProductCategory.values.firstWhere(
      (e) => e.name == raw,
      orElse: () => ProductCategory.bijiKopi,
    );
  }
}

class CoffeeProduct {
  const CoffeeProduct({
    required this.id,
    required this.name,
    required this.origin,
    required this.grade,
    required this.category,
    required this.pricePerKg,
    required this.stockKg,
    required this.description,
    required this.availableRoasts,
    required this.availablePackSizesKg,
    this.rating = 4.8,
    this.isFeatured = false,
  });

  final String id;
  final String name;
  final String origin;
  final String grade;
  final ProductCategory category;
  final int pricePerKg;
  final int stockKg;
  final String description;
  final List<String> availableRoasts;
  final List<int> availablePackSizesKg;
  final double rating;
  final bool isFeatured;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'origin': origin,
        'grade': grade,
        'category': category.name,
        'pricePerKg': pricePerKg,
        'stockKg': stockKg,
        'description': description,
        'availableRoasts': availableRoasts,
        'availablePackSizesKg': availablePackSizesKg,
        'rating': rating,
        'isFeatured': isFeatured,
      };

  factory CoffeeProduct.fromJson(Map<String, dynamic> json) {
    return CoffeeProduct(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      origin: json['origin'] as String? ?? '',
      grade: json['grade'] as String? ?? '',
      category: ProductCategory.fromName(json['category'] as String? ?? ''),
      pricePerKg: (json['pricePerKg'] as num?)?.toInt() ?? 0,
      stockKg: (json['stockKg'] as num?)?.toInt() ?? 0,
      description: json['description'] as String? ?? '',
      availableRoasts: (json['availableRoasts'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      availablePackSizesKg:
          (json['availablePackSizesKg'] as List<dynamic>? ?? [1])
              .map((e) => (e as num).toInt())
              .toList(),
      rating: (json['rating'] as num?)?.toDouble() ?? 4.8,
      isFeatured: json['isFeatured'] as bool? ?? false,
    );
  }
}
