class CarModel {
  final int id;
  final String companyName;
  final DateTime deliveryDate;
  final int palletCount;
  final int quantityMl;
  final String address;
  final String deliveryTime;
  final String notes;
  final int orderNumber;

  CarModel({
    required this.id,
    required this.companyName,
    required this.deliveryDate,
    required this.palletCount,
    required this.quantityMl,
    required this.address,
    required this.deliveryTime,
    required this.notes,
    required this.orderNumber,
  });

  factory CarModel.fromJson(Map<String, dynamic> json) {
    return CarModel(
      id: json['id'],
      companyName: json['company_name'],
      deliveryDate: DateTime.parse(json['delivery_date']),
      palletCount: json['pallet_count'],
      quantityMl: json['quantity_ml'],
      address: json['address'],
      deliveryTime: json['delivery_time'],
      notes: json['notes'] ?? '',
      orderNumber: json['order_number'],
    );
  }


}