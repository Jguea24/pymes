import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../core/errors/api_exception.dart';
import '../../core/network/api_paths.dart';
import '../../core/network/api_response_parser.dart';
import '../../domain/entities/cash_payment_input_entity.dart';
import '../../domain/entities/transfer_payment_input_entity.dart';
import '../models/payment_model.dart';

class PaymentsRemoteDataSource {
  PaymentsRemoteDataSource(this._dio);

  final Dio _dio;

  Future<PaymentModel> createTransfer(TransferPaymentInputEntity input) async {
    try {
      final formData = FormData.fromMap({
        'order': input.order,
        'amount': input.amount,
        'bank_name': input.bankName,
        'account_number': input.accountNumber,
        'transaction_reference': input.transactionReference,
        'transfer_date': input.transferDate.toIso8601String().split('T').first,
      });

            final receiptBytes = input.receiptBytes;
      final receiptPath = input.receiptPath?.trim() ?? '';
      if (receiptBytes != null && receiptBytes.isNotEmpty) {
        formData.files.add(
          MapEntry(
            'transfer_receipt',
            MultipartFile.fromBytes(
              receiptBytes,
              filename: input.receiptName ?? 'comprobante.jpg',
            ),
          ),
        );
      } else if (receiptPath.isNotEmpty && !kIsWeb) {
        formData.files.add(
          MapEntry(
            'transfer_receipt',
            await MultipartFile.fromFile(receiptPath),
          ),
        );
      }
final response = await _dio.post<dynamic>(
        ApiPaths.paymentsTransfer,
        data: formData,
      );
      final map = ApiResponseParser.extractMap(
        response.data,
        statusCode: response.statusCode,
      );
      return PaymentModel.fromJson(map);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<PaymentModel> createCash(CashPaymentInputEntity input) async {
    try {
      final response = await _dio.post<dynamic>(
        ApiPaths.paymentsCash,
        data: input.toJson(),
      );
      final map = ApiResponseParser.extractMap(
        response.data,
        statusCode: response.statusCode,
      );
      return PaymentModel.fromJson(map);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<PaymentModel> getPayment(String id) async {
    try {
      final response = await _dio.get<dynamic>(ApiPaths.paymentById(id));
      final map = ApiResponseParser.extractMap(
        response.data,
        statusCode: response.statusCode,
      );
      return PaymentModel.fromJson(map);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<PaymentModel> confirmPayment(String id) async {
    try {
      final response = await _dio.patch<dynamic>(ApiPaths.paymentConfirm(id));
      final map = ApiResponseParser.extractMap(
        response.data,
        statusCode: response.statusCode,
      );
      return PaymentModel.fromJson(map);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}



