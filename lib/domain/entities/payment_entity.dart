class PaymentEntity {
  const PaymentEntity({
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
}
