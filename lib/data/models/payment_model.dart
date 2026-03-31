import '../../core/utils/json_reader.dart';

class PaymentModel {
  const PaymentModel({
    required this.id,
    required this.status,
    required this.method,
    required this.orderId,
    required this.amount,
    this.bankName,
    this.accountNumber,
    this.transactionReference,
    this.transferDate,
    this.receiptUrl,
    this.cashReceived,
    this.confirmedBy,
  });

  final String id;
  final String status;
  final String method;
  final String orderId;
  final double amount;
  final String? bankName;
  final String? accountNumber;
  final String? transactionReference;
  final DateTime? transferDate;
  final String? receiptUrl;
  final double? cashReceived;
  final String? confirmedBy;

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    final transferDateRaw = JsonReader.first(
      json,
      const ['transfer_date', 'fecha_transferencia', 'fecha', 'date'],
    );
    DateTime? transferDate;
    if (transferDateRaw is String) {
      transferDate = DateTime.tryParse(transferDateRaw);
    } else if (transferDateRaw is DateTime) {
      transferDate = transferDateRaw;
    }

    return PaymentModel(
      id: JsonReader.asStringId(json, const ['id', 'uuid', 'pk']),
      status: JsonReader.asString(
        json,
        const ['status', 'estado'],
        fallback: 'pending',
      ),
      method: JsonReader.asString(
        json,
        const ['method', 'metodo', 'payment_method', 'tipo'],
        fallback: 'unknown',
      ),
      orderId: JsonReader.asStringId(
        json,
        const ['order', 'pedido', 'orden'],
      ),
      amount: JsonReader.asDouble(json, const ['amount', 'monto', 'total']),
      bankName: JsonReader.asString(
        json,
        const ['bank_name', 'banco'],
        fallback: '',
      ),
      accountNumber: JsonReader.asString(
        json,
        const ['account_number', 'cuenta'],
        fallback: '',
      ),
      transactionReference: JsonReader.asString(
        json,
        const ['transaction_reference', 'referencia'],
        fallback: '',
      ),
      transferDate: transferDate,
      receiptUrl: JsonReader.asString(
        json,
        const ['transfer_receipt', 'comprobante', 'receipt'],
        fallback: '',
      ),
      cashReceived: JsonReader.asDouble(
        json,
        const ['cash_received', 'efectivo_recibido', 'cash'],
      ),
      confirmedBy: JsonReader.asString(
        json,
        const ['confirmed_by', 'confirmado_por'],
        fallback: '',
      ),
    );
  }
}
