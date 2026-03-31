import '../entities/payment_entity.dart';
import '../entities/transfer_payment_input_entity.dart';
import '../repositories/payments_repository.dart';

class CreateTransferPaymentUseCase {
  CreateTransferPaymentUseCase(this._repository);

  final PaymentsRepository _repository;

  Future<PaymentEntity> call(TransferPaymentInputEntity input) {
    return _repository.createTransfer(input);
  }
}
