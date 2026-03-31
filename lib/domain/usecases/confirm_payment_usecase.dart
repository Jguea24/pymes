import '../entities/payment_entity.dart';
import '../repositories/payments_repository.dart';

class ConfirmPaymentUseCase {
  ConfirmPaymentUseCase(this._repository);

  final PaymentsRepository _repository;

  Future<PaymentEntity> call(String id) {
    return _repository.confirmPayment(id);
  }
}
