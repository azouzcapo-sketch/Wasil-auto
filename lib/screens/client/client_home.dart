import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/store.dart';
import 'cart_view.dart';
import 'catalog_tab.dart';
import 'orders_tab.dart';

class ClientHome extends StatefulWidget {
  const ClientHome({super.key});

  /// Permet aux écrans enfants d'aller à l'onglet panier ou commandes.
  static void goTo(BuildContext context, int tab) =>
      context.findAncestorStateOfType<_ClientHomeState>()?.go(tab);

  @override
  State<ClientHome> createState() => _ClientHomeState();
}

class _ClientHomeState extends State<ClientHome> {
  int _tab = 0;
  void go(int t) => setState(() => _tab = t);

  @override
  Widget build(BuildContext context) {
    final count = context.watch<Store>().cartCount;
    return Scaffold(
      body: IndexedStack(index: _tab, children: const [
        CatalogTab(),
        CartView(),
        OrdersTab(),
      ]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: go,
        destinations: [
          const NavigationDestination(
              icon: Icon(Icons.search_outlined),
              selectedIcon: Icon(Icons.search),
              label: 'القطع'),
          NavigationDestination(
              icon: Badge(
                isLabelVisible: count > 0,
                label: Text('$count'),
                child: const Icon(Icons.shopping_bag_outlined),
              ),
              selectedIcon: const Icon(Icons.shopping_bag),
              label: 'الپانيي'),
          const NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined),
              selectedIcon: Icon(Icons.receipt_long),
              label: 'كوموندياتي'),
        ],
      ),
    );
  }
}
