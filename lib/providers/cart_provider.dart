import 'package:flutter/material.dart';
import 'package:sabores_do_campo/models/cart_item_model.dart';
import 'package:sabores_do_campo/models/product_model.dart';

class CartProvider with ChangeNotifier {
  final Map<String, CartItemModel> _items = {};

  Map<String, CartItemModel> get items {
    return {..._items};
  }

  List<CartItemModel> get itemsList {
    return _items.values.toList();
  }

  int get itemCount {
    return _items.length;
  }

  double get subtotal {
    double total = 0.0;
    _items.forEach((key, cartItem) {
      total += cartItem.totalPrice;
    });
    return total;
  }

  void addItem(
    ProductModel product, {
    int? quantity,
    double? weight,
    String? unit,
  }) {
    final key = product.uid;

    if (_items.containsKey(key)) {
      bool isWeightBased =
          product.unitOfSale.toLowerCase() == 'kg' ||
          product.unitOfSale.toLowerCase() == 'g';

      if (isWeightBased) {
        _items.update(
          key,
          (existingItem) => CartItemModel(
            id: existingItem.id,
            product: product,
            selectedWeight: weight ?? existingItem.selectedWeight,
            selectedUnit: unit ?? existingItem.selectedUnit,
          ),
        );
      } else {
        _items.update(
          key,
          (existingItem) => CartItemModel(
            id: existingItem.id,
            product: product,
            quantity: quantity ?? 1,
          ),
        );
      }
    } else {
      _items.putIfAbsent(key, () {
        bool isWeightBased = product.isWeightBased;
        String defaultUnit;
        if (isWeightBased) {
          defaultUnit = (product.unitOfSale == 'kg' ? 'kg' : 'g');
        } else {
          defaultUnit = product.unitOfSale;
        }
        return CartItemModel(
          id: DateTime.now().toIso8601String(),
          product: product,
          quantity: quantity ?? 1,
          selectedWeight: weight ?? 0,
          selectedUnit: unit ?? defaultUnit,
        );
      });
    }
    notifyListeners();
  }

  void updateItem(CartItemModel item) {
    if (!_items.containsKey(item.product.uid)) return;
    _items[item.product.uid] = item;
    notifyListeners();
  }

  void removeItem(String productUid) {
    _items.remove(productUid);
    notifyListeners();
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }
}
