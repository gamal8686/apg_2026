class Shift {
  final int id;
  final String name;
  final String? text;

  Shift({required this.id, required this.name, this.text});

  factory Shift.fromJson(Map<String, dynamic> json) {
    return Shift(
      id: json['id'],
      name: json['name'],
      text: json['text'],
    );
  }
}
class OrderModel {
  final int id;
  final int shiftId;
  final String title;
  final String text;
  final DateTime? createdAt;

  OrderModel({
    required this.id,
    required this.shiftId,
    required this.title,
    required this.text,
    this.createdAt,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id']??0,
      shiftId: json['shift_id']??0,
      title: json['title'] ?? '',
      text: json['text'] ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
    );
  }


}