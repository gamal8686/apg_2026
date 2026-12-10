
class CarModel {
  final int id;
  final String companyName;
  final num palletCount;
  final String quantityMl;
  final String address;
  final String notes;
  final DateTime createdAt;
  final int orderNumber;
  final String status;

  CarModel({
    required this.id,
    required this.companyName,
    required this.palletCount,
    required this.quantityMl,
    required this.address,
    required this.notes,
    required this.createdAt,
    required this.orderNumber,
    required this.status,
  });

  bool get isLoaded => status == 'loaded';

  factory CarModel.fromJson(Map<String, dynamic> json) {
    return CarModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      companyName: json['company_name'] ?? '',
      palletCount: (json['pallet_count'] as num?) ?? 0,
      quantityMl: json['quantity_ml']?.toString() ?? '',
      address: json['address'] ?? '',
      notes: json['notes'] ?? '',
      orderNumber: (json['order_number'] as num?)?.toInt() ?? 0,
      status: json['status']?.toString() ?? 'waiting',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'].toString())
          : DateTime.now(),
    );
  }
}

// موديل أصناف السيارة
class DetailsCarModel {
  final int id;
  final int carId;
  final String productName;
  final num quantity;
  final double qualityMl;
  final int bottlesPerPackage;
  final DateTime? createdAt;

  DetailsCarModel({
    required this.id,
    required this.carId,
    required this.productName,
    required this.quantity,
    required this.qualityMl,
    required this.bottlesPerPackage,
    this.createdAt,
  });

  // إجمالي الزجاجات الفعلي المحسوب من كمية البالتات
  int get totalBottles =>
      (quantity * bottlesPerPackage).round();

  factory DetailsCarModel.fromJson(Map<String, dynamic> json) {
    return DetailsCarModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      carId: (json['car_id'] as num?)?.toInt() ?? 0,
      productName: json['product_name']?.toString() ?? '',
      quantity: (json['quantity'] as num?) ?? 0,
      qualityMl: (json['quality_ml'] as num?)?.toDouble() ?? 0,
      bottlesPerPackage:
      (json['bottles_per_package'] as num?)?.toInt() ?? 0,
      createdAt: json['created_at'] == null
          ? null
          : DateTime.tryParse(json['created_at'].toString()),
    );
  }
}
