import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/inventory_item_model.dart';

class InventoryService extends ChangeNotifier {
  static final InventoryService _instance = InventoryService._internal();
  factory InventoryService() => _instance;
  InventoryService._internal();

  final List<InventoryItem> _items = [];
  bool _initialized = false;

  List<InventoryItem> get allItems => List.unmodifiable(_items);

  List<InventoryItem> get lowStockItems =>
      _items.where((i) => i.isLowStock).toList();

  int get lowStockCount => lowStockItems.length;

  static const String _inventoryKey = 'most_printing_inventory_cache';

  Future<void> init() async {
    if (_initialized) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final dataStr = prefs.getString(_inventoryKey);
      if (dataStr != null && dataStr.isNotEmpty) {
        final List<dynamic> decoded = jsonDecode(dataStr);
        _items.clear();
        for (var item in decoded) {
          _items.add(InventoryItem.fromJson(item));
        }
      } else {
        _seedInitialInventory();
        await _saveToPrefs();
      }
      _initialized = true;
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading inventory: $e');
      _seedInitialInventory();
      _initialized = true;
      notifyListeners();
    }
  }

  void _seedInitialInventory() {
    _items.clear();
    _items.addAll([
      InventoryItem(
        id: 'INV-01',
        name: 'A4 Paper (70gsm IK Plus)',
        category: 'Paper',
        currentStock: 4, // Low stock demo!
        minThreshold: 10,
        unit: 'Reams',
        unitCost: 12.50,
      ),
      InventoryItem(
        id: 'INV-02',
        name: 'A4 Paper (80gsm Double A)',
        category: 'Paper',
        currentStock: 18,
        minThreshold: 8,
        unit: 'Reams',
        unitCost: 14.80,
      ),
      InventoryItem(
        id: 'INV-03',
        name: 'A3 Paper (80gsm Premium)',
        category: 'Paper',
        currentStock: 2, // Low stock demo!
        minThreshold: 5,
        unit: 'Reams',
        unitCost: 28.00,
      ),
      InventoryItem(
        id: 'INV-04',
        name: 'Black Laser Toner (HP CF283A)',
        category: 'Ink / Toner',
        currentStock: 3,
        minThreshold: 2,
        unit: 'Cartridges',
        unitCost: 85.00,
      ),
      InventoryItem(
        id: 'INV-05',
        name: 'Cyan Color Ink Tank (Epson 003)',
        category: 'Ink / Toner',
        currentStock: 1, // Low stock demo!
        minThreshold: 2,
        unit: 'Bottles',
        unitCost: 32.00,
      ),
      InventoryItem(
        id: 'INV-06',
        name: 'Plastic Comb Spine (12mm / 80 sheets)',
        category: 'Binding',
        currentStock: 45,
        minThreshold: 20,
        unit: 'Units',
        unitCost: 0.35,
      ),
      InventoryItem(
        id: 'INV-07',
        name: 'Clear PVC Binding Cover Sheet',
        category: 'Binding',
        currentStock: 120,
        minThreshold: 50,
        unit: 'Sheets',
        unitCost: 0.20,
      ),
    ]);
  }

  Future<void> updateStock(String itemId, int newQuantity) async {
    final index = _items.indexWhere((i) => i.id == itemId);
    if (index != -1) {
      _items[index].currentStock = newQuantity;
      _items[index].lastUpdated = DateTime.now();
      await _saveToPrefs();
      notifyListeners();
    }
  }

  Future<void> adjustStock(String itemId, int delta) async {
    final index = _items.indexWhere((i) => i.id == itemId);
    if (index != -1) {
      final updated = _items[index].currentStock + delta;
      _items[index].currentStock = updated < 0 ? 0 : updated;
      _items[index].lastUpdated = DateTime.now();
      await _saveToPrefs();
      notifyListeners();
    }
  }

  Future<void> _saveToPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final dataStr = jsonEncode(_items.map((i) => i.toJson()).toList());
      await prefs.setString(_inventoryKey, dataStr);
    } catch (e) {
      debugPrint('Error saving inventory: $e');
    }
  }
}
