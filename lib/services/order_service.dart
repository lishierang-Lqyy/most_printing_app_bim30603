import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/print_order_model.dart';

class OrderService extends ChangeNotifier {
  static final OrderService _instance = OrderService._internal();
  factory OrderService() => _instance;
  OrderService._internal();

  final List<PrintOrder> _orders = [];
  bool _initialized = false;

  List<PrintOrder> get allOrders => List.unmodifiable(_orders);

  static const String _legacyOrdersKey = 'most_printing_orders_cache';
  static const String _ordersKey = 'most_printing_orders_v2';

  Future<void> init() async {
    if (_initialized) return;
    try {
      final prefs = await SharedPreferences.getInstance();

      // Remove legacy demo orders cache if present
      if (prefs.containsKey(_legacyOrdersKey)) {
        await prefs.remove(_legacyOrdersKey);
      }

      final dataStr = prefs.getString(_ordersKey);
      _orders.clear();
      if (dataStr != null && dataStr.isNotEmpty) {
        final List<dynamic> decoded = jsonDecode(dataStr);
        for (var item in decoded) {
          _orders.add(PrintOrder.fromJson(item));
        }
      }
      _initialized = true;
      notifyListeners();
    } catch (e) {
      debugPrint('Error initializing orders: $e');
      _orders.clear();
      _initialized = true;
      notifyListeners();
    }
  }

  List<PrintOrder> getOrdersForUser(String userId) {
    if (userId.isEmpty) return [];
    return _orders.where((o) => o.userId == userId).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  PrintOrder? getOrderById(String orderId) {
    try {
      return _orders.firstWhere((o) => o.id == orderId);
    } catch (_) {
      return null;
    }
  }

  Future<PrintOrder> createOrder(PrintOrder order) async {
    _orders.insert(0, order);
    await _saveToPrefs();
    notifyListeners();
    return order;
  }

  Future<void> updateOrderStatus(String orderId, String newStatus) async {
    final index = _orders.indexWhere((o) => o.id == orderId);
    if (index != -1) {
      _orders[index].status = newStatus;
      if (newStatus == 'Completed') {
        _orders[index].completedAt = DateTime.now();
      }
      await _saveToPrefs();
      notifyListeners();
    }
  }

  Future<void> updateOrderPaymentStatus(
    String orderId,
    String paymentStatus,
    String method,
  ) async {
    final index = _orders.indexWhere((o) => o.id == orderId);
    if (index != -1) {
      _orders[index].paymentStatus = paymentStatus;
      _orders[index].paymentMethod = method;
      await _saveToPrefs();
      notifyListeners();
    }
  }

  Future<void> _saveToPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final dataStr = jsonEncode(_orders.map((o) => o.toJson()).toList());
      await prefs.setString(_ordersKey, dataStr);
    } catch (e) {
      debugPrint('Error saving orders to prefs: $e');
    }
  }
}
