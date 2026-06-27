class GlassProductModel {
  final String id;
  final String name;
  final String glassType;
  final num rowsPerPallet;
  final num bottlesPerPallet;
  final num weight;
  final DateTime createdAt;

  GlassProductModel({
    required this.id,
    required this.name,
    required this.glassType,
    required this.rowsPerPallet,
    required this.bottlesPerPallet,
    required this.weight,
    required this.createdAt,
  });

  factory GlassProductModel.fromJson(Map<String, dynamic> json) {
    return GlassProductModel(
      id: json['id'],
      name: json['name'],
      glassType: json['glass_type'],
      rowsPerPallet: json['rows_per_pallet']??0,
      bottlesPerPallet: json['bottles_per_pallet']??0,
      weight: json['weight'] ??0,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }
}
