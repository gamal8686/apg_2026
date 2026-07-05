class CarModel {
  final int id;
  final String companyName;

  final num palletCount;
  final String quantityMl;
  final String address;

  final String notes;

  final DateTime createdAt;
  final int orderNumber;

  CarModel({
    required this.id,
    required this.companyName,

    required this.palletCount,
    required this.quantityMl,
    required this.address,

    required this.notes,

    required this.createdAt, required this.orderNumber,
  });

  factory CarModel.fromJson(Map<String, dynamic> json) {
    return CarModel(
      id: json['id'] ?? 0,
      companyName: json['company_name'] ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      palletCount: json['pallet_count'] ?? 0,
      quantityMl: json['quantity_ml'] ?? '',
      address: json['address'] ?? '',
      orderNumber: json['order_number'] ?? 0,

      notes: json['notes'] ?? '',
    );
  }
}
