import 'package:tsm/model/product.dart';

class Cart {
  final List<Product> _items = [];

  void add(Product product) {
    _items.add(product);
  }

  List<Product> get items => _items;

  double get totalPrice {
    return _items.fold(0, (sum, item) => sum + item.price);
  }

  int get itemCount => _items.length;
}
