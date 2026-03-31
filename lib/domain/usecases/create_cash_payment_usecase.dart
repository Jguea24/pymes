import '../entities/cash_payment_input_entity.dart';
import '../entities/payment_entity.dart';
import '../repositories/payments_repository.dart';

class CreateCashPaymentUseCase {
  CreateCashPaymentUseCase(this._repository);

  final PaymentsRepository _repository;

  Future<PaymentEntity> call(CashPaymentInputEntity input) {
    return _repository.createCash(input);
  }
}
