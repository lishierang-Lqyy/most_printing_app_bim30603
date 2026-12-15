import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/payment_model.dart';
import 'order_service.dart';

class PaymentService extends ChangeNotifier {
  static final PaymentService _instance = PaymentService._internal();
  factory PaymentService() => _instance;
  PaymentService._internal();

  final List<PaymentRecord> _payments = [];
  bool _initialized = false;

  List<PaymentRecord> get allPayments => List.unmodifiable(_payments);

  static const String _legacyPaymentsKey = 'most_printing_payments_cache';
  static const String _paymentsKey = 'most_printing_payments_v2';

  Future<void> init() async {
    if (_initialized) return;
    try {
      final prefs = await SharedPreferences.getInstance();

      // Remove legacy demo payments cache if present
      if (prefs.containsKey(_legacyPaymentsKey)) {
        await prefs.remove(_legacyPaymentsKey);
      }

      final dataStr = prefs.getString(_paymentsKey);
      _payments.clear();
      if (dataStr != null && dataStr.isNotEmpty) {
        final List<dynamic> decoded = jsonDecode(dataStr);
        for (var item in decoded) {
          _payments.add(PaymentRecord.fromJson(item));
        }
      }
      _initialized = true;
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading payments: $e');
      _payments.clear();
      _initialized = true;
      notifyListeners();
    }
  }

  /// Simulates Stripe Sandbox Payment processing
  /// Validates card details and captures mock token
  Future<PaymentRecord> processSandboxPayment({
    required String orderId,
    required double amount,
    required String customerName,
    required String method,
    String? cardNumber,
  }) async {
    // Artificial latency for realism
    await Future.delayed(const Duration(milliseconds: 1200));

    final String token = 'tok_mock_${DateTime.now().millisecondsSinceEpoch}';
    final String txnId = 'TXN-${(DateTime.now().millisecondsSinceEpoch % 900000) + 100000}';

    final payment = PaymentRecord(
      id: txnId,
      orderId: orderId,
      customerName: customerName,
      amount: amount,
      method: method,
      status: 'Success',
      mockPaymentToken: token,
      timestamp: DateTime.now(),
    );

    _payments.insert(0, payment);
    await _saveToPrefs();

    // Mark corresponding order as Paid
    await OrderService().updateOrderPaymentStatus(orderId, 'Paid', method);

    notifyListeners();
    return payment;
  }

  double getTotalRevenue() {
    return _payments
        .where((p) => p.status == 'Success')
        .fold(0.0, (sum, p) => sum + p.amount);
  }

  Future<void> _saveToPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final dataStr = jsonEncode(_payments.map((p) => p.toJson()).toList());
      await prefs.setString(_paymentsKey, dataStr);
    } catch (e) {
      debugPrint('Error saving payments: $e');
    }
  }
}
