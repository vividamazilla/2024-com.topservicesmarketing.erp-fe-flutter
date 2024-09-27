class Product {
  final String reference;
  final String name;
  final String photo;
  final double price;
  final String stockStatus;

  Product({
    required this.reference,
    required this.name,
    required this.photo,
    required this.price,
    required this.stockStatus,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      reference: json['reference'] as String,
      name: json['name'] as String,
      photo: json['photo'] as String,
      price: json['price'] as double,
      stockStatus: json['stockStatus'] as String,
    );
  }
}
