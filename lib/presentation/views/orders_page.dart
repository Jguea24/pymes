import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/entities/order_entity.dart';
import '../viewmodels/orders_viewmodel.dart';
import 'payment_checkout_page.dart';

class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<OrdersViewModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('Pedidos')),
      body: vm.orders.isEmpty
          ? const Center(child: Text('No hay pedidos confirmados.'))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: vm.orders.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final order = vm.orders[index];
                return _OrderCard(order: order);
              },
            ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order});

  final OrderEntity order;

  @override
  Widget build(BuildContext context) {
    final totalText = order.total.toStringAsFixed(2);
    final itemsCount = order.items.fold<int>(0, (sum, i) => sum + i.cantidad);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Pedido ${order.id}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
                _StatusChip(status: order.status),
                const SizedBox(width: 8),
                IconButton(
                  tooltip: 'Eliminar pedido',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Eliminar pedido'),
                        content: const Text(
                          '¿Seguro que deseas eliminar este pedido?',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: const Text('Cancelar'),
                          ),
                          FilledButton(
                            onPressed: () => Navigator.pop(context, true),
                            child: const Text('Eliminar'),
                          ),
                        ],
                      ),
                    );
                    if (confirm != true) return;
                    final ordersVm = context.read<OrdersViewModel>();
                    final ok = await ordersVm.deleteOrder(order.id);
                    if (!context.mounted) return;
                    if (!ok) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            ordersVm.error ?? 'No se pudo eliminar el pedido',
                          ),
                        ),
                      );
                      return;
                    }
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Pedido eliminado')),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text('$itemsCount productos USD $totalText'),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (context) => PaymentCheckoutPage(order: order),
                  ),
                );
              },
              child: const Text('Continuar con el pago'),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    Color color;
    String label;

    switch (status) {
      case 'en_proceso':
        color = const Color(0xFFF59E0B);
        label = 'En proceso';
        break;
      case 'completado':
        color = const Color(0xFF10B981);
        label = 'Completado';
        break;
      default:
        color = const Color(0xFF6366F1);
        label = 'Pendiente';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}
