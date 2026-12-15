class PrintOrder {
  final String id;
  final String userId;
  final String customerName;
  final String customerPhone;
  final String fileName;
  final String? fileUrlOrPath;
  final String paperSize; // 'A4', 'A3', 'B5'
  final String paperGsm; // '70gsm', '80gsm', '100gsm Art Paper'
  final String colorMode; // 'Black & White', 'Full Color'
  final bool isDoubleSided; // true = 2-sided, false = 1-sided
  final int totalPages;
  final int copies;
  final String bindingType; // 'None', 'Stapler', 'Comb Binding', 'Spiral Wire-O', 'Hardcover'
  final String specialNotes;
  final double totalPrice;
  String status; // 'Pending', 'Printing', 'Ready for Pick-up', 'Completed', 'Cancelled'
  String paymentStatus; // 'Unpaid', 'Paid'
  String paymentMethod; // 'Mock Stripe / Card', 'FPX Online', 'Cash on Pickup'
  final DateTime createdAt;
  DateTime? completedAt;

  PrintOrder({
    required this.id,
    required this.userId,
    required this.customerName,
    required this.customerPhone,
    required this.fileName,
    this.fileUrlOrPath,
    this.paperSize = 'A4',
    this.paperGsm = '70gsm',
    this.colorMode = 'Black & White',
    this.isDoubleSided = false,
    this.totalPages = 1,
    this.copies = 1,
    this.bindingType = 'None',
    this.specialNotes = '',
    required this.totalPrice,
    this.status = 'Pending',
    this.paymentStatus = 'Unpaid',
    this.paymentMethod = 'Cash on Pickup',
    DateTime? createdAt,
    this.completedAt,
  }) : createdAt = createdAt ?? DateTime.now();

  static double calculatePrice({
    required String paperSize,
    required String paperGsm,
    required String colorMode,
    required bool isDoubleSided,
    required int totalPages,
    required int copies,
    required String bindingType,
  }) {
    // Base cost per page
    double perPage = (colorMode == 'Full Color') ? 0.60 : 0.10;

    // Paper size multiplier
    if (paperSize == 'A3') perPage *= 2.0;
    if (paperSize == 'B5') perPage *= 0.9;

    // GSM additions
    if (paperGsm == '80gsm') perPage += 0.02;
    if (paperGsm == '100gsm Art Paper') perPage += 0.06;

    // Double-sided discount (saves paper)
    if (isDoubleSided) {
      perPage *= 0.90;
    }

    double printCost = perPage * totalPages * copies;

    // Binding cost (per copy)
    double bindingCost = 0.0;
    switch (bindingType) {
      case 'Stapler':
        bindingCost = 0.50;
        break;
      case 'Comb Binding':
        bindingCost = 2.50;
        break;
      case 'Spiral Wire-O':
        bindingCost = 4.00;
        break;
      case 'Hardcover':
        bindingCost = 7.50;
        break;
      case 'None':
      default:
        bindingCost = 0.0;
        break;
    }

    double total = printCost + (bindingCost * copies);
    return double.parse(total.toStringAsFixed(2));
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'customerName': customerName,
      'customerPhone': customerPhone,
      'fileName': fileName,
      'fileUrlOrPath': fileUrlOrPath,
      'paperSize': paperSize,
      'paperGsm': paperGsm,
      'colorMode': colorMode,
      'isDoubleSided': isDoubleSided,
      'totalPages': totalPages,
      'copies': copies,
      'bindingType': bindingType,
      'specialNotes': specialNotes,
      'totalPrice': totalPrice,
      'status': status,
      'paymentStatus': paymentStatus,
      'paymentMethod': paymentMethod,
      'createdAt': createdAt.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
    };
  }

  factory PrintOrder.fromJson(Map<String, dynamic> json) {
    return PrintOrder(
      id: json['id'] as String,
      userId: json['userId'] as String? ?? '',
      customerName: json['customerName'] as String? ?? 'Student',
      customerPhone: json['customerPhone'] as String? ?? '',
      fileName: json['fileName'] as String? ?? 'Document.pdf',
      fileUrlOrPath: json['fileUrlOrPath'] as String?,
      paperSize: json['paperSize'] as String? ?? 'A4',
      paperGsm: json['paperGsm'] as String? ?? '70gsm',
      colorMode: json['colorMode'] as String? ?? 'Black & White',
      isDoubleSided: json['isDoubleSided'] as bool? ?? false,
      totalPages: json['totalPages'] as int? ?? 1,
      copies: json['copies'] as int? ?? 1,
      bindingType: json['bindingType'] as String? ?? 'None',
      specialNotes: json['specialNotes'] as String? ?? '',
      totalPrice: (json['totalPrice'] as num?)?.toDouble() ?? 0.0,
      status: json['status'] as String? ?? 'Pending',
      paymentStatus: json['paymentStatus'] as String? ?? 'Unpaid',
      paymentMethod: json['paymentMethod'] as String? ?? 'Cash on Pickup',
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : DateTime.now(),
      completedAt: json['completedAt'] != null ? DateTime.parse(json['completedAt']) : null,
    );
  }
}
