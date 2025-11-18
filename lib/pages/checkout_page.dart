import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sabores_do_campo/app_routes.dart';
import 'package:sabores_do_campo/models/address_model.dart';
import 'package:sabores_do_campo/models/cart_item_model.dart';
import 'package:sabores_do_campo/models/order_models.dart';
import 'package:sabores_do_campo/providers/cart_provider.dart';
import 'package:sabores_do_campo/services/firestore_services.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final FirestoreServices _firestoreServices = FirestoreServices();
  late Future<List<AddressModel>> _addressesFuture;
  AddressModel? _selectedAddress;
  String _selectedPaymentMethod = 'Dinheiro';
  bool _isLoading = false;

  final List<String> _paymentMethods = ['Dinheiro', 'Cartão na Entrega'];

  final User? _currentUser = FirebaseAuth.instance.currentUser;

  @override
  void initState() {
    super.initState();
    _loadAddresses();
  }

  void _loadAddresses() {
    setState(() {
      _addressesFuture = _firestoreServices.getUserAddresses();
    });
  }

  void _navigateToAddAddress() {
    Navigator.pushNamed(
      context,
      AppRoutes.addAddress,
    ).then((_) => _loadAddresses());
  }

  Map<String, dynamic> _cartItemToMap(CartItemModel item) {
    return {
      'productId': item.product.uid,
      'productName': item.product.productName,
      'quantity': item.quantity,
      'selectedWeight': item.selectedWeight,
      'selectedUnit': item.selectedUnit,
      'totalPrice': item.totalPrice,
    };
  }

  Future<void> _onConfirmOrder(CartProvider cart) async {
    if (_selectedAddress == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor, selecione um endereço.')),
      );
      return;
    }

    if (_currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erro: Usuário não autenticado.')),
      );
      return;
    }

    if (_isLoading) return;

    setState(() {
      _isLoading = true;
    });

    const double deliveryFee = 5.00;
    final double total = cart.subtotal + deliveryFee;

    final order = OrderModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: _currentUser.uid,
      items: cart.itemsList.map((item) => _cartItemToMap(item)).toList(),
      deliveryAddress: _selectedAddress!.toMap(),
      subtotal: cart.subtotal,
      deliveryFee: deliveryFee,
      total: total,
      paymentMethod: _selectedPaymentMethod,
      status: 'Pendente',
      createdAt: DateTime.now(),
    );

    try {
      await _firestoreServices.createOrder(order);

      cart.clearCart();

      if (!mounted) return;

      Navigator.of(context).popUntil((route) => route.isFirst);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pedido realizado com sucesso!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Erro ao criar pedido: $e')));
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Finalizar Pedido'),
        backgroundColor: Theme.of(context).colorScheme.surface,
      ),
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Endereço de Entrega',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            _buildAddressSection(),

            const SizedBox(height: 24),

            Text(
              'Forma de Pagamento',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _selectedPaymentMethod,
              items: _paymentMethods.map((method) {
                return DropdownMenuItem(value: method, child: Text(method));
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _selectedPaymentMethod = value;
                  });
                }
              },
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.white,
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.0),
                  borderSide: BorderSide(
                    color: Colors.grey.shade300,
                    width: 1.0,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.0),
                  borderSide: BorderSide(
                    color: Theme.of(context).colorScheme.primary,
                    width: 1.5,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),

            Text(
              'Resumo do Pedido',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            _buildTotalSection(cart),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.primary,
            foregroundColor: Theme.of(context).colorScheme.onPrimary,
            padding: const EdgeInsets.symmetric(vertical: 16),
            textStyle: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.0),
            ),
          ),
          onPressed: (cart.itemCount == 0 || _isLoading)
              ? null
              : () => _onConfirmOrder(cart),
          child: _isLoading
              ? const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 3,
                  ),
                )
              : const Text('Confirmar Pedido'),
        ),
      ),
    );
  }

  Widget _buildAddressSection() {
    return FutureBuilder<List<AddressModel>>(
      future: _addressesFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Text('Erro ao carregar endereços: ${snapshot.error}'),
          );
        }

        final addresses = snapshot.data ?? [];

        if (addresses.isEmpty) {
          return Center(
            child: Column(
              children: [
                const Text('Nenhum endereço cadastrado.'),
                TextButton(
                  onPressed: _navigateToAddAddress,
                  child: const Text('Adicionar Novo Endereço'),
                ),
              ],
            ),
          );
        }

        if (_selectedAddress == null && addresses.isNotEmpty) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            setState(() {
              _selectedAddress = addresses.first;
            });
          });
        }

        return Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: Colors.grey.shade300, width: 1.0),
          ),
          child: Column(
            children: [
              ...addresses.map((address) {
                return RadioListTile<AddressModel>(
                  title: Text('${address.street}, ${address.number}'),
                  subtitle: Text('${address.neighborhood}, ${address.city}'),
                  value: address,
                  groupValue: _selectedAddress,
                  onChanged: (value) {
                    setState(() {
                      _selectedAddress = value;
                    });
                  },
                );
              }),
              const Divider(height: 1),
              TextButton(
                onPressed: _navigateToAddAddress,
                child: const Text('Adicionar Outro Endereço'),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTotalSection(CartProvider cart) {
    final textTheme = Theme.of(context).textTheme;
    final double subtotal = cart.subtotal;
    const double taxaEntrega = 5.00;
    final double total = subtotal + taxaEntrega;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Subtotal', style: textTheme.bodyLarge),
              Text(
                'R\$ ${subtotal.toStringAsFixed(2)}',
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
                'R\$ ${taxaEntrega.toStringAsFixed(2)}',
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
                'R\$ ${total.toStringAsFixed(2)}',
                style: textTheme.titleLarge!.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
