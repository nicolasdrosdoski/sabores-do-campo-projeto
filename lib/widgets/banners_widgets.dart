import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sabores_do_campo/models/cart_item_model.dart';
import 'package:sabores_do_campo/models/lists_others.dart';
import 'package:sabores_do_campo/models/product_model.dart';
import 'package:sabores_do_campo/providers/cart_provider.dart';

class PromotionBanner extends StatelessWidget {
  final VoidCallback onTap;
  final String productUid;
  final String imgUrl;
  const PromotionBanner({
    super.key,
    required this.productUid,
    required this.imgUrl,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Container(
          width: 700,
          height: 300,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: Colors.black,
            image: DecorationImage(
              fit: BoxFit.cover,
              image: CachedNetworkImageProvider(imgUrl),
            ),
          ),
        ),
      ),
    );
  }
}

class ProductBannerWidget extends StatelessWidget {
  final VoidCallback onTap;
  final ProductModel product;
  const ProductBannerWidget({
    super.key,
    required this.onTap,
    required this.product,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.only(right: 15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: Theme.of(context).colorScheme.primary,
                image: DecorationImage(
                  fit: BoxFit.cover,
                  image: CachedNetworkImageProvider(product.imageUrl),
                ),
              ),
            ),
            const SizedBox(height: 8),
            if (product.onSale)
              Row(
                spacing: 8,
                children: [
                  Text(
                    'R\$${product.priceOffer!.toStringAsFixed(2)}',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),

                  Text(
                    'R\$${product.price.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.normal,
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
                ],
              )
            else
              Text(
                'R\$${product.price.toStringAsFixed(2)}',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),

            Text(
              product.productName,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.normal),
            ),
          ],
        ),
      ),
    );
  }
}

class CatalogProductItem extends StatefulWidget {
  final VoidCallback onProductTap;
  final ProductModel product;
  final Function(ProductModel product, int quantity)? onQuantityChanged;
  const CatalogProductItem({
    super.key,
    required this.onProductTap,
    required this.product,
    this.onQuantityChanged,
  });

  @override
  State<CatalogProductItem> createState() => _CatalogProductItemState();
}

class _CatalogProductItemState extends State<CatalogProductItem> {
  bool get _isWeightBased =>
      widget.product.unitOfSale.toLowerCase() == 'kg' ||
      widget.product.unitOfSale.toLowerCase() == 'g';

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);

    final cartItem = cart.items[widget.product.uid];
    final quantityInCart = cartItem?.quantity ?? 0;

    return GestureDetector(
      onTap: widget.onProductTap,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 130,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: Theme.of(context).colorScheme.primary,
                image: DecorationImage(
                  fit: BoxFit.cover,
                  image: CachedNetworkImageProvider(widget.product.imageUrl),
                ),
              ),
            ),
            const SizedBox(height: 8),
            if (widget.product.onSale)
              Row(
                spacing: 8,
                children: [
                  Text(
                    'R\$${widget.product.priceOffer!.toStringAsFixed(2)}',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),

                  Text(
                    'R\$${widget.product.price.toStringAsFixed(2)}',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.normal,
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
                ],
              )
            else
              Text(
                'R\$${widget.product.price.toStringAsFixed(2)}',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),

            Text(
              widget.product.productName,
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.normal),
            ),

            Text(
              widget.product.isWeightBased ? 'kg' : widget.product.unitOfSale,
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),

            const SizedBox(height: 15),

            if (_isWeightBased)
              Center(
                child: ElevatedButton.icon(
                  onPressed: widget.onProductTap,
                  icon: Icon(
                    Icons.shopping_cart,
                    color: Theme.of(context).colorScheme.onPrimary,
                  ),
                  label: Text(
                    'Ver Detalhes',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onPrimary,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 5),
                    textStyle: TextStyle(fontSize: 14),
                    backgroundColor: Theme.of(context).colorScheme.primary,
                  ),
                ),
              )
            else if (quantityInCart == 0)
              Center(
                child: ElevatedButton.icon(
                  icon: Icon(
                    Icons.add_shopping_cart,
                    color: Theme.of(context).colorScheme.onPrimary,
                  ),
                  label: Text(
                    'Adicionar',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onPrimary,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(horizontal: 30, vertical: 5),
                    textStyle: TextStyle(fontSize: 14),
                    backgroundColor: Theme.of(context).colorScheme.secondary,
                  ),
                  onPressed: () {
                    cart.addItem(widget.product, quantity: 1);
                  },
                ),
              )
            else
              Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: Icon(Icons.remove_circle_outline),
                      onPressed: () {
                        if (quantityInCart > 1) {
                          cart.addItem(
                            widget.product,
                            quantity: quantityInCart - 1,
                          );
                        } else {
                          cart.removeItem(widget.product.uid);
                        }
                      },
                    ),
                    Text(
                      '$quantityInCart',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.add_circle_outline),
                      onPressed: () {
                        cart.addItem(
                          widget.product,
                          quantity: quantityInCart + 1,
                        );
                      },
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class CartItemWidget extends StatefulWidget {
  final CartItemModel item;

  const CartItemWidget({
    super.key,
    required this.item,
    // required this.onRemove,
  });

  @override
  State<CartItemWidget> createState() => _CartItemWidgetState();
}

