import 'package:flutter/material.dart';

class ProductModel {
  const ProductModel({
    required this.id,
    required this.name,
    required this.brand,
    required this.category,
    required this.price,
    required this.originalPrice,
    required this.rating,
    required this.reviewCount,
    required this.soldCount,
    required this.colors,
    required this.sizes,
    required this.description,
    required this.specs,
    required this.icon,
    required this.accentColor,
    required this.bgColor,
  });

  final String id;
  final String name;
  final String brand;
  final String category;
  final double price;
  final double originalPrice;
  final double rating;
  final int reviewCount;
  final int soldCount;
  final List<Color> colors;
  final List<String> sizes;
  final String description;
  final Map<String, String> specs;
  final IconData icon;
  final Color accentColor;
  final Color bgColor;

  int get discountPercent =>
      ((originalPrice - price) / originalPrice * 100).round();
}

final products = <ProductModel>[
  ProductModel(
    id: 'p1',
    name: 'Wireless ANC Headphones Pro',
    brand: 'SoundMax',
    category: 'Electronics',
    price: 299,
    originalPrice: 499,
    rating: 4.5,
    reviewCount: 1248,
    soldCount: 2841,
    colors: [
      const Color(0xFF1A1A2E),
      const Color(0xFFE0E0E0),
      const Color(0xFF2196F3),
    ],
    sizes: [],
    description:
        'Experience next-level audio with 40-hour battery life, adaptive '
        'noise cancellation, and premium 40mm drivers crafted for audiophiles '
        'who demand the best from every listening session.',
    specs: const {
      'Brand': 'SoundMax',
      'Connectivity': 'Bluetooth 5.2',
      'Battery': '40 hours',
      'Driver Size': '40mm',
      'Weight': '250g',
      'Warranty': '2 years',
    },
    icon: Icons.headphones,
    accentColor: Color(0xFF3F51B5),
    bgColor: Color(0xFFE8EAF6),
  ),
  ProductModel(
    id: 'p2',
    name: 'Ultra-Slim Running Sneakers',
    brand: 'SwiftStep',
    category: 'Sports',
    price: 129,
    originalPrice: 189,
    rating: 4.3,
    reviewCount: 832,
    soldCount: 5217,
    colors: [
      const Color(0xFFFF5722),
      const Color(0xFF212121),
      const Color(0xFF4CAF50),
    ],
    sizes: ['38', '39', '40', '41', '42', '43'],
    description:
        'Engineered for peak performance with a carbon-fiber midsole and '
        'breathable mesh upper. The zero-drop design promotes a natural gait '
        'for both road racing and long-distance training.',
    specs: const {
      'Brand': 'SwiftStep',
      'Material': 'Mesh + TPU',
      'Sole': 'Carbon fiber',
      'Drop': '0mm',
      'Weight': '190g (EU42)',
      'Certification': 'IAAF approved',
    },
    icon: Icons.directions_run,
    accentColor: Color(0xFFFF5722),
    bgColor: Color(0xFFFBE9E7),
  ),
  ProductModel(
    id: 'p3',
    name: 'Smart Watch Series X',
    brand: 'TechWear',
    category: 'Electronics',
    price: 359,
    originalPrice: 449,
    rating: 4.7,
    reviewCount: 3421,
    soldCount: 8934,
    colors: [
      const Color(0xFF9E9E9E),
      const Color(0xFF212121),
      const Color(0xFF795548),
    ],
    sizes: ['40mm', '44mm'],
    description:
        'Health-first smartwatch with ECG, blood glucose monitoring, '
        'advanced sleep tracking, and 7-day battery all packed into a '
        'lightweight aerospace-grade titanium case.',
    specs: const {
      'Brand': 'TechWear',
      'Display': '1.9" AMOLED',
      'Battery': '7 days',
      'Sensors': 'ECG, SpO2, Glucose',
      'Case': 'Titanium',
      'Water Rating': 'IP68',
    },
    icon: Icons.watch,
    accentColor: Color(0xFF607D8B),
    bgColor: Color(0xFFECEFF1),
  ),
  ProductModel(
    id: 'p4',
    name: 'Premium Leather Backpack',
    brand: 'UrbanCarry',
    category: 'Fashion',
    price: 189,
    originalPrice: 269,
    rating: 4.6,
    reviewCount: 567,
    soldCount: 1302,
    colors: [
      const Color(0xFF5D4037),
      const Color(0xFF212121),
      const Color(0xFF4A148C),
    ],
    sizes: ['One Size'],
    description:
        'Hand-stitched full-grain leather with a dedicated laptop compartment '
        'fitting up to 16", YKK zippers, and 30L capacity — perfect for '
        'the modern professional on the move.',
    specs: const {
      'Brand': 'UrbanCarry',
      'Material': 'Full-grain leather',
      'Capacity': '30L',
      'Laptop Fit': 'Up to 16"',
      'Zippers': 'YKK #10',
      'Origin': 'Made in Italy',
    },
    icon: Icons.backpack,
    accentColor: Color(0xFF5D4037),
    bgColor: Color(0xFFEFEBE9),
  ),
  ProductModel(
    id: 'p5',
    name: '4K Mirrorless Camera Z9',
    brand: 'OptiCraft',
    category: 'Electronics',
    price: 1899,
    originalPrice: 2299,
    rating: 4.8,
    reviewCount: 2108,
    soldCount: 3456,
    colors: [
      const Color(0xFF212121),
      const Color(0xFF455A64),
    ],
    sizes: [],
    description:
        '61MP full-frame BSI sensor with in-body 5-axis stabilisation, '
        '8K ProRes RAW video, real-time subject tracking, and dual '
        'CFexpress slots built for demanding professional creators.',
    specs: const {
      'Brand': 'OptiCraft',
      'Sensor': '61MP Full-frame BSI',
      'Video': '8K / 4K 120fps',
      'IBIS': '5-axis, 8 stops',
      'Buffer': 'CFexpress × 2',
      'Battery': '740 shots',
    },
    icon: Icons.camera_alt,
    accentColor: Color(0xFF37474F),
    bgColor: Color(0xFFECEFF1),
  ),
  ProductModel(
    id: 'p6',
    name: 'Ergonomic Mesh Office Chair',
    brand: 'ComfortPro',
    category: 'Home',
    price: 449,
    originalPrice: 599,
    rating: 4.4,
    reviewCount: 1893,
    soldCount: 4201,
    colors: [
      const Color(0xFF212121),
      const Color(0xFF546E7A),
      const Color(0xFF37474F),
    ],
    sizes: [],
    description:
        'Lumbar-support mesh chair with 4D armrests, a synchronised '
        'tilt mechanism, and NASA-tested comfort foam for extended '
        '8-hour sessions without fatigue.',
    specs: const {
      'Brand': 'ComfortPro',
      'Material': 'Mesh + Steel',
      'Max Load': '150 kg',
      'Seat Height': '42–52 cm adj.',
      'Armrests': '4D adjustable',
      'Warranty': '5 years',
    },
    icon: Icons.chair,
    accentColor: Color(0xFF546E7A),
    bgColor: Color(0xFFECEFF1),
  ),
  ProductModel(
    id: 'p7',
    name: 'Stainless Steel Cookware Set',
    brand: 'ChefMaster',
    category: 'Home',
    price: 239,
    originalPrice: 349,
    rating: 4.2,
    reviewCount: 445,
    soldCount: 2178,
    colors: [
      const Color(0xFFB0BEC5),
      const Color(0xFFFFD54F),
    ],
    sizes: ['5-piece', '8-piece', '12-piece'],
    description:
        '18/10 stainless steel tri-ply construction delivers even heat '
        'distribution across every cooking surface. Oven-safe to 260°C, '
        'dishwasher-safe, and fully induction-compatible.',
    specs: const {
      'Brand': 'ChefMaster',
      'Material': '18/10 SS tri-ply',
      'Pieces': '8 (customisable)',
      'Oven Safe': '260°C',
      'Induction': 'Compatible',
      'Dishwasher': 'Safe',
    },
    icon: Icons.soup_kitchen,
    accentColor: Color(0xFF78909C),
    bgColor: Color(0xFFECEFF1),
  ),
  ProductModel(
    id: 'p8',
    name: 'Limited-Edition Oversized Hoodie',
    brand: 'StreetCore',
    category: 'Fashion',
    price: 89,
    originalPrice: 129,
    rating: 4.1,
    reviewCount: 312,
    soldCount: 987,
    colors: [
      const Color(0xFF263238),
      const Color(0xFFB0BEC5),
      const Color(0xFFEF5350),
    ],
    sizes: ['XS', 'S', 'M', 'L', 'XL', 'XXL'],
    description:
        'Heavyweight 420 GSM French terry cotton with triple-stitched seams '
        'and a custom screen-printed graphic. Garment-washed for a '
        'perfectly broken-in, lived-in feel from day one.',
    specs: const {
      'Brand': 'StreetCore',
      'Material': '100% Organic Cotton',
      'Weight': '420 GSM',
      'Fit': 'Oversized',
      'Care': 'Machine wash cold',
      'Certification': 'Fair Trade',
    },
    icon: Icons.checkroom,
    accentColor: Color(0xFF263238),
    bgColor: Color(0xFFECEFF1),
  ),
];
