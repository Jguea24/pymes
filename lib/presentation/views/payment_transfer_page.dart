import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../domain/entities/transfer_payment_input_entity.dart';
import '../viewmodels/payments_viewmodel.dart';
import '../viewmodels/view_state.dart';
import 'payment_status_page.dart';

class PaymentTransferPage extends StatefulWidget {
  const PaymentTransferPage({
    super.key,
    required this.amount,
    this.orderId,
  });

  final double amount;
  final String? orderId;

  @override
  State<PaymentTransferPage> createState() => _PaymentTransferPageState();
}

class _PaymentTransferPageState extends State<PaymentTransferPage> {
  final _formKey = GlobalKey<FormState>();
  final _orderController = TextEditingController();
  final _amountController = TextEditingController();
  final _fullNameController = TextEditingController();
  final _accountController = TextEditingController();
  final _referenceController = TextEditingController();
  DateTime _transferDate = DateTime.now();
  XFile? _receipt;
  String? _selectedBank;

  final ImagePicker _picker = ImagePicker();

  static const _banks = <String>[
    'Banco Pichincha',
    'Banco Guayaquil',
    'Banco Pacífico',
    'Produbanco',
    'Banco Internacional',
    'Otro',
  ];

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
    _fullNameController.dispose();
    _accountController.dispose();
    _referenceController.dispose();
    super.dispose();
  }

  Future<void> _pickReceipt() async {
    final file = await _picker.pickImage(source: ImageSource.gallery);
    if (file == null) {
      return;
    }
    setState(() {
      _receipt = file;
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _transferDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked == null) {
      return;
    }
    setState(() {
      _transferDate = picked;
    });
  }

  Future<void> _submit() async {
    final vm = context.read<PaymentsViewModel>();
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final amount = double.tryParse(_amountController.text.trim()) ?? 0;
    if (amount <= 0) {
      _showMessage('Monto inválido');
      return;
    }

    final bankName = _selectedBank ?? '';
    if (bankName.trim().isEmpty) {
      _showMessage('Selecciona un banco');
      return;
    }

    List<int>? receiptBytes;
    String? receiptName;
    if (_receipt != null && kIsWeb) {
      receiptBytes = await _receipt!.readAsBytes();
      receiptName = _receipt!.name;
    }
    final input = TransferPaymentInputEntity(
      order: _orderController.text.trim(),
      amount: amount,
      bankName: bankName,
      accountNumber: _accountController.text.trim(),
      transactionReference: _referenceController.text.trim(),
      transferDate: _transferDate,
      receiptPath: _receipt?.path,
      receiptBytes: receiptBytes,
      receiptName: receiptName,
    );

    final success = await vm.createTransfer(input);
    if (!mounted) {
      return;
    }

    if (success) {
      final paymentId = vm.currentPayment?.id ?? '';
      _showMessage('Transferencia enviada');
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
      _showMessage(vm.errorMessage ?? 'No se pudo enviar');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  String _formatAmount() {
    final amount = double.tryParse(_amountController.text) ?? widget.amount;
    return amount.toStringAsFixed(2);
  }

  Widget _buildReceiptPreview(ColorScheme scheme) {
    if (_receipt == null) {
      return const SizedBox.shrink();
    }

    return FutureBuilder<Uint8List>(
      future: _receipt!.readAsBytes(),
      builder: (context, snapshot) {
        return Container(
          margin: const EdgeInsets.only(top: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: scheme.surfaceVariant.withOpacity(0.35),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Row(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: snapshot.hasData
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.memory(
                          snapshot.data!,
                          fit: BoxFit.cover,
                        ),
                      )
                    : const Center(
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Comprobante adjunto',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _receipt!.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => setState(() => _receipt = null),
                icon: Icon(Icons.close, color: scheme.onSurfaceVariant),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PaymentsViewModel>();
    final isLoading = vm.status == ViewStatus.loading;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: scheme.surfaceVariant.withOpacity(0.15),
      appBar: AppBar(
        title: const Text('Transferencia bancaria'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _AmountSummaryCard(
                amount: _formatAmount(),
                orderId: _orderController.text.trim(),
              ),
              const SizedBox(height: 16),
              _SectionCard(
                title: 'Datos del pago',
                child: Column(
                  children: [
                    TextFormField(
                      controller: _amountController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Monto',
                        prefixIcon: Icon(Icons.payments_outlined),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Ingresa el monto';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: _selectedBank,
                      decoration: const InputDecoration(
                        labelText: 'Banco',
                        prefixIcon: Icon(Icons.account_balance_outlined),
                      ),
                      items: _banks
                          .map(
                            (bank) => DropdownMenuItem(
                              value: bank,
                              child: Text(bank),
                            ),
                          )
                          .toList(),
                      onChanged: (value) => setState(() => _selectedBank = value),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Selecciona un banco';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _SectionCard(
                title: 'Información bancaria',
                child: Column(
                  children: [
                    TextFormField(
                      controller: _fullNameController,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Nombre completo',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _referenceController,
                      decoration: const InputDecoration(
                        labelText: 'Referencia de transferencia',
                        prefixIcon: Icon(Icons.receipt_long_outlined),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Ingresa la referencia';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      readOnly: true,
                      onTap: _pickDate,
                      decoration: InputDecoration(
                        labelText: 'Fecha de transferencia',
                        prefixIcon: const Icon(Icons.calendar_month_outlined),
                        suffixIcon: IconButton(
                          onPressed: _pickDate,
                          icon: const Icon(Icons.edit_calendar_outlined),
                        ),
                      ),
                      controller: TextEditingController(
                        text: _formatDate(_transferDate),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _SectionCard(
                title: 'Comprobante (opcional)',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    OutlinedButton.icon(
                      onPressed: _pickReceipt,
                      icon: const Icon(Icons.cloud_upload_outlined),
                      label: Text(
                        _receipt == null
                            ? 'Adjuntar comprobante'
                            : 'Cambiar comprobante',
                      ),
                    ),
                    _buildReceiptPreview(scheme),
                  ],
                ),
              ),
              if (vm.errorMessage != null && vm.status == ViewStatus.error) ...[
                const SizedBox(height: 12),
                Text(
                  vm.errorMessage!,
                  style: TextStyle(color: scheme.error),
                ),
              ],
              const SizedBox(height: 18),
              FilledButton(
                onPressed: isLoading ? null : _submit,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: isLoading
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Enviar transferencia'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.child,
  });

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      color: scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

class _AmountSummaryCard extends StatelessWidget {
  const _AmountSummaryCard({
    required this.amount,
    required this.orderId,
  });

  final String amount;
  final String orderId;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            scheme.primary.withOpacity(0.18),
            scheme.primary.withOpacity(0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: scheme.primary.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: scheme.primary,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.account_balance_wallet_outlined,
                color: Colors.white),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Monto a transferir',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  'USD $amount',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Order ID: $orderId',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}







