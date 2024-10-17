class Product {
  final String reference;
  final String name;
  final String photo;
  final double price;
  final String stockStatus;
  final int stockQuantity;
  //final String id; // 添加 id 属性

  Product({
    required this.reference,
    required this.name,
    required this.photo,
    required this.price,
    required this.stockStatus,
    required this.stockQuantity,
    //required this.id, // 在构造函数中添加 id
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      reference: json['reference'] as String,
      name: json['name'] as String,
      photo: json['photo'] as String,
      price: json['price'] as double,
      stockStatus: json['stockStatus'] as String,
      stockQuantity: (json['stockQuantity'] as int?) ?? 0,
      //id: json['id'].toString(), // 从 JSON 中解析 id
    );
  }
}
