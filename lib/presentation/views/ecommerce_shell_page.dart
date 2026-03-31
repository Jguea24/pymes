import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodels/orders_viewmodel.dart';
import '../viewmodels/nav_viewmodel.dart';
import 'orders_page.dart';
import 'profile_page.dart';
import 'ecommerce_home_page.dart';
import 'routes_page.dart';

class EcommerceShellPage extends StatefulWidget {
  const EcommerceShellPage({super.key, this.initialIndex = 0});

  final int initialIndex;

  @override
  State<EcommerceShellPage> createState() => _EcommerceShellPageState();
}

class _EcommerceShellPageState extends State<EcommerceShellPage> {
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) {
      return;
    }
    _initialized = true;
    context.read<NavViewModel>().setIndex(widget.initialIndex);
  }

  @override
  Widget build(BuildContext context) {
    final ordersVm = context.watch<OrdersViewModel>();
    final navVm = context.watch<NavViewModel>();

    final pages = const [
      EcommerceHomePage(),
      RoutesPage(),
      OrdersPage(),
      ProfilePage(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: navVm.index,
        children: pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: navVm.index,
        onTap: (value) {
          navVm.setIndex(value);
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF0F766E),
        unselectedItemColor: const Color(0xFF94A3B8),
        backgroundColor: Colors.white,
        items: [
          const BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: 'Inicio',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.local_shipping_outlined),
            label: 'Envios',
          ),
          BottomNavigationBarItem(
            icon: _PedidosBadge(count: ordersVm.activeCount),
            label: 'Pedidos',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }
}

class _PedidosBadge extends StatelessWidget {
  const _PedidosBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        const Icon(Icons.inventory_2_outlined),
        if (count > 0)
          Positioned(
            right: -6,
            top: -6,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFFEF4444),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                count.toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
