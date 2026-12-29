
class DepartmentModel {
  final int id;
  final String name;

  DepartmentModel({required this.id, required this.name});

  factory DepartmentModel.fromJson(Map<String, dynamic> json) {
    return DepartmentModel(
      id: json['id'],
      name: json['name'],
    );
  }
}

class EmployeeModel {
  final int id;
  final String employeeNumber;
  final String name;
  final String phone;
  final String image;
  final String jobTitle;
  final String department;
  final String email;
  final String userId;

  EmployeeModel({
    required this.id,
    required this.employeeNumber,
    required this.name,
    required this.phone,
    required this.image,
    required this.jobTitle,
    required this.department,
    required this.email,
    required this.userId,
  });

  EmployeeModel copyWith({String? image}) {
    return EmployeeModel(
      id: id,
      employeeNumber: employeeNumber,
      name: name,
      phone: phone,
      image: image ?? this.image,
      jobTitle: jobTitle,
      department: department,
      email: email,
      userId: userId,
    );
  }

  factory EmployeeModel.fromJson(Map<String, dynamic> json) {
    return EmployeeModel(
      id: json['id'] ?? 0,
      employeeNumber: json['employee_number']?.toString() ?? '',
      name: json['name'] ?? '',
      phone: json['phone'] ?? '',
      image: json['image'] ?? '',
      jobTitle: json['job_title'] ?? '',
      email: json['email'] ?? '',
      department: json['departments']?['name'] ?? '',
      userId: json['user_id'] ?? '',
    );
  }
}
