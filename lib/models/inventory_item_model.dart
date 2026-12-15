class InventoryItem {
  final String id;
  final String name;
  final String category; // 'Paper', 'Ink / Toner', 'Binding'
  int currentStock;
  final int minThreshold;
  final String unit; // 'Reams', 'Units', 'Boxes', 'Packs'
  final double unitCost;
  DateTime lastUpdated;

  InventoryItem({
    required this.id,
    required this.name,
    required this.category,
    required this.currentStock,
    required this.minThreshold,
    required this.unit,
    required this.unitCost,
    DateTime? lastUpdated,
  }) : lastUpdated = lastUpdated ?? DateTime.now();

  bool get isLowStock => currentStock <= minThreshold;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'currentStock': currentStock,
      'minThreshold': minThreshold,
      'unit': unit,
      'unitCost': unitCost,
      'lastUpdated': lastUpdated.toIso8601String(),
    };
  }

  factory InventoryItem.fromJson(Map<String, dynamic> json) {
    return InventoryItem(
      id: json['id'] as String,
      name: json['name'] as String,
      category: json['category'] as String? ?? 'General',
      currentStock: json['currentStock'] as int? ?? 0,
      minThreshold: json['minThreshold'] as int? ?? 10,
      unit: json['unit'] as String? ?? 'Units',
      unitCost: (json['unitCost'] as num?)?.toDouble() ?? 0.0,
      lastUpdated: json['lastUpdated'] != null
          ? DateTime.parse(json['lastUpdated'])
          : DateTime.now(),
    );
  }
}
