import '../../domain/entities/cash_payment_input_entity.dart';
import '../../domain/entities/payment_entity.dart';
import '../../domain/entities/transfer_payment_input_entity.dart';
import '../../domain/repositories/payments_repository.dart';
import '../datasources/payments_remote_ds.dart';
import '../mappers/payment_mapper.dart';

class PaymentsRepositoryImpl implements PaymentsRepository {
  PaymentsRepositoryImpl(this._remoteDataSource);

  final PaymentsRemoteDataSource _remoteDataSource;

  @override
  Future<PaymentEntity> createTransfer(TransferPaymentInputEntity input) async {
    final model = await _remoteDataSource.createTransfer(input);
    return paymentToEntity(model);
  }

  @override
  Future<PaymentEntity> createCash(CashPaymentInputEntity input) async {
    final model = await _remoteDataSource.createCash(input);
    return paymentToEntity(model);
  }

  @override
  Future<PaymentEntity> getPayment(String id) async {
    final model = await _remoteDataSource.getPayment(id);
    return paymentToEntity(model);
  }

  @override
  Future<PaymentEntity> confirmPayment(String id) async {
    final model = await _remoteDataSource.confirmPayment(id);
    return paymentToEntity(model);
  }
}
