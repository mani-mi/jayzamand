import 'package:flutter/foundation.dart';

enum PurchaseStatus { success, cancelled, failed, unavailable }

class PurchaseResult {
  const PurchaseResult(this.status, {this.token, this.message});
  final PurchaseStatus status;
  final String? token, message;
}

abstract class BillingService {
  /// خرید یک محصول مصرفی. فقط در حالت success سکه اضافه می‌شود.
  Future<PurchaseResult> purchase(String sku);
}

/// فقط برای توسعه (در release استفاده نمی‌شود).
class DebugBilling implements BillingService {
  @override
  Future<PurchaseResult> purchase(String sku) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    return PurchaseResult(PurchaseStatus.success, token: 'debug-${DateTime.now().millisecondsSinceEpoch}');
  }
}

/// TODO: پس از دریافت اطلاعات مایکت (SDK/پکیج، SKUها، کلید RSA) پیاده‌سازی شود:
/// ۱) اتصال به سرویس مایکت  ۲) launchPurchaseFlow(sku)  ۳) تأیید توکن  ۴) consume محصول.
class MyketBilling implements BillingService {
  @override
  Future<PurchaseResult> purchase(String sku) async =>
      const PurchaseResult(PurchaseStatus.unavailable, message: 'پرداخت مایکت هنوز پیکربندی نشده است');
}

BillingService createBilling() => kReleaseMode ? MyketBilling() : DebugBilling();
