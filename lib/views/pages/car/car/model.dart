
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
