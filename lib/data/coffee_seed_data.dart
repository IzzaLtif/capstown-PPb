import '../models/order.dart';
import '../models/product.dart';

class CoffeeSeedData {
  static const List<CoffeeProduct> initialProducts = [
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
    CoffeeProduct(
      id: 'arabika-toraja',
      name: 'Arabika Toraja Sapan',
      origin: 'Tana Toraja, Sulawesi Selatan',
      grade: 'Specialty',
      category: ProductCategory.roasted,
      pricePerKg: 145000,
      stockKg: 120,
      description:
          'Profil rasa herbal manis, kakao, dan keasaman rendah. Sangat diminati untuk sajian manual brew V60 dan tubruk premium.',
      availableRoasts: ['Light', 'Medium'],
      availablePackSizesKg: [1, 5, 10],
      rating: 4.9,
      isFeatured: false,
    ),
    CoffeeProduct(
      id: 'paper-filter-v60',
      name: 'Filter Kertas V60 (Paket Grosir)',
      origin: 'Perlengkapan Seduh',
      grade: 'Size 02 · 1000 lbr',
      category: ProductCategory.equipment,
      pricePerKg: 110000,
      stockKg: 90,
      description:
          'Paket grosir kertas saring ukuran 02 untuk operasional kedai kopi harian.',
      availableRoasts: ['Standar'],
      availablePackSizesKg: [1, 5, 10],
      rating: 4.7,
      isFeatured: false,
    ),
  ];

  static const List<CoffeeOrder> initialOrders = [
    CoffeeOrder(
      id: 'ORD-240501-0001',
      createdDateLabel: '02 Mei 2025',
      recipientName: 'Kedai Kopi Senja',
      shippingAddress: 'Jl. Melati No. 12, Bandung, Jawa Barat',
      notes: 'Kirim sebelum jam 14.00 WIB',
      items: [
        OrderLineSummary(
          productName: 'Arabika Gayo',
          roast: 'Green Bean',
          totalKg: 5,
          subtotal: 675000,
        ),
        OrderLineSummary(
          productName: 'Robusta Lampung',
          roast: 'Green Bean',
          totalKg: 10,
          subtotal: 980000,
        ),
      ],
      totalKg: 15,
      totalPrice: 1655000,
      status: OrderStatus.diproses,
      currentStepIndex: 2,
    ),
    CoffeeOrder(
      id: 'ORD-240427-0003',
      createdDateLabel: '27 Apr 2025',
      recipientName: 'Kopi Ruang Temu',
      shippingAddress: 'Jl. Pandanaran No. 45, Semarang, Jawa Tengah',
      notes: '',
      items: [
        OrderLineSummary(
          productName: 'Arabika Kintamani',
          roast: 'Medium',
          totalKg: 5,
          subtotal: 640000,
        ),
      ],
      totalKg: 5,
      totalPrice: 640000,
      status: OrderStatus.selesai,
      currentStepIndex: 4,
    ),
  ];
}
