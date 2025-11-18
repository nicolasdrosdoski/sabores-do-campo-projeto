import 'package:sabores_do_campo/models/product_model.dart';

class CartItemModel {
  final String id;
  final ProductModel product;

  int quantity;

  double selectedWeight;
  String selectedUnit;

  CartItemModel({
    required this.id,
    required this.product,
    this.quantity = 1,
    this.selectedWeight = 0,
    this.selectedUnit = 'g',
  });

  bool get isWeightBased =>
      product.unitOfSale.toLowerCase() == 'kg' ||
      product.unitOfSale.toLowerCase() == 'g';

  double get basePrice {
    return product.onSale ? product.priceOffer! : product.price;
  }

  double get totalPrice {
    if (isWeightBased) {
      if (selectedUnit == 'g') {
        return basePrice * (selectedWeight / 1000);
      }
      return basePrice * selectedWeight;
    } else {
      return basePrice * quantity;
    }
  }
}
