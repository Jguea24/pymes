class CashPaymentInputEntity {
  const CashPaymentInputEntity({
    required this.order,
    required this.amount,
    required this.cashReceived,
    required this.confirmedBy,
  });

  final String order;
  final double amount;
  final double cashReceived;
  final String confirmedBy;

  Map<String, dynamic> toJson() {
    return {
      'order': order,
      'amount': amount,
      'cash_received': cashReceived,
      'confirmed_by': confirmedBy,
    };
  }
}
