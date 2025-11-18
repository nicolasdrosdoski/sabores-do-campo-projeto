import 'package:flutter/material.dart';

class MyBottomBar extends StatelessWidget implements PreferredSizeWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const MyBottomBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Color color = Theme.of(context).colorScheme.primary;

    return Theme(
      data: Theme.of(context).copyWith(splashColor: color.withAlpha(30)),
      child: BottomNavigationBar(
        backgroundColor: Theme.of(context).colorScheme.surface,
        unselectedItemColor: Colors.grey.shade600,
        type: BottomNavigationBarType.fixed,
        iconSize: 26,
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Início'),

          BottomNavigationBarItem(
            icon: Icon(Icons.dining_outlined),
            label: 'Produtos',
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart_outlined),
            label: 'Carrinho',
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.list_alt_outlined),
            label: 'Pedidos',
          ),

          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Perfil'),
        ],
        currentIndex: currentIndex,
        onTap: onTap,
        selectedItemColor: Theme.of(context).colorScheme.primary,
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
