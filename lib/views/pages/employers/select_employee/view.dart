
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:company_apg_2026/core/components/app_image.dart';
import 'package:company_apg_2026/core/components/app_search.dart';
import 'package:company_apg_2026/core/logic/helper_methods.dart';
import 'package:company_apg_2026/core/services/storage_image.dart';
import 'package:company_apg_2026/views/pages/order/add_order/view.dart';

class SelectEmployeeForOrderView extends StatefulWidget {
  const SelectEmployeeForOrderView({super.key});

  @override
  State<SelectEmployeeForOrderView> createState() =>
      _SelectEmployeeForOrderViewState();
}

class _SelectEmployeeForOrderViewState
    extends State<SelectEmployeeForOrderView> {
  final supabase = Supabase.instance.client;

  List<Map<String, dynamic>> employees = [];
  List<Map<String, dynamic>> filteredEmployees = [];

  bool isLoading = true;
  String searchText = '';

  static const Color primary = Color(0xff5A3A22);
  static const Color gold = Color(0xffC49A55);

  @override
  void initState() {
    super.initState();
    loadEmployees();
  }

  Future<void> loadEmployees() async {
    try {
      final result = await supabase
          .from('employees')
          .select('id, name, image, employee_number, phone')
          .order('name');

      final loadedEmployees = await Future.wait(
        (result as List).map((employee) async {
          final employeeData = Map<String, dynamic>.from(employee);

          final imageUrl = await createStorageImageUrl(
            client: supabase,
            value: employeeData['image']?.toString(),
            bucket: 'employees',
          );

          employeeData['image'] = imageUrl;

          return employeeData;
        }),
      );

      if (!mounted) return;

      employees = loadedEmployees;
      filterEmployees(searchText);

      setState(() => isLoading = false);
    } catch (e) {
      if (!mounted) return;

      setState(() => isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('حدث خطأ أثناء تحميل الموظفين: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void filterEmployees(String value) {
    searchText = value.trim();

    final query = searchText.toLowerCase();

    filteredEmployees = employees.where((employee) {
      final name = employee['name']?.toString().toLowerCase() ?? '';
      final number =
          employee['employee_number']?.toString().toLowerCase() ?? '';
      final phone = employee['phone']?.toString().toLowerCase() ?? '';

      return name.contains(query) ||
          number.contains(query) ||
          phone.contains(query);
    }).toList();

    if (mounted) setState(() {});
  }

  void selectEmployee(Map<String, dynamic> employee) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddOrderView(
          employeeId: (employee['id'] as num).toInt(),
          employeeName: employee['name']?.toString() ?? '',
        ),
      ),
    );
  }

  Future<void> callEmployee(Map<String, dynamic> employee) async {
    final phone = employee['phone']?.toString().trim() ?? '';

    if (phone.isEmpty) {
      showMessage('رقم الهاتف غير متوفر');
      return;
    }

    final cleanPhone = phone.replaceAll(RegExp(r'\s+'), '');

    final uri = Uri(
      scheme: 'tel',
      path: cleanPhone,
    );

    if (await canLaunchUrl(uri)) {
      await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
    } else {
      showMessage('تعذر فتح تطبيق الاتصال');
    }
  }

  Widget buildEmployeeCard(Map<String, dynamic> employee) {
    return InkWell(
      borderRadius: BorderRadius.circular(16.r),
      onTap: () => selectEmployee(employee),
      child: Container(
        margin: EdgeInsets.only(bottom: 12.h),
        padding: EdgeInsets.all(15.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: const Color(0xffE7D4B8)),
          boxShadow: [
            BoxShadow(
              color: primary.withOpacity(0.08),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12.r),
              child: AppImage(
                path: employee['image']?.toString() ?? '',
                height: 75.h,
                width: 75.w,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    employee['name']?.toString() ?? '',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: primary,
                    ),
                  ),
                  SizedBox(height: 5.h),
                  Text(
                    'الرقم الوظيفي: ${employee['employee_number'] ?? '-'}',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 13.sp,
                      color: const Color(0xff806044),
                    ),
                  ),
                  SizedBox(height: 5.h),
                  InkWell(
                    onTap: () => callEmployee(employee),
                    borderRadius: BorderRadius.circular(8.r),
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 3.h),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.call_rounded,
                            color: const Color(0xff39734A),
                            size: 23.sp,
                          ),
                          SizedBox(width: 8.w),
                          Text(
                            employee['phone']?.toString() ?? 'غير متوفر',
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 15.sp,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xff39734A),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: 8.w),
            Icon(
              Icons.arrow_forward_ios_rounded,
              color: gold,
              size: 20.sp,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF5F3F0),
      appBar: AppBar(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        centerTitle: true,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
        ),
        title: Text(
          'اختيار الموظف',
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 19.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(15.w),
        child: Column(
          children: [
            AppSearch(
              labelText: 'ابحث بالاسم أو الرقم الوظيفي',
              onChanged: filterEmployees,
            ),
            SizedBox(height: 15.h),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                'عدد الموظفين: ${filteredEmployees.length}',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: primary,
                ),
              ),
            ),
            SizedBox(height: 10.h),
            Expanded(
              child: isLoading
                  ? const Center(
                child: CircularProgressIndicator(color: primary),
              )
                  : filteredEmployees.isEmpty
                  ? Center(
                child: Text(
                  'لا يوجد موظفون مطابقون للبحث',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 15.sp,
                    color: primary,
                  ),
                ),
              )
                  : ListView.builder(
                physics: const BouncingScrollPhysics(),
                itemCount: filteredEmployees.length,
                itemBuilder: (context, index) {
                  return buildEmployeeCard(
                    filteredEmployees[index],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
