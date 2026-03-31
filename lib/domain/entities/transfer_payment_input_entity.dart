class TransferPaymentInputEntity {
  const TransferPaymentInputEntity({
    required this.order,
    required this.amount,
    required this.bankName,
    required this.accountNumber,
    required this.transactionReference,
    required this.transferDate,
    this.receiptPath,
    this.receiptBytes,
    this.receiptName,
  });

  final String order;
  final double amount;
  final String bankName;
  final String accountNumber;
  final String transactionReference;
  final DateTime transferDate;
  final String? receiptPath;
  final List<int>? receiptBytes;
  final String? receiptName;
}

