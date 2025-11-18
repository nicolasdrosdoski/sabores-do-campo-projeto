import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sabores_do_campo/models/lists_others.dart';
import 'package:sabores_do_campo/models/product_model.dart';
import 'package:sabores_do_campo/providers/cart_provider.dart';

class ProductDetailPage extends StatefulWidget {
  final ProductModel product;
  const ProductDetailPage({super.key, required this.product});

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  late double _selectedWeight;
  late String _selectedUnit;

  late int _quantity;

  bool get _isWeightBased =>
      widget.product.unitOfSale.toLowerCase() == 'kg' ||
      widget.product.unitOfSale.toLowerCase() == 'g';

  @override
  void initState() {
    super.initState();
    _selectedUnit = weightBasedList.first;
    _selectedWeight = gramWeightList.first;

    final cart = Provider.of<CartProvider>(context, listen: false);
    final cartItem = cart.items[widget.product.uid];
    _quantity = cartItem?.quantity ?? 1;

    if (_isWeightBased && cartItem != null) {
      _selectedWeight = cartItem.selectedWeight;
      _selectedUnit = cartItem.selectedUnit;
    } else {
      _selectedWeight = gramWeightList.first;
      _selectedUnit = weightBasedList.first;
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<double> currentWeightList = _selectedUnit == 'g'
        ? gramWeightList
        : kiloWeightList;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Container(
            decoration: BoxDecoration(
              color: Colors.amber,
              image: DecorationImage(
                image: CachedNetworkImageProvider(widget.product.imageUrl),
                fit: BoxFit.cover,
              ),
            ),
          ),

          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(50),
                  topRight: Radius.circular(50),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 30,
                  horizontal: 30,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.product.productName,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 12),

                    Text(
                      widget.product.description,
                      style: TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 8),

                    Text(
                      'Quanidade: ${widget.product.quantity.toStringAsFixed(0)} ${widget.product.unitOfSale}',
                      style: TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 12),
                    if (widget.product.onSale)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            'R\$${widget.product.priceOffer!.toStringAsFixed(2)}',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'R\$${widget.product.price.toStringAsFixed(2)}',
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.grey.shade600,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                        ],
                      )
                    else
                      Text(
                        'R\$${widget.product.price.toStringAsFixed(2)}',
                        style: TextStyle(fontSize: 20),
                      ),

                    const SizedBox(height: 30),

                    if (!_isWeightBased)
                      Row(
                        children: [
                          IconButton(
                            onPressed: () {
                              if (_quantity > 1) {
                                setState(() {
                                  _quantity--;
                                });
                              }
                            },
                            icon: Icon(
                              Icons.remove,
                              color: Theme.of(context).colorScheme.secondary,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text('$_quantity', style: TextStyle(fontSize: 20)),
                          const SizedBox(width: 8),
                          IconButton(
                            onPressed: () {
                              setState(() {
                                _quantity++;
                              });
                            },
                            icon: Icon(
                              Icons.add,
                              color: Theme.of(context).colorScheme.secondary,
                            ),
                          ),
                          const SizedBox(width: 15),

                          Expanded(
                            child: SizedBox(
                              height: 50,
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Theme.of(
                                    context,
                                  ).colorScheme.primary,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadiusGeometry.circular(
                                      10,
                                    ),
                                  ),
                                ),
                                onPressed: () {
                                  final cart = Provider.of<CartProvider>(
                                    context,
                                    listen: false,
                                  );

                                  cart.addItem(
                                    widget.product,
                                    quantity: _quantity,
                                  );

                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        '${widget.product.productName} (x$_quantity) adicionado.',
                                      ),
                                    ),
                                  );

                                  Navigator.pop(context);
                                },
                                label: Text(
                                  'Adicionar',
                                  style: TextStyle(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onPrimary,
                                    fontSize: 18,
                                  ),
                                ),
                                icon: Icon(Icons.shopping_cart, size: 25),
                                iconAlignment: IconAlignment.end,
                              ),
                            ),
                          ),
                        ],
                      )
                    else
                      Row(
                        children: [
                          Expanded(
                            flex: 1,
                            child: DropdownButtonFormField<double>(
                              dropdownColor: Theme.of(
                                context,
                              ).colorScheme.secondary,
                              icon: Icon(
                                Icons.expand_more,
                                color: Colors.black,
                              ),
                              value: _selectedWeight,

                              selectedItemBuilder: (BuildContext context) {
                                return currentWeightList.map<Widget>((valor) {
                                  return Text(
                                    formatWeight(valor),
                                    style: TextStyle(
                                      color: Colors.black,
                                      fontSize: 18,
                                    ),
                                  );
                                }).toList();
                              },

                              items: currentWeightList.map((valor) {
                                return DropdownMenuItem(
                                  value: valor,
                                  child: Text(
                                    formatWeight(valor),
                                    style: TextStyle(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onSecondary,
                                      fontSize: 18,
                                    ),
                                  ),
                                );
                              }).toList(),

                              onChanged: (double? newValue) {
                                if (newValue != null) {
                                  setState(() {
                                    _selectedWeight = newValue;
                                  });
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
                              dropdownColor: Theme.of(
                                context,
                              ).colorScheme.secondary,
                              icon: Icon(
                                Icons.expand_more,
                                color: Colors.black,
                              ),
                              value: _selectedUnit,

                              selectedItemBuilder: (BuildContext context) {
                                return weightBasedList.map<Widget>((valor) {
                                  return Text(
                                    valor,
                                    style: TextStyle(
                                      color: Colors.black,
                                      fontSize: 18,
                                    ),
                                  );
                                }).toList();
                              },

                              items: weightBasedList.map((valor) {
                                return DropdownMenuItem(
                                  value: valor,
                                  child: Text(
                                    valor,
                                    style: TextStyle(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onSecondary,
                                      fontSize: 18,
                                    ),
                                  ),
                                );
                              }).toList(),

                              onChanged: (String? newValue) {
                                if (newValue != null) {
                                  setState(() {
                                    _selectedUnit = newValue;

                                    if (newValue == 'g') {
                                      _selectedWeight = gramWeightList.first;
                                    } else {
                                      _selectedWeight = kiloWeightList.first;
                                    }
                                  });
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
                          const SizedBox(width: 15),

                          SizedBox(
                            height: 50,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Theme.of(
                                  context,
                                ).colorScheme.primary,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadiusGeometry.circular(
                                    10,
                                  ),
                                ),
                              ),
                              onPressed: () {
                                final cart = Provider.of<CartProvider>(
                                  context,
                                  listen: false,
                                );

                                cart.addItem(
                                  widget.product,
                                  weight: _selectedWeight,
                                  unit: _selectedUnit,
                                );

                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Adicionado: $_selectedWeight $_selectedUnit',
                                    ),
                                  ),
                                );
                                Navigator.pop(context);
                              },
                              label: Text(
                                'Adicionar',
                                style: TextStyle(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onPrimary,
                                  fontSize: 18,
                                ),
                              ),
                              icon: Icon(Icons.shopping_cart, size: 25),
                              iconAlignment: IconAlignment.end,
                            ),
                          ),
                        ],
                      ),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: 60,
            left: 20,
            child: IconButton(
              onPressed: () {
                Navigator.pop(context);
              },
              icon: Icon(
                Icons.arrow_back,
                color: Theme.of(context).colorScheme.secondary,
                size: 30,
              ),
              style: IconButton.styleFrom(backgroundColor: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
