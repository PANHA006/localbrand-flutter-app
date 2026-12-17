import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'payment_models.dart';

/// ហៅ endpoints checkout/payment ដែលមានស្រាប់លើ hosted backend។
///
/// - `POST /api/orders`
/// - `POST /api/payments/khqr/check`
/// - `POST /api/payments/khqr/generate`
/// - `POST /api/payments/khqr/cancel`
class CheckoutService {
  final ApiClient apiClient;

  CheckoutService(this.apiClient);

  Future<CheckoutResult> createOrder(Map<String, dynamic> payload) async {
    try {
      final response = await apiClient.post<Map<String, dynamic>>(
        '/orders',
        data: payload,
      );
      return CheckoutResult.fromResponse(response.data ?? const {});
    } catch (error) {
      throw apiClient.toException(error);
    }
  }

  /// ពិនិត្យការបង់ប្រាក់។ មិន throw សម្រាប់កំហុសធម្មតា —
  /// ត្រឡប់ state ដើម្បីឲ្យ UI សម្រេច (ឈប់ poll / ព្យាយាមម្តងទៀត)។
  Future<PaymentCheckResult> checkPayment(String orderNumber) async {
    try {
      final response = await apiClient.post<Map<String, dynamic>>(
        '/payments/khqr/check',
        data: {'orderNumber': orderNumber},
      );
      return PaymentCheckResult.fromMap(response.data ?? const {});
    } catch (error) {
      final apiError = apiClient.toException(error);

      // 404 → session ផុតកំណត់ ឬត្រូវលុប
      if (apiError.isNotFound) {
        return PaymentCheckResult(
          state: PaymentCheckState.expired,
          orderNumber: orderNumber,
          message: apiError.message,
        );
      }

      return PaymentCheckResult(
        state: PaymentCheckState.error,
        orderNumber: orderNumber,
        message: apiError.message,
      );
    }
  }

  /// បង្កើត QR ឡើងវិញ (ពេលផុតកំណត់ ឬចង់ប្តូររូបិយប័ណ្ណ)។
  Future<KhqrPayload> generateQr(
    String orderNumber, {
    String? currency,
    bool regenerate = true,
  }) async {
    try {
      final response = await apiClient.post<Map<String, dynamic>>(
        '/payments/khqr/generate',
        data: {
          'orderNumber': orderNumber,
          'currency': ?currency,
          'regenerate': regenerate,
        },
      );
      return KhqrPayload.fromMap(response.data ?? const {});
    } catch (error) {
      throw apiClient.toException(error);
    }
  }

  /// បោះបង់ payment session (ត្រូវការ login)។
  Future<void> cancelPayment(String orderNumber) async {
    try {
      await apiClient.post<Map<String, dynamic>>(
        '/payments/khqr/cancel',
        data: {'orderNumber': orderNumber},
      );
    } catch (error) {
      final apiError = apiClient.toException(error);
      // 404 = លុបរួចហើយ → ចាត់ទុកជាជោគជ័យ
      if (apiError.isNotFound) return;
      throw apiError;
    }
  }

  ApiException toException(Object error) => apiClient.toException(error);
}

final checkoutServiceProvider = Provider<CheckoutService>((ref) {
  return CheckoutService(ref.watch(apiClientProvider));
});
