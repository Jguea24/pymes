import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/entities/pedido_entity.dart';
import '../viewmodels/pedidos_viewmodel.dart';
import '../viewmodels/view_state.dart';
import 'payment_transfer_page.dart';
import 'payment_cash_page.dart';

class PaymentMethodPage extends StatefulWidget {
  const PaymentMethodPage({
    super.key,
    required this.amount,
    this.orderId,
  });

  final double amount;
  final String? orderId;

  @override
  State<PaymentMethodPage> createState() => _PaymentMethodPageState();
}

class _PaymentMethodPageState extends State<PaymentMethodPage> {
  String? _selectedOrderId;
  bool _autoSelected = false;

  @override
  void initState() {
    super.initState();
    _selectedOrderId = widget.orderId;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final pedidosVm = context.read<PedidosViewModel>();
      if (pedidosVm.status == ViewStatus.idle && pedidosVm.pedidos.isEmpty) {
        pedidosVm.loadPedidos();
      }
    });
  }

  void _tryAutoSelect(PedidosViewModel vm) {
    if (_autoSelected) {
      return;
    }
    if ((_selectedOrderId ?? '').trim().isNotEmpty) {
      _autoSelected = true;
      return;
    }
    if (vm.pedidos.isEmpty) {
      return;
    }
    _autoSelected = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _selectedOrderId = vm.pedidos.first.id;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final pedidosVm = context.watch<PedidosViewModel>();
    _tryAutoSelect(pedidosVm);

    final hasOrders = pedidosVm.pedidos.isNotEmpty;
    final selectedOrderId = hasOrders && _selectedOrderId != null
        ? (pedidosVm.pedidos.any((p) => p.id == _selectedOrderId)
            ? _selectedOrderId
            : null)
        : _selectedOrderId;
    final canContinue = (selectedOrderId ?? '').trim().isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Metodo de pago'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _AmountCard(amount: widget.amount),
            const SizedBox(height: 16),
            Text(
              'Pedido (order)',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 8),
            if (pedidosVm.status == ViewStatus.loading && !hasOrders)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (!hasOrders)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Text(
                  pedidosVm.errorMessage ??
                      'No hay pedidos cargados. Crea un pedido primero.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: const Color(0xFF64748B),
                      ),
                ),
              )
            else
              DropdownButtonFormField<String>(
                value: selectedOrderId,
                items: pedidosVm.pedidos
                    .map((pedido) => _buildPedidoItem(context, pedido))
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedOrderId = value;
                  });
                },
                decoration: const InputDecoration(
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(),
                ),
              ),
            if (!canContinue)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'Selecciona un pedido para continuar.',
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: const Color(0xFFDC2626)),
                ),
              ),
            const SizedBox(height: 20),
            _MethodCard(
              title: 'Transferencia',
              subtitle: 'Sube el comprobante bancario',
              icon: Icons.account_balance,
              enabled: canContinue,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (context) => PaymentTransferPage(
                      amount: widget.amount,
                      orderId: selectedOrderId,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            _MethodCard(
              title: 'Efectivo',
              subtitle: 'Registra el pago en caja',
              icon: Icons.payments_outlined,
              enabled: canContinue,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (context) => PaymentCashPage(
                      amount: widget.amount,
                      orderId: selectedOrderId,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  DropdownMenuItem<String> _buildPedidoItem(
    BuildContext context,
    PedidoEntity pedido,
  ) {
    final label =
        '${pedido.clienteNombre} · ${pedido.estado} · ${_shortId(pedido.id)}';
    return DropdownMenuItem<String>(
      value: pedido.id,
      child: Text(
        label,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  String _shortId(String value) {
    if (value.length <= 6) {
      return value;
    }
    return value.substring(0, 6);
  }
}

class _AmountCard extends StatelessWidget {
  const _AmountCard({required this.amount});

  final double amount;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Total',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          Text(
            'USD ${amount.toStringAsFixed(2)}',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
        ],
      ),
    );
  }
}

class _MethodCard extends StatelessWidget {
  const _MethodCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
    required this.enabled,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final content = InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: enabled ? onTap : null,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: const Color(0xFF0F766E)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: const Color(0xFF64748B),
                        ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right),
          ],
        ),
      ),
    );

    if (enabled) {
      return content;
    }

    return Opacity(
      opacity: 0.5,
      child: content,
    );
  }
}





