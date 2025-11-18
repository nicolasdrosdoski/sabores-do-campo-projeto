import 'package:flutter/material.dart';
import 'package:sabores_do_campo/pages/cart_page.dart';
import 'package:sabores_do_campo/pages/home_page.dart';
import 'package:sabores_do_campo/pages/orders_page.dart';
import 'package:sabores_do_campo/pages/products_list_page.dart';
import 'package:sabores_do_campo/pages/profile_page.dart';
import 'package:sabores_do_campo/widgets/bottom_bar.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _selectedIndex = 0;

  final GlobalKey<OrdersPageState> _ordersPageKey =
      GlobalKey<OrdersPageState>();

  late final List<Widget> _widgetOptions;

  @override
  void initState() {
    super.initState();

    _widgetOptions = <Widget>[
      const HomePage(),
      const ProductsListPage(),
      const CartPage(),
      OrdersPage(key: _ordersPageKey),
      const ProfilePage(),
    ];
  }

  void _onItemTapped(int index) {
    if (index == 3) {
      _ordersPageKey.currentState?.refreshOrders();
    }

    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: _widgetOptions),
      bottomNavigationBar: MyBottomBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
      ),
    );
  }
}
