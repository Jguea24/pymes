import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/entities/payment_entity.dart';
import '../viewmodels/payments_viewmodel.dart';
import '../viewmodels/view_state.dart';

class PaymentStatusPage extends StatefulWidget {
  const PaymentStatusPage({
    super.key,
    required this.paymentId,
  });

  final String paymentId;

  @override
  State<PaymentStatusPage> createState() => _PaymentStatusPageState();
}

class _PaymentStatusPageState extends State<PaymentStatusPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PaymentsViewModel>().getPayment(widget.paymentId);
    });
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PaymentsViewModel>();
    final payment = vm.currentPayment;
    final isLoading = vm.status == ViewStatus.loading;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Estado del pago'),
        actions: [
          IconButton(
            tooltip: 'Refrescar',
            onPressed: () => vm.getPayment(widget.paymentId),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (isLoading && payment == null)
              const Center(child: CircularProgressIndicator())
            else if (payment == null)
              Text(vm.errorMessage ?? 'No se pudo cargar el pago')
            else ...[
              _StatusCard(payment: payment),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () {
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
                child: const Text('Volver al inicio'),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: isLoading
                    ? null
                    : () async {
                        final success =
                            await vm.confirmPayment(widget.paymentId);
                        if (!mounted) {
                          return;
                        }
                        if (success) {
                          _showMessage('Pago confirmado');
                        } else {
                          _showMessage(vm.errorMessage ??
                              'No se pudo confirmar el pago');
                        }
                      },
                child: isLoading
                    ? const SizedBox(
                        height: 16,
                        width: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Confirmar pago'),
              ),
              if (vm.errorMessage != null && vm.status == ViewStatus.error) ...[
                const SizedBox(height: 10),
                Text(
                  vm.errorMessage!,
                  style: const TextStyle(color: Colors.red),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.payment});

  final PaymentEntity payment;

  @override
  Widget build(BuildContext context) {
    final status = payment.status;
    final method = payment.method;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Pago #${payment.id}',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 8),
          _InfoRow(label: 'Estado', value: status),
          _InfoRow(label: 'Metodo', value: method),
          _InfoRow(label: 'Order', value: payment.orderId.isEmpty ? '-' : payment.orderId),
          _InfoRow(
            label: 'Monto',
            value: 'USD ${payment.amount.toStringAsFixed(2)}',
          ),
          if ((payment.bankName ?? '').toString().isNotEmpty)
            _InfoRow(label: 'Banco', value: payment.bankName!),
          if ((payment.accountNumber ?? '').toString().isNotEmpty)
            _InfoRow(label: 'Cuenta', value: payment.accountNumber!),
          if ((payment.transactionReference ?? '').toString().isNotEmpty)
            _InfoRow(label: 'Referencia', value: payment.transactionReference!),
          if (payment.cashReceived != null)
            _InfoRow(
              label: 'Efectivo recibido',
              value: 'USD ${payment.cashReceived!.toStringAsFixed(2)}',
            ),
          if ((payment.confirmedBy ?? '').toString().isNotEmpty)
            _InfoRow(label: 'Confirmado por', value: payment.confirmedBy!),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: const Color(0xFF64748B),
                  ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}





