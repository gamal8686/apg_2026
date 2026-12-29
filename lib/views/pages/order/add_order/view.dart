
import 'package:company_apg_2026/core/components/app_button.dart';
import 'package:company_apg_2026/core/components/app_back.dart';
import 'package:company_apg_2026/core/components/app_input.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AddOrderView extends StatefulWidget {
  const AddOrderView({
    super.key,
    this.employeeId,
    this.employeeName,
  });

  final int? employeeId;
  final String? employeeName;

  @override
  State<AddOrderView> createState() => _AddOrderViewState();
}

class _AddOrderViewState extends State<AddOrderView> {
  final supabase = Supabase.instance.client;

  final fromKey = GlobalKey<FormState>();

  final instructionTitleController = TextEditingController();
  final instructionContentController = TextEditingController();

  List<Map<String, dynamic>> departments = [];
  List<Map<String, dynamic>> shifts = [];

  int? selectedDepartmentId;
  int? selectedShiftId;

  bool isLoadingData = true;
  bool isPublishing = false;

  bool get isEmployeeMessage => widget.employeeId != null;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  @override
  void dispose() {
    instructionTitleController.dispose();
    instructionContentController.dispose();
    super.dispose();
  }

  Future<void> loadData() async {
    try {
      final results = await Future.wait([
        supabase
            .from('departments')
            .select('id, name')
            .order('name'),
        supabase
            .from('shifts')
            .select('id, name')
            .order('id'),
      ]);

      if (!mounted) return;

      setState(() {
        departments = List<Map<String, dynamic>>.from(results[0]);
        shifts = List<Map<String, dynamic>>.from(results[1]);
        isLoadingData = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => isLoadingData = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('حدث خطأ أثناء تحميل الأقسام والورديات: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<Map<String, String>> getSenderDetails() async {
    final user = supabase.auth.currentUser;

    if (user == null) {
      throw Exception('لا يوجد مستخدم مسجل الدخول');
    }

    // أولاً: التحقق من حساب الدكتور.
    final doctorData = await supabase
        .from('doctor')
        .select('name')
        .eq('user_id', user.id)
        .maybeSingle();

    final doctorName = doctorData?['name']?.toString().trim();

    if (doctorName != null && doctorName.isNotEmpty) {
      return {
        'name': doctorName,
        'type': 'doctor',
      };
    }

    // ثانياً: التحقق من حساب الموظف.
    final employeeData = await supabase
        .from('employees')
        .select('name')
        .eq('user_id', user.id)
        .maybeSingle();

    final employeeName = employeeData?['name']?.toString().trim();

    if (employeeName != null && employeeName.isNotEmpty) {
      return {
        'name': employeeName,
        'type': 'employee',
      };
    }

    throw Exception('لم يتم العثور على اسم صاحب الحساب الحالي');
  }

  Future<void> publishOrder() async {
    if (!fromKey.currentState!.validate()) return;

    if (isPublishing) return;

    setState(() => isPublishing = true);

    try {
      final senderDetails = await getSenderDetails();

      final senderName = senderDetails['name']!;
      final senderType = senderDetails['type']!;

      String targetType;
      int? departmentId;
      int? shiftId;
      int? employeeId;

      if (isEmployeeMessage) {
        targetType = 'employee';
        employeeId = widget.employeeId;
      } else if (selectedDepartmentId != null) {
        targetType = 'department';
        departmentId = selectedDepartmentId;
        shiftId = selectedShiftId;
      } else {
        targetType = 'company';
      }

      final data = {
        'title': instructionTitleController.text.trim(),
        'content': instructionContentController.text.trim(),
        'text': senderName,
        'sender_type': senderType,
        'target_type': targetType,
        'department_id': departmentId,
        'shift_id': shiftId,
        'employee_id': employeeId,
      };

      debugPrint('========== PUBLISH ORDER ==========');
      debugPrint('SENDER NAME: $senderName');
      debugPrint('SENDER TYPE: $senderType');
      debugPrint('TARGET TYPE: $targetType');
      debugPrint('EMPLOYEE ID: $employeeId');

      await supabase.from('orders').insert(data);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم نشر التعليمات بنجاح'),
          backgroundColor: Color(0xff39734A),
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      debugPrint('PUBLISH ORDER ERROR: $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('حدث خطأ أثناء نشر التعليمات: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => isPublishing = false);
      }
    }
  }

  Widget buildSectionTitle(String title) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Text(
        title,
        style: const TextStyle(
          fontFamily: 'Cairo',
          fontWeight: FontWeight.bold,
          color: Color(0xff5A3A22),
        ),
      ),
    );
  }

  Widget buildDropdown({
    required String hint,
    required int? value,
    required List<Map<String, dynamic>> items,
    required ValueChanged<int?> onChanged,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(
          color: const Color(0xffC49A55),
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<int>(
          value: value,
          isExpanded: true,
          hint: Text(
            hint,
            style: const TextStyle(
              fontFamily: 'Cairo',
              fontSize: 14,
            ),
          ),
          items: items.map((item) {
            return DropdownMenuItem<int>(
              value: (item['id'] as num).toInt(),
              child: Text(
                item['name']?.toString() ?? '',
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 14,
                ),
              ),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF5F3F0),
      appBar: AppBar(
        backgroundColor: const Color(0xff5A3A22),
        foregroundColor: Colors.white,
        centerTitle: true,
        leading: AppBack(
          pass: 'arrow-left.svg',
          onTap: () => Navigator.pop(context),
        ),
        title: const Text(
          'إضافة تعليمات',
          style: TextStyle(
            fontFamily: 'Cairo',
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: isLoadingData
          ? const Center(
        child: CircularProgressIndicator(
          color: Color(0xff5A3A22),
        ),
      )
          : SingleChildScrollView(
        padding: EdgeInsets.all(16.w),
        child: Form(
          key: fromKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              buildSectionTitle('عنوان التعليمات'),
              AppInput(
                controller: instructionTitleController,
                label: 'اكتب عنوان التعليمات',
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'من فضلك اكتب عنوان التعليمات';
                  }
                  return null;
                },
              ),
              SizedBox(height: 18.h),
              buildSectionTitle('محتوى التعليمات'),
              AppInput(
                controller: instructionContentController,
                label: 'اكتب تفاصيل التعليمات',
                maxLines: 6,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'من فضلك اكتب محتوى التعليمات';
                  }
                  return null;
                },
              ),
              if (!isEmployeeMessage) ...[
                SizedBox(height: 22.h),
                buildSectionTitle('القسم'),
                buildDropdown(
                  hint: 'اختر القسم',
                  value: selectedDepartmentId ?? -1,
                  items: [
                    {
                      'id': -1,
                      'name': 'كل أقسام الشركة',
                    },
                    ...departments,
                  ],
                  onChanged: (value) {
                    setState(() {
                      selectedDepartmentId =
                      value == -1 ? null : value;
                      selectedShiftId = null;
                    });
                  },
                ),
                if (selectedDepartmentId != null) ...[
                  SizedBox(height: 18.h),
                  buildSectionTitle('الوردية'),
                  buildDropdown(
                    hint: 'كل الورديات',
                    value: selectedShiftId,
                    items: shifts,
                    onChanged: (value) {
                      setState(() {
                        selectedShiftId = value;
                      });
                    },
                  ),
                ],
              ],
              if (isEmployeeMessage) ...[
                SizedBox(height: 20.h),
                Container(
                  padding: EdgeInsets.all(14.w),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(
                      color: const Color(0xffC49A55),
                    ),
                  ),
                  child: Text(
                    'التعليمات موجهة إلى: ${widget.employeeName ?? ''}',
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      fontWeight: FontWeight.bold,
                      color: Color(0xff5A3A22),
                    ),
                  ),
                ),
              ],
              SizedBox(height: 18.h),
              Container(
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  color: const Color(0xffC49A55)
                      .withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: Color(0xff5A3A22),
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'ستنتهي صلاحية التعليمات تلقائياً بعد 7 أيام.',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 24.h),
              AppButton(
                width: 390.w,
                text: isPublishing
                    ? 'جاري النشر...'
                    : 'نشر التعليمات',
                onPressed: isPublishing ? () {} : publishOrder,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
