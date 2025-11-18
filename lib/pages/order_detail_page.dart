import 'package:flutter/material.dart';
import 'package:sabores_do_campo/models/order_models.dart';

class OrderDetailPage extends StatelessWidget {
  final OrderModel order;

  const OrderDetailPage({super.key, required this.order});

  String _formatDateTime(DateTime dt) {
    return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year} às ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    final String orderId = order.id
        .substring(order.id.length - 6)
        .toUpperCase();

    return Scaffold(
      appBar: AppBar(
        title: Text('Detalhes do Pedido #$orderId'),
        backgroundColor: colorScheme.surface,
      ),
      backgroundColor: colorScheme.surface,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStatusSection(context, orderId),
            const SizedBox(height: 24),
            Text('Itens do Pedido', style: textTheme.titleLarge),
            const SizedBox(height: 12),
            _buildItemsList(context),
            const SizedBox(height: 24),

            Text('Endereço de Entrega', style: textTheme.titleLarge),
            const SizedBox(height: 12),
            _buildAddressCard(context),
            const SizedBox(height: 24),

            Text('Pagamento', style: textTheme.titleLarge),
            const SizedBox(height: 12),
            _buildPaymentCard(context),
            const SizedBox(height: 24),

            Text('Resumo do Pedido', style: textTheme.titleLarge),
            const SizedBox(height: 12),
            _buildTotalSection(context),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusSection(BuildContext context, String orderId) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Status: ',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              Text(
                order.status,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Pedido #$orderId',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 4),
          Text(
            'Realizado em: ${_formatDateTime(order.createdAt)}',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }

  Widget _buildItemsList(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: order.items.length,
        itemBuilder: (context, index) {
          final item = order.items[index];
          final String productName = item['productName'] ?? 'Produto';
          final int quantity = item['quantity'] ?? 0;
          final double selectedWeight = (item['selectedWeight'] ?? 0.0)
              .toDouble();
          final String selectedUnit = item['selectedUnit'] ?? 'un';
          final double totalPrice = (item['totalPrice'] ?? 0.0).toDouble();

          String displayQuantity;
          if (selectedWeight > 0) {
            displayQuantity =
                '${selectedWeight.toStringAsFixed(0)}$selectedUnit';
          } else {
            displayQuantity = '${quantity}x';
          }

          return ListTile(
            title: Text(productName),
            leading: Text(
              displayQuantity,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            trailing: Text(
              'R\$ ${totalPrice.toStringAsFixed(2)}',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          );
        },
        separatorBuilder: (context, index) =>
            const Divider(height: 1, indent: 16, endIndent: 16),
      ),
    );
  }

  Widget _buildAddressCard(BuildContext context) {
    final addressMap = order.deliveryAddress;
    final String street = addressMap['street'] ?? '';
    final String number = addressMap['number'] ?? '';
    final String neighborhood = addressMap['neighborhood'] ?? '';
    final String city = addressMap['city'] ?? '';

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade300, width: 1.0),
      ),
      child: ListTile(
        leading: Icon(
          Icons.location_on_outlined,
          color: Theme.of(context).colorScheme.primary,
        ),
        title: Text('$street, $number'),
        subtitle: Text('$neighborhood, $city'),
        isThreeLine: false,
      ),
    );
  }

  Widget _buildPaymentCard(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade300, width: 1.0),
      ),
      child: ListTile(
        leading: Icon(
          order.paymentMethod == 'Dinheiro'
              ? Icons.money_outlined
              : Icons.credit_card_outlined,
          color: Theme.of(context).colorScheme.primary,
        ),
        title: Text(order.paymentMethod),
      ),
    );
  }

  Widget _buildTotalSection(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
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
                'R\$ ${order.subtotal.toStringAsFixed(2)}',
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
                'R\$ ${order.deliveryFee.toStringAsFixed(2)}',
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
                'R\$ ${order.total.toStringAsFixed(2)}',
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
