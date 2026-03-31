import '../entities/payment_entity.dart';
import '../repositories/payments_repository.dart';

class GetPaymentUseCase {
  GetPaymentUseCase(this._repository);

  final PaymentsRepository _repository;

  Future<PaymentEntity> call(String id) {
    return _repository.getPayment(id);
  }
}
