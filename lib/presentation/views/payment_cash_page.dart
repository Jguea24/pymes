import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/entities/cash_payment_input_entity.dart';
import '../viewmodels/payments_viewmodel.dart';
import '../viewmodels/view_state.dart';
import 'payment_status_page.dart';

class PaymentCashPage extends StatefulWidget {
  const PaymentCashPage({
    super.key,
    required this.amount,
    this.orderId,
  });

  final double amount;
  final String? orderId;

  @override
  State<PaymentCashPage> createState() => _PaymentCashPageState();
}

class _PaymentCashPageState extends State<PaymentCashPage> {
  final _formKey = GlobalKey<FormState>();
  final _orderController = TextEditingController();
  final _amountController = TextEditingController();
  final _cashReceivedController = TextEditingController();
  final _confirmedByController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _orderController.text = widget.orderId ?? '';
    _amountController.text = widget.amount.toStringAsFixed(2);
  }

  @override
  void dispose() {
    _orderController.dispose();
    _amountController.dispose();
    _cashReceivedController.dispose();
    _confirmedByController.dispose();
    super.dispose();
  }

  double _parseDouble(String text) {
    return double.tryParse(text.trim()) ?? 0;
  }

  Future<void> _submit() async {
    final vm = context.read<PaymentsViewModel>();
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final amount = _parseDouble(_amountController.text);
    final cashReceived = _parseDouble(_cashReceivedController.text);
    if (amount <= 0 || cashReceived <= 0) {
      _showMessage('Valores invalidos');
      return;
    }

    final input = CashPaymentInputEntity(
      order: _orderController.text.trim(),
      amount: amount,
      cashReceived: cashReceived,
      confirmedBy: _confirmedByController.text.trim(),
    );

    final success = await vm.createCash(input);
    if (!mounted) {
      return;
    }

    if (success) {
      final paymentId = vm.currentPayment?.id ?? '';
      _showMessage('Pago en efectivo registrado');
      if (paymentId.isNotEmpty) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute<void>(
            builder: (context) => PaymentStatusPage(paymentId: paymentId),
          ),
        );
      } else {
        Navigator.pop(context);
      }
    } else {
      _showMessage(vm.errorMessage ?? 'No se pudo registrar');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PaymentsViewModel>();
    final isLoading = vm.status == ViewStatus.loading;
    final amount = _parseDouble(_amountController.text);
    final cash = _parseDouble(_cashReceivedController.text);
    final change = cash - amount;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pago en efectivo'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _orderController,
                decoration: const InputDecoration(labelText: 'Order'),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Ingresa el order';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Monto'),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Ingresa el monto';
                  }
                  return null;
                },
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _cashReceivedController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Efectivo recibido'),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Ingresa el efectivo recibido';
                  }
                  return null;
                },
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Vuelto',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  Text(
                    'USD ${change.toStringAsFixed(2)}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: change < 0 ? Colors.red : const Color(0xFF0F766E),
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _confirmedByController,
                decoration: const InputDecoration(labelText: 'Confirmado por'),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Ingresa quien confirma';
                  }
                  return null;
                },
              ),
              if (vm.errorMessage != null && vm.status == ViewStatus.error) ...[
                const SizedBox(height: 10),
                Text(
                  vm.errorMessage!,
                  style: const TextStyle(color: Colors.red),
                ),
              ],
              const SizedBox(height: 16),
              FilledButton(
                onPressed: isLoading ? null : _submit,
                child: isLoading
                    ? const SizedBox(
                        height: 16,
                        width: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Registrar pago'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
