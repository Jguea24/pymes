import '../entities/cash_payment_input_entity.dart';
import '../entities/payment_entity.dart';
import '../entities/transfer_payment_input_entity.dart';

abstract class PaymentsRepository {
  Future<PaymentEntity> createTransfer(TransferPaymentInputEntity input);

  Future<PaymentEntity> createCash(CashPaymentInputEntity input);

  Future<PaymentEntity> getPayment(String id);

  Future<PaymentEntity> confirmPayment(String id);
}
