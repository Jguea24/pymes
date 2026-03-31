import '../../domain/entities/payment_entity.dart';
import '../models/payment_model.dart';

PaymentEntity paymentToEntity(PaymentModel model) {
  return PaymentEntity(
    id: model.id,
    status: model.status,
    method: model.method,
    orderId: model.orderId,
    amount: model.amount,
    bankName: model.bankName?.isEmpty == true ? null : model.bankName,
    accountNumber: model.accountNumber?.isEmpty == true ? null : model.accountNumber,
    transactionReference:
        model.transactionReference?.isEmpty == true ? null : model.transactionReference,
    transferDate: model.transferDate,
    receiptUrl: model.receiptUrl?.isEmpty == true ? null : model.receiptUrl,
    cashReceived: model.cashReceived,
    confirmedBy: model.confirmedBy?.isEmpty == true ? null : model.confirmedBy,
  );
}