class _CartItemWidgetState extends State<CartItemWidget> {
  bool get _isWeightBased => widget.item.isWeightBased;

  double get _basePrice => widget.item.basePrice;

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context, listen: false);

    final totalItemPrice = widget.item.totalPrice;
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 6),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: CachedNetworkImage(
                    imageUrl: widget.item.product.imageUrl,
                    width: 80,
                    height: 80,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.item.product.productName,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'R\$${_basePrice.toStringAsFixed(2)} / ${widget.item.product.isWeightBased ? 'kg' : widget.item.product.unitOfSale}',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Total: R\$${totalItemPrice.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),

                IconButton(
                  onPressed: () {
                    cart.removeItem(widget.item.product.uid);

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          '${widget.item.product.productName} removido.',
                        ),
                      ),
                    );
                  },
                  icon: Icon(Icons.delete_outline, color: colorScheme.error),
                ),
              ],
            ),

            const SizedBox(height: 15),

            _buildQuantityControls(),
          ],
        ),
      ),
    );
  }

  Widget _buildQuantityControls() {
    final cart = Provider.of<CartProvider>(context, listen: false);

    if (_isWeightBased) {
      final currentWeightList = widget.item.selectedUnit == 'g'
          ? gramWeightList
          : kiloWeightList;

      return Row(
        children: [
          Expanded(
            flex: 2,
            child: DropdownButtonFormField<double>(
              value: widget.item.selectedWeight,
              dropdownColor: Theme.of(context).colorScheme.secondary,
              icon: const Icon(Icons.expand_more, color: Colors.black),
              selectedItemBuilder: (context) {
                return currentWeightList.map<Widget>((valor) {
                  return Text(
                    formatWeight(valor), //
                    style: const TextStyle(color: Colors.black, fontSize: 18),
                  );
                }).toList();
              },
              items: currentWeightList.map((valor) {
                return DropdownMenuItem(
                  value: valor,
                  child: Text(
                    formatWeight(valor), //
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSecondary,
                      fontSize: 18,
                    ),
                  ),
                );
              }).toList(),
              onChanged: (double? newValue) {
                if (newValue != null) {
                  final updatedItem = widget.item..selectedWeight = newValue;
                  cart.updateItem(updatedItem);
                }
              },

              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.grey[100],

                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.0),
                  borderSide: BorderSide(
                    color: Colors.grey.shade300,
                    width: 1.5,
                  ),
                ),

                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.0),
                  borderSide: BorderSide(
                    color: Colors.grey.shade300,
                    width: 1.5,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 1,
            child: DropdownButtonFormField<String>(
              value: widget.item.selectedUnit,
              dropdownColor: Theme.of(context).colorScheme.secondary,
              icon: const Icon(Icons.expand_more, color: Colors.black),
              selectedItemBuilder: (context) {
                return weightBasedList.map<Widget>((valor) {
                  return Text(
                    valor,
                    style: const TextStyle(color: Colors.black, fontSize: 18),
                  );
                }).toList();
              },
              items: weightBasedList.map((valor) {
                return DropdownMenuItem(
                  value: valor,
                  child: Text(
                    valor,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSecondary,
                      fontSize: 18,
                    ),
                  ),
                );
              }).toList(),
              onChanged: (String? newValue) {
                if (newValue != null) {
                  final updatedItem = widget.item..selectedUnit = newValue;

                  if (newValue == 'g') {
                    updatedItem.selectedWeight = gramWeightList.first;
                  } else {
                    updatedItem.selectedWeight = kiloWeightList.first;
                  }
                  cart.updateItem(updatedItem);
                }
              },
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.grey[100],

                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.0),
                  borderSide: BorderSide(
                    color: Colors.grey.shade300,
                    width: 1.5,
                  ),
                ),

                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.0),
                  borderSide: BorderSide(
                    color: Colors.grey.shade300,
                    width: 1.5,
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    } else {
      return Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          IconButton(
            icon: const Icon(Icons.remove_circle_outline),
            iconSize: 26,
            onPressed: () {
              if (widget.item.quantity > 1) {
                final updatedItem = widget.item
                  ..quantity = widget.item.quantity - 1;
                cart.updateItem(updatedItem);
              } else {
                cart.removeItem(widget.item.product.uid);

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      '${widget.item.product.productName} removido.',
                    ),
                  ),
                );
              }
            },
          ),
          Text(
            '${widget.item.quantity}',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            iconSize: 26,
            onPressed: () {
              final updatedItem = widget.item
                ..quantity = widget.item.quantity + 1;
              cart.updateItem(updatedItem);
            },
          ),
        ],
      );
    }
  }
}
