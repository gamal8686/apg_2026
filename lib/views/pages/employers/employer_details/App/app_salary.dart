
import 'package:expansion_tile_card/expansion_tile_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AppSalary extends StatelessWidget {
  final GlobalKey<State<StatefulWidget>> salaryKey;
  final List<Map<String, dynamic>> salary;
  final List<Map<String, dynamic>> salaryItems;

  // التصنيفات القادمة من Supabase
  final Map<String, String> salaryItemTypes;

  const AppSalary({
    super.key,
    required this.salaryKey,
    required this.salary,
    this.salaryItems = const [],
    this.salaryItemTypes = const {},
  });

  static const Color textColor = Color(0xff292D32);
  static const Color green = Color(0xff39734A);
  static const Color red = Color(0xffC14D45);
  static const Color gold = Color(0xffC49A55);

  double _toAmount(dynamic amount) {
    if (amount == null) return 0;
    return double.tryParse(amount.toString()) ?? 0;
  }

  String _formatAmount(dynamic amount) {
    final value = _toAmount(amount);

    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }

    return value.toStringAsFixed(2);
  }

  Color _itemColor(String type) {
    switch (type.toLowerCase().trim()) {
      case 'addition':
        return green;
      case 'deduction':
        return red;
      default:
        return gold;
    }
  }

  String _itemSign(String type) {
    switch (type.toLowerCase().trim()) {
      case 'addition':
        return '+';
      case 'deduction':
        return '-';
      default:
        return '';
    }
  }

  Widget _salaryRow({
    required String title,
    required dynamic amount,
    required Color color,
    String sign = '',
    bool isMainSalary = false,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: 11.h),
      child: Row(
        children: [
          Icon(
            sign == '+'
                ? Icons.add_circle_outline_rounded
                : sign == '-'
                ? Icons.remove_circle_outline_rounded
                : Icons.circle_outlined,
            size: isMainSalary ? 19.sp : 17.sp,
            color: color,
          ),
          SizedBox(width: 7.w),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontWeight:
                isMainSalary ? FontWeight.w800 : FontWeight.w500,
                fontSize: isMainSalary ? 14.sp : 13.sp,
                fontFamily: 'Cairo',
                color: textColor,
              ),
            ),
          ),
          Text(
            '${_formatAmount(amount)} جنيه ${sign == '' ? '' : sign}',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: isMainSalary ? 15.sp : 13.sp,
              fontFamily: 'Cairo',
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String title) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h, top: 5.h),
      child: Text(
        title,
        style: TextStyle(
          fontFamily: 'Cairo',
          fontSize: 13.sp,
          fontWeight: FontWeight.w900,
          color: Theme.of(context).primaryColor,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final salaryData = salary.isNotEmpty ? salary.first : null;

    final itemsData = salaryItems.isNotEmpty
        ? salaryItems.first
        : <String, dynamic>{};


    // الراتب الأساسي من جدول salary_items
    final double basicSalary =
    _toAmount(itemsData['الراتب الأساسي']);

    const excludedColumns = {
      'id',
      'employee_id',
      'employee_name',
      'الراتب الأساسي',
    };

    // استخراج البنود من تصنيفات Supabase
    final dynamicItems = salaryItemTypes.entries.where((entry) {
      if (excludedColumns.contains(entry.key)) return false;
      return itemsData.containsKey(entry.key);
    }).toList();

    // فصل الإضافات والخصومات والبنود المحايدة
    final additions = dynamicItems
        .where((entry) => entry.value.toLowerCase().trim() == 'addition')
        .toList();

    final deductions = dynamicItems
        .where((entry) => entry.value.toLowerCase().trim() == 'deduction')
        .toList();

    final neutralItems = dynamicItems
        .where((entry) {
      final type = entry.value.toLowerCase().trim();
      return type != 'addition' && type != 'deduction';
    })
        .toList();

    // حساب إجمالي الإضافات
    final double totalAdditions = additions.fold(
      0,
          (total, entry) =>
      total + _toAmount(itemsData[entry.key]).abs(),
    );

    // حساب إجمالي الخصومات
    final double totalDeductions = deductions.fold(
      0,
          (total, entry) =>
      total + _toAmount(itemsData[entry.key]).abs(),
    );

    // صافي الراتب
    final double netSalary =
        basicSalary + totalAdditions - totalDeductions;

    return ExpansionTileCard(
      key: salaryKey,
      onExpansionChanged: (isExpanded) {
        if (isExpanded) {
          Future.delayed(
            const Duration(milliseconds: 300),
                () {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                final ctx = salaryKey.currentContext;

                if (ctx != null) {
                  Scrollable.ensureVisible(
                    ctx,
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.easeInOut,
                  );
                }
              });
            },
          );
        }
      },
      baseColor: Colors.grey[200]!,
      expandedColor: Colors.white,
      title: Text(
        'تفاصيل الراتب',
        style: TextStyle(
          fontWeight: FontWeight.bold,
          fontFamily: 'Cairo',
          color: textColor,
        ),
      ),
      children: [
        Padding(
          padding: EdgeInsets.all(12.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // أولاً: الراتب الأساسي
              _salaryRow(
                title: 'الراتب الأساسي',
                amount: basicSalary,
                color: Theme.of(context).primaryColor,
                isMainSalary: true,
              ),

              SizedBox(height: 12.h),

              // ثانياً: الإضافات
              if (additions.isNotEmpty) ...[
                _sectionTitle(context, 'الإضافات'),

                ...additions.map((entry) {
                  return _salaryRow(
                    title: entry.key,
                    amount: itemsData[entry.key] ?? 0,
                    color: green,
                    sign: '+',
                  );
                }),
              ],

              // ثالثاً: الخصومات
              if (deductions.isNotEmpty) ...[
                SizedBox(height: 5.h),
                _sectionTitle(context, 'الخصومات'),

                ...deductions.map((entry) {
                  return _salaryRow(
                    title: entry.key,
                    amount: itemsData[entry.key] ?? 0,
                    color: red,
                    sign: '-',
                  );
                }),
              ],

              // البنود المحايدة تظهر دون التأثير على الصافي
              if (neutralItems.isNotEmpty) ...[
                SizedBox(height: 5.h),
                _sectionTitle(context, 'بنود أخرى'),

                ...neutralItems.map((entry) {
                  return _salaryRow(
                    title: entry.key,
                    amount: itemsData[entry.key] ?? 0,
                    color: gold,
                  );
                }),
              ],

              SizedBox(height: 7.h),

              // الخط الفاصل
              Divider(
                thickness: 1.5,
                color: Colors.grey.shade400,
                height: 20.h,
              ),

              // أخيراً: صافي الراتب
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(
                  horizontal: 13.w,
                  vertical: 13.h,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xffF1F6F1),
                  borderRadius: BorderRadius.circular(13.r),
                  border: Border.all(
                    color: green.withOpacity(0.25),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'صافي الراتب',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w900,
                          color: green,
                        ),
                      ),
                    ),
                    Text(
                      '${_formatAmount(netSalary)} جنيه',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 17.sp,
                        fontWeight: FontWeight.w900,
                        color: green,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
