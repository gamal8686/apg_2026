
class DetailsCarModel {
  final int id;
  final int carId;
  final String productName;
  final int quantity;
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

  int get totalBottles => quantity * bottlesPerPackage;

  factory DetailsCarModel.fromJson(Map<String, dynamic> json) {
    return DetailsCarModel(
      id: json['id'] ?? 0,
      carId: json['car_id'] ?? 0,
      productName: json['product_name'] ?? '',
      quantity: json['quantity'] ?? 0,
      qualityMl: (json['quality_ml'] as num?)?.toDouble() ?? 0,
      bottlesPerPackage: json['bottles_per_package'] ?? 0,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'])
          : null,
    );
  }
}
