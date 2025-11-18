import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sabores_do_campo/app_routes.dart';
import 'package:sabores_do_campo/providers/cart_provider.dart';
import 'package:sabores_do_campo/widgets/banners_widgets.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);
    final cartItems = cart.itemsList;

    return Column(
      children: [
        const SizedBox(height: 46),

        const Center(
          child: Text(
            'Meu Carrinho',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
        ),

        const SizedBox(height: 15),

        Expanded(
          child: ListView.builder(
            padding: EdgeInsets.zero,
            itemCount: cartItems.length,
            itemBuilder: (context, index) {
              final item = cartItems[index];
              return CartItemWidget(item: item);
            },
          ),
        ),

        if (cartItems.isEmpty)
          Column(
            children: [
              Center(
                child: Text(
                  'Seu carrinho ainda está vazio 😪',
                  style: TextStyle(fontSize: 18),
                ),
              ),
              SizedBox(height: MediaQuery.of(context).size.height * 0.4),
            ],
          )
        else
          _buildTotalSection(cart),
      ],
    );
  }

  Widget _buildTotalSection(CartProvider cart) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    final double subtotal = cart.subtotal;
    const double taxaEntrega = 5.00;
    final double total = subtotal + taxaEntrega;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(30),
          topRight: Radius.circular(30),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(26),
            blurRadius: 10,
            spreadRadius: 5,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Subtotal', style: textTheme.bodyLarge),
              Text(
                'R\$${subtotal.toStringAsFixed(2)}',
                style: textTheme.bodyLarge,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Taxa de Entrega', style: textTheme.bodyLarge),
              Text(
                'R\$${taxaEntrega.toStringAsFixed(2)}',
                style: textTheme.bodyLarge,
              ),
            ],
          ),
          const Divider(height: 20, thickness: 1),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total',
                style: textTheme.titleLarge!.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'R\$${total.toStringAsFixed(2)}',
                style: textTheme.titleLarge!.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colorScheme.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: colorScheme.primary,
                foregroundColor: colorScheme.onPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () {
                Navigator.pushNamed(context, AppRoutes.checkout);
              },
              child: const Text(
                'Finalizar Pedido',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
