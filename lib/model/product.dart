import 'dart:typed_data';

import 'package:tsm/model/typeCategories.dart';

class Product {
  final String reference;
  final String name;
  final String photo; // 确保 photo 是非空 String
  final double price;
  final String stockStatus;
  final int stockQuantity;
  final TypeCategories productType;
  final int made;
  Uint8List? photoData;

  Product({
    required this.reference,
    required this.name,
    required this.photo, // 保持为非空 String
    required this.price,
    required this.stockStatus,
    required this.stockQuantity,
    required this.productType,
    required this.made,
    this.photoData,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      reference: json['reference'] as String,
      name: json['name'] as String,
      photo: json['photo'] as String? ?? "", // 提供默认值
      price: (json['price'] as num).toDouble(), // 确保 price 为 double
      stockStatus: json['stockStatus'] as String,
      stockQuantity: (json['stockQuantity'] as int?) ?? 0,
      made: (json['made'] as int?) ?? 0,
      productType: TypeCategories.fromJson(json['productType']),
    );
  }
}
