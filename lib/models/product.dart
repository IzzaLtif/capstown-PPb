enum ProductCategory {
  bijiKopi('Biji Kopi'),
  roasted('Roasted'),
  bubuk('Bubuk'),
  equipment('Equipment');

  const ProductCategory(this.label);
  final String label;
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

  CoffeeProduct copyWith({int? stockKg}) {
    return CoffeeProduct(
      id: id,
      name: name,
      origin: origin,
      grade: grade,
      category: category,
      pricePerKg: pricePerKg,
      stockKg: stockKg ?? this.stockKg,
      description: description,
      availableRoasts: availableRoasts,
      availablePackSizesKg: availablePackSizesKg,
      rating: rating,
      isFeatured: isFeatured,
    );
  }
}
