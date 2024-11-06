import 'dart:typed_data';

import 'package:tsm/model/typeCategories.dart';

class Gift {
  final String reference;
  final String name;
  final String photo; // 确保 photo 是非空 String
  final double price;
  final String stockStatus;
  final int stockQuantity;
  final TypeCategories productType;
  Uint8List? photoData;

  Gift({
    required this.reference,
    required this.name,
    required this.photo, // 保持为非空 String
    required this.price,
    required this.stockStatus,
    required this.stockQuantity,
    required this.productType,
    this.photoData,
  });

  factory Gift.fromJson(Map<String, dynamic> json) {
    final giftData = json['gift'];
    return Gift(
      reference: giftData['reference'] as String,
      name: giftData['name'] as String,
      photo: giftData['photo'] as String? ?? "", // 提供默认值
      price: (giftData['price'] as num).toDouble(), // 确保 price 为 double
      stockStatus: giftData['stockStatus'] as String,
      stockQuantity: (giftData['stockQuantity'] as int?) ?? 0,
      productType: TypeCategories.fromJson(giftData['productType']),
    );
  }
}
