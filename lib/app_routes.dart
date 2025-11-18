import 'package:flutter/material.dart';
import 'package:sabores_do_campo/models/order_models.dart';
import 'package:sabores_do_campo/models/product_model.dart';
import 'package:sabores_do_campo/pages/add_address_page.dart';
import 'package:sabores_do_campo/pages/addresses_page.dart';
import 'package:sabores_do_campo/pages/cart_page.dart';
import 'package:sabores_do_campo/pages/checkout_page.dart';
import 'package:sabores_do_campo/pages/main_page.dart';
import 'package:sabores_do_campo/pages/order_detail_page.dart';
import 'package:sabores_do_campo/pages/orders_page.dart';
import 'package:sabores_do_campo/pages/product_detail_page.dart';
import 'package:sabores_do_campo/pages/products_list_page.dart';
import 'package:sabores_do_campo/pages/profile_edit_page.dart';
import 'package:sabores_do_campo/services/verificador_auth.dart';

class AppRoutes {
  static const String login = '/';
  static const String home = '/home';
  static const String productDetail = '/productDetail';
  static const String productsListPage = '/productsListPage';
  static const String cartPage = '/cartPage';
  static const String checkout = '/checkout';
  static const String addresses = '/addresses';
  static const String addAddress = '/addAddress';
  static const String orders = '/orders';
  static const String orderDetail = '/orderDetail';
  static const String profileEditPage = '/profileEditPage';

  static Route<dynamic> generateRoutes(RouteSettings settings) {
    switch (settings.name) {
      case login:
        return MaterialPageRoute(builder: (_) => const VerificadorAuth());
      case home:
        return MaterialPageRoute(builder: (_) => const MainPage());
      case productDetail:
        final product = settings.arguments as ProductModel;
        return MaterialPageRoute(
          builder: (_) => ProductDetailPage(product: product),
        );
      case productsListPage:
        return MaterialPageRoute(builder: (_) => const ProductsListPage());
      case cartPage:
        return MaterialPageRoute(builder: (_) => const CartPage());
      case checkout:
        return MaterialPageRoute(builder: (_) => const CheckoutPage());
      case addresses:
        return MaterialPageRoute(builder: (_) => const AddressesPage());
      case addAddress:
        return MaterialPageRoute(builder: (_) => const AddAddressPage());
      case orders:
        return MaterialPageRoute(builder: (_) => const OrdersPage());
      case orderDetail:
        final order = settings.arguments as OrderModel;
        return MaterialPageRoute(builder: (_) => OrderDetailPage(order: order));
      case profileEditPage:
        return MaterialPageRoute(builder: (_) => const ProfileEditPage());
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text('Página não encontrada: ${settings.name}'),
            ),
          ),
        );
    }
  }
}
