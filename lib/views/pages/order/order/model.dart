
class OrderModel {
  final int id;
  final int? shiftId;
  final int? departmentId;
  final int? employeeId;
  final String targetType;
  final String senderType;
  final String title;
  final String text;
  final String? content;
  final DateTime? createdAt;
  final DateTime? expiresAt;

  OrderModel({
    required this.id,
    this.shiftId,
    this.departmentId,
    this.employeeId,
    required this.targetType,
    this.senderType = '',
    required this.title,
    required this.text,
    this.content,
    this.createdAt,
    this.expiresAt,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      shiftId: (json['shift_id'] as num?)?.toInt(),
      departmentId: (json['department_id'] as num?)?.toInt(),
      employeeId: (json['employee_id'] as num?)?.toInt(),
      targetType: json['target_type']?.toString() ?? 'shift',
      senderType: json['sender_type']?.toString().trim().toLowerCase() ?? '',
      title: json['title']?.toString() ?? '',
      text: json['text']?.toString() ?? '',
      content: json['content']?.toString(),
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
      expiresAt: json['expires_at'] != null
          ? DateTime.tryParse(json['expires_at'].toString())
          : null,
    );
  }

  // التعليمات القديمة كان محتواها محفوظًا في title.
  String get displayContent {
    if (content != null && content!.trim().isNotEmpty) {
      return content!.trim();
    }

    return title;
  }

  // التعليمات القديمة لم يكن لها عنوان مستقل.
  String get displayTitle {
    if (content != null && content!.trim().isNotEmpty) {
      return title;
    }

    return 'تعليمات العمل';
  }

  String get senderName => text.trim();
}
