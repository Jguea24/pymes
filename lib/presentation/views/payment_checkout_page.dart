import 'package:flutter/material.dart';

import '../../domain/entities/order_entity.dart';
import 'payment_cash_page.dart';
import 'payment_transfer_page.dart';

class PaymentCheckoutPage extends StatefulWidget {
  const PaymentCheckoutPage({
    super.key,
    required this.order,
  });

  final OrderEntity order;

  @override
  State<PaymentCheckoutPage> createState() => _PaymentCheckoutPageState();
}

class _PaymentCheckoutPageState extends State<PaymentCheckoutPage> {
  String? _method;

  void _payNow() {
    if (_method == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona un metodo de pago')),
      );
      return;
    }

    if (_method == 'transferencia') {
      Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (context) => PaymentTransferPage(
            amount: widget.order.total,
            orderId: widget.order.id,
          ),
        ),
      );
      return;
    }

    if (_method == 'efectivo') {
      Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (context) => PaymentCashPage(
            amount: widget.order.total,
            orderId: widget.order.id,
          ),
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Tarjeta disponible proximamente')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.order.total.toStringAsFixed(2);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pago'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _OrderSummary(order: widget.order),
            const SizedBox(height: 16),
            Text(
              'Metodo de pago',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 8),
            _MethodTile(
              label: 'Tarjeta',
              value: 'tarjeta',
              groupValue: _method,
              onChanged: (value) => setState(() => _method = value),
            ),
            _MethodTile(
              label: 'Transferencia',
              value: 'transferencia',
              groupValue: _method,
              onChanged: (value) => setState(() => _method = value),
            ),
            _MethodTile(
              label: 'Efectivo',
              value: 'efectivo',
              groupValue: _method,
              onChanged: (value) => setState(() => _method = value),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _payNow,
              child: Text('Pagar ahora · USD $total'),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderSummary extends StatelessWidget {
  const _OrderSummary({required this.order});

  final OrderEntity order;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Resumen del pedido',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 8),
            ...order.items.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(child: Text('${item.nombre} x${item.cantidad}')),
                    Text('USD ${item.subtotal.toStringAsFixed(2)}'),
                  ],
                ),
              ),
            ),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Total'),
                Text(
                  'USD ${order.total.toStringAsFixed(2)}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MethodTile extends StatelessWidget {
  const _MethodTile({
    required this.label,
    required this.value,
    required this.groupValue,
    required this.onChanged,
  });

  final String label;
  final String value;
  final String? groupValue;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: RadioListTile<String>(
        value: value,
        groupValue: groupValue,
        onChanged: onChanged,
        title: Text(label),
      ),
    );
  }
}
