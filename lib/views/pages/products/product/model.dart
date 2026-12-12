
class GlassProductModel {
  final String? id;
  final String? name;
  final String? glassType;
  final num? rowsPerPallet;
  final num? bottlesPerPallet;
  final num? palletBalance;

  // الوزن أصبح نصًا لقبول 1255 أو 115/70
  final String? weight;

  final DateTime? createdAt;

  GlassProductModel({
    this.id,
    this.name,
    this.glassType,
    this.rowsPerPallet,
    this.bottlesPerPallet,
    this.palletBalance,
    this.weight,
    this.createdAt,
  });

  static num? _toNum(dynamic value) {
    if (value == null) return null;
    if (value is num) return value;
    return num.tryParse(value.toString());
  }

  static int? _toInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    return int.tryParse(value.toString());
  }

  factory GlassProductModel.fromJson(Map<String, dynamic> json) {
    return GlassProductModel(
      id: json['id']?.toString(),
      name: json['name']?.toString(),
      glassType: json['glass_type']?.toString(),
      rowsPerPallet: _toNum(json['rows_per_pallet']),
      bottlesPerPallet: _toNum(json['bottles_per_pallet']),
      palletBalance: _toNum(json['pallet_balance']),

      // يقبل البيانات القديمة والجديدة
      weight: json['weight']?.toString(),

      createdAt: json['created_at'] == null
          ? null
          : DateTime.tryParse(json['created_at'].toString()),
    );
  }
}
