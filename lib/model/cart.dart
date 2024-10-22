import 'package:tsm/model/product.dart';

import '../tools.dart';

class Cart with ChangeNotifier {
  Map<String, int> _itemQuantities = {};
  Map<String, Product> products = {};

  void add(Product product) {
    final reference = product.reference;
    if (_itemQuantities.containsKey(reference)) {
      _itemQuantities[reference] = _itemQuantities[reference]! + 1;
    } else {
      products[reference] = product;
      _itemQuantities[reference] = 1;
    }
    notifyListeners();
  }

  void remove(Product product) {
    final reference = product.reference;
    if (_itemQuantities.containsKey(reference) &&
        _itemQuantities[reference]! > 0) {
      _itemQuantities[reference] = _itemQuantities[reference]! - 1;
      if (_itemQuantities[reference]! <= 0) {
        _itemQuantities.remove(reference);
      }
      notifyListeners();
    }
  }

  int getQuantity(Product product) {
    return _itemQuantities[product.reference] ?? 0;
  }

  double get totalPrice {
    return _itemQuantities.entries.fold(0.0, (sum, entry) {
      final product = products[entry.key];
      return sum + (entry.value * product!.price);
    });
  }

  int get itemCount {
    return _itemQuantities.values.fold(0, (sum, count) => sum + count);
  }

  List<Product> get items {
    return _itemQuantities.entries
        .expand(
            (entry) => List.generate(entry.value, (_) => products[entry.key]!))
        .toList();
  }
}
