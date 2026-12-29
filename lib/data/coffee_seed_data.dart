import '../models/product.dart';

class CoffeeSeedData {
  static const List<CoffeeProduct> fallbackProducts = [
    CoffeeProduct(
      id: 'arabika-gayo',
      name: 'Arabika Gayo',
      origin: 'Gayo, Aceh, Indonesia',
      grade: 'Grade 1',
      category: ProductCategory.bijiKopi,
      pricePerKg: 135000,
      stockKg: 250,
      description:
          'Biji kopi Arabika dataran tinggi Gayo dengan karakter clean, aroma rempah lembut, dan body seimbang. Cocok untuk espresso blend maupun filter kedai kopi.',
      availableRoasts: ['Green Bean', 'Light', 'Medium', 'Dark'],
      availablePackSizesKg: [1, 5, 10, 25],
      rating: 4.8,
      isFeatured: true,
    ),
    CoffeeProduct(
      id: 'robusta-lampung',
      name: 'Robusta Lampung',
      origin: 'Lampung Barat, Indonesia',
      grade: 'Grade 1',
      category: ProductCategory.bijiKopi,
      pricePerKg: 98000,
      stockKg: 400,
      description:
          'Robusta pilihan dengan crema tebal, cita rasa cokelat hitam, dan kadar kafein kuat. Ideal untuk menu kopi susu kekinian.',
      availableRoasts: ['Green Bean', 'Medium', 'Dark'],
      availablePackSizesKg: [1, 5, 10, 25],
      rating: 4.7,
      isFeatured: true,
    ),
    CoffeeProduct(
      id: 'arabika-kintamani',
      name: 'Arabika Kintamani',
      origin: 'Kintamani, Bali, Indonesia',
      grade: 'Specialty',
      category: ProductCategory.roasted,
      pricePerKg: 128000,
      stockKg: 180,
      description:
          'Kopi sangrai asal Kintamani dengan sentuhan citrus segar dan manis karamel. Disangrai harian dalam batch kecil untuk menjaga kesegaran.',
      availableRoasts: ['Light', 'Medium', 'Dark'],
      availablePackSizesKg: [1, 5, 10],
      rating: 4.9,
      isFeatured: true,
    ),
    CoffeeProduct(
      id: 'house-blend-bubuk',
      name: 'Kopi Bubuk House Blend',
      origin: 'Blend Aceh & Jawa',
      grade: 'Commercial',
      category: ProductCategory.bubuk,
      pricePerKg: 85000,
      stockKg: 300,
      description:
          'Racikan kopi bubuk siap seduh untuk kebutuhan kafe, hotel, dan katering dengan konsistensi rasa stabil.',
      availableRoasts: ['Medium', 'Dark'],
      availablePackSizesKg: [1, 5, 10, 25],
      rating: 4.6,
      isFeatured: false,
    ),
  ];
}
