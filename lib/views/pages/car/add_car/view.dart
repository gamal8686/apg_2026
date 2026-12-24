
import 'package:company_apg_2026/core/components/app_button.dart';
import 'package:company_apg_2026/core/components/app_back.dart';
import 'package:company_apg_2026/core/components/app_input.dart';
import 'package:company_apg_2026/core/components/app_validator.dart';
import 'package:company_apg_2026/core/logic/helper_methods.dart';
import 'package:company_apg_2026/views/pages/car/add_car/cubit.dart';
import 'package:company_apg_2026/views/pages/car/add_car/state.dart';
import 'package:company_apg_2026/views/pages/home_page/view.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AddCarView extends StatelessWidget {
  const AddCarView({super.key});

  static const Color primary = Color(0xff5A3A22);
  static const Color gold = Color(0xffC49A55);
  static const Color background = Color(0xffF5F3F0);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      lazy: false,
      create: (context) => AddCarCubit(),
      child: Builder(
        builder: (context) {
          final cubit = context.read<AddCarCubit>();

          return Scaffold(
            backgroundColor: background,
            appBar: AppBar(
              backgroundColor: background,
              elevation: 0,
              centerTitle: true,
              leading: Padding(
                padding: const EdgeInsets.all(15),
                child: AppBack(
                  pass: 'arrow-left.svg',
                  onTap: () {
                    goTo(HomePage(initialIndex: 2));
                  },
                ),
              ),
              title: Text(
                'إضافة شحنة جديدة',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 19.sp,
                  fontWeight: FontWeight.bold,
                  color: primary,
                ),
              ),
            ),
            body: BlocBuilder<AddCarCubit, AddCarState>(
              builder: (context, state) {
                return SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 12.h,
                  ),
                  child: Form(
                    key: cubit.formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(20.w),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                Color(0xff5A3A22),
                                Color(0xff806044),
                              ],
                              begin: Alignment.topRight,
                              end: Alignment.bottomLeft,
                            ),
                            borderRadius: BorderRadius.circular(20.r),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                  CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'بيانات الشحنة',
                                      style: TextStyle(
                                        fontFamily: 'Cairo',
                                        fontSize: 20.sp,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                    SizedBox(height: 6.h),
                                    Text(
                                      'أدخل بيانات الشحنة والأصناف الموجودة بها',
                                      style: TextStyle(
                                        fontFamily: 'Cairo',
                                        fontSize: 12.sp,
                                        color: Colors.white70,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                Icons.local_shipping_rounded,
                                color: Colors.white,
                                size: 40.sp,
                              ),
                            ],
                          ),
                        ),

                        SizedBox(height: 22.h),

                        _sectionTitle(
                          'المعلومات الأساسية',
                          Icons.inventory_2_outlined,
                        ),

                        SizedBox(height: 14.h),

                        _label('رقم الشحنة'),

                        AppInput(
                          isKeyboardType: true,
                          controller: cubit.orderNumberController,
                          label: 'أدخل رقم الشحنة',
                          validator: InputValidator.tenWords,
                        ),

                        SizedBox(height: 16.h),

                        _label('اسم الشركة'),

                        InkWell(
                          borderRadius: BorderRadius.circular(13.r),
                          onTap: () async {
                            final selectedCompany =
                            await showModalBottomSheet<String>(
                              context: context,
                              isScrollControlled: true,
                              backgroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(20.r),
                                ),
                              ),
                              builder: (sheetContext) {
                                return SafeArea(
                                  child: Padding(
                                    padding: EdgeInsets.all(16.w),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          'اختر الشركة',
                                          style: TextStyle(
                                            fontFamily: 'Cairo',
                                            fontSize: 18.sp,
                                            fontWeight: FontWeight.bold,
                                            color: primary,
                                          ),
                                        ),
                                        SizedBox(height: 12.h),
                                        if (cubit.companies.isEmpty)
                                          Padding(
                                            padding: EdgeInsets.all(20.h),
                                            child: const Text(
                                              'لا توجد شركات مسجلة',
                                              style: TextStyle(
                                                fontFamily: 'Cairo',
                                              ),
                                            ),
                                          )
                                        else
                                          Flexible(
                                            child: ListView.separated(
                                              shrinkWrap: true,
                                              itemCount:
                                              cubit.companies.length,
                                              separatorBuilder: (_, __) =>
                                                  Divider(
                                                    color: Colors.grey.shade200,
                                                  ),
                                              itemBuilder: (context, index) {
                                                final company =
                                                cubit.companies[index];

                                                return ListTile(
                                                  leading: const Icon(
                                                    Icons.business_outlined,
                                                    color: gold,
                                                  ),
                                                  title: Text(
                                                    company.companyName,
                                                    style: const TextStyle(
                                                      fontFamily: 'Cairo',
                                                      color: primary,
                                                    ),
                                                  ),
                                                  onTap: () {
                                                    Navigator.pop(
                                                      sheetContext,
                                                      company.companyName,
                                                    );
                                                  },
                                                );
                                              },
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            );

                            if (selectedCompany != null) {
                              final company = cubit.companies.firstWhere(
                                    (e) => e.companyName == selectedCompany,
                              );

                              cubit.selectCompany(company);
                            }
                          },
                          child: Container(
                            width: double.infinity,
                            padding: EdgeInsets.symmetric(
                              horizontal: 13.w,
                              vertical: 15.h,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(13.r),
                              border: Border.all(
                                color: Colors.grey.shade300,
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    cubit.selectedCompany?.companyName ??
                                        'اختر الشركة',
                                    style: TextStyle(
                                      fontFamily: 'Cairo',
                                      fontSize: 14.sp,
                                      color: cubit.selectedCompany == null
                                          ? Colors.grey
                                          : primary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                const Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  color: primary,
                                ),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(height: 14.h),

                        _label('أو اكتب اسم شركة جديدة'),

                        TextFormField(
                          controller: cubit.companyNameController,
                          textDirection: TextDirection.rtl,
                          keyboardType: TextInputType.text,
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 14.sp,
                            color: primary,
                          ),
                          decoration: InputDecoration(
                            hintText: 'اكتب اسم الشركة إذا لم تكن موجودة بالقائمة',
                            hintStyle: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 12.sp,
                              color: Colors.grey.shade400,
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 13.w,
                              vertical: 15.h,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(13.r),
                              borderSide: BorderSide(
                                color: Colors.grey.shade300,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(13.r),
                              borderSide: BorderSide(
                                color: Colors.grey.shade300,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(13.r),
                              borderSide: const BorderSide(
                                color: gold,
                                width: 1.4,
                              ),
                            ),
                            prefixIcon: const Icon(
                              Icons.business_outlined,
                              color: gold,
                            ),
                          ),
                        ),

                        SizedBox(height: 22.h),


                        // Items section
                        _sectionTitle(
                          'أصناف الحمولة',
                          Icons.category_outlined,
                        ),

                        SizedBox(height: 8.h),

                        Text(
                          'أضف جميع الأصناف الموجودة داخل الشحنة',
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 12.sp,
                            color: Colors.grey.shade600,
                          ),
                        ),

                        SizedBox(height: 14.h),

                        ...List.generate(cubit.items.length, (index) {
                          final item = cubit.items[index];

                          return Container(
                            key: ValueKey(item),
                            margin: EdgeInsets.only(bottom: 14.h),
                            padding: EdgeInsets.all(14.w),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16.r),
                              border: Border.all(
                                color: Colors.grey.shade200,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.03),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: EdgeInsets.all(9.w),
                                      decoration: BoxDecoration(
                                        color: gold.withValues(alpha: 0.15),
                                        borderRadius:
                                        BorderRadius.circular(10.r),
                                      ),
                                      child: const Icon(
                                        Icons.inventory_2_outlined,
                                        color: primary,
                                      ),
                                    ),
                                    SizedBox(width: 10.w),
                                    Expanded(
                                      child: Text(
                                        'الصنف رقم ${index + 1}',
                                        style: TextStyle(
                                          fontFamily: 'Cairo',
                                          fontSize: 15.sp,
                                          fontWeight: FontWeight.bold,
                                          color: primary,
                                        ),
                                      ),
                                    ),
                                    if (cubit.items.length > 1)
                                      IconButton(
                                        onPressed: () {
                                          cubit.removeItem(index);
                                        },
                                        icon: const Icon(
                                          Icons.delete_outline,
                                          color: Colors.red,
                                        ),
                                      ),
                                  ],
                                ),

                                SizedBox(height: 14.h),

                                _label('اسم الصنف'),

                                InkWell(
                                  onTap: () async {
                                    final selectedProduct =
                                    await showModalBottomSheet<String>(
                                      context: context,
                                      isScrollControlled: true,
                                      backgroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.vertical(
                                          top: Radius.circular(20.r),
                                        ),
                                      ),
                                      builder: (sheetContext) {
                                        return SafeArea(
                                          child: Padding(
                                            padding: EdgeInsets.all(16.w),
                                            child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Text(
                                                  'اختر الصنف',
                                                  style: TextStyle(
                                                    fontFamily: 'Cairo',
                                                    fontSize: 18.sp,
                                                    fontWeight: FontWeight.bold,
                                                    color: primary,
                                                  ),
                                                ),
                                                SizedBox(height: 12.h),
                                                if (cubit.products.isEmpty)
                                                  Padding(
                                                    padding:
                                                    EdgeInsets.all(20.h),
                                                    child: const Text(
                                                      'لا توجد أصناف مسجلة في المخزن',
                                                      style: TextStyle(
                                                        fontFamily: 'Cairo',
                                                      ),
                                                    ),
                                                  )
                                                else
                                                  Flexible(
                                                    child: ListView.separated(
                                                      shrinkWrap: true,
                                                      itemCount:
                                                      cubit.products.length,
                                                      separatorBuilder:
                                                          (_, __) => Divider(
                                                        color: Colors
                                                            .grey.shade200,
                                                      ),
                                                      itemBuilder:
                                                          (context,
                                                          productIndex) {
                                                        final product = cubit
                                                            .products[
                                                        productIndex];

                                                        return ListTile(
                                                          leading: const Icon(
                                                            Icons
                                                                .inventory_2_outlined,
                                                            color: gold,
                                                          ),
                                                          title: Text(
                                                            product,
                                                            style:
                                                            const TextStyle(
                                                              fontFamily:
                                                              'Cairo',
                                                              color: primary,
                                                            ),
                                                          ),
                                                          onTap: () {
                                                            Navigator.pop(
                                                              sheetContext,
                                                              product,
                                                            );
                                                          },
                                                        );
                                                      },
                                                    ),
                                                  ),
                                              ],
                                            ),
                                          ),
                                        );
                                      },
                                    );

                                    if (selectedProduct != null) {
                                      item.nameController.text =
                                          selectedProduct;

                                      item.bottlesController.clear();

                                      cubit.refreshItems();

                                      await _loadBottlesPerPallet(
                                        context,
                                        item,
                                        selectedProduct,
                                        cubit,
                                      );
                                    }
                                  },
                                  child: Container(
                                    width: double.infinity,
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 13.w,
                                      vertical: 14.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xffFAFAFA),
                                      borderRadius:
                                      BorderRadius.circular(11.r),
                                      border: Border.all(
                                        color: Colors.grey.shade300,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            item.nameController.text.isEmpty
                                                ? 'اختر الصنف من أصناف المخزن'
                                                : item.nameController.text,
                                            style: TextStyle(
                                              fontFamily: 'Cairo',
                                              fontSize: 14.sp,
                                              color: item.nameController
                                                  .text.isEmpty
                                                  ? Colors.grey.shade400
                                                  : primary,
                                            ),
                                          ),
                                        ),
                                        const Icon(
                                          Icons.keyboard_arrow_down_rounded,
                                          color: primary,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),

                                SizedBox(height: 13.h),

                                _label('عدد البالتات الكاملة'),

                                _itemInput(
                                  controller: item.quantityController,
                                  hint: 'أدخل عدد البالتات الكاملة',
                                  keyboardType: TextInputType.number,
                                  onChanged: (_) {
                                    cubit.refreshItems();
                                  },
                                ),

                                SizedBox(height: 13.h),

                                _label('حجم العبوة بالمللي'),

                                _itemInput(
                                  controller: item.qualityController,
                                  hint: 'مثال: 100',
                                  keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                                  onChanged: (_) {
                                    cubit.refreshItems();
                                  },
                                ),

                                SizedBox(height: 13.h),

                                _label('عدد الزجاجات بالبالتة'),

                                _itemInput(
                                  controller: item.bottlesController,
                                  hint: 'يتم جلب العدد تلقائيًا من المخزن',
                                  keyboardType: TextInputType.number,
                                  readOnly: true,
                                  onChanged: (_) {},
                                ),

                                SizedBox(height: 13.h),

                                _label('عدد الزجاجات المفردة'),

                                _itemInput(
                                  controller: item.looseBottlesController,
                                  hint: 'أدخل عدد الزجاجات الأقل من بالتة',
                                  keyboardType: TextInputType.number,
                                  onChanged: (_) {
                                    cubit.refreshItems();
                                  },
                                ),

                                SizedBox(height: 12.h),

                                // Total bottles for item
                                Container(
                                  width: double.infinity,
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 12.w,
                                    vertical: 11.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xffF5F3F0),
                                    borderRadius:
                                    BorderRadius.circular(10.r),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.calculate_outlined,
                                        color: primary,
                                      ),
                                      SizedBox(width: 8.w),
                                      const Expanded(
                                        child: Text(
                                          'إجمالي زجاجات الصنف',
                                          style: TextStyle(
                                            fontFamily: 'Cairo',
                                            fontWeight: FontWeight.w600,
                                            color: primary,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        _formatNumber(
                                          _itemTotalBottles(item),
                                        ),
                                        style: TextStyle(
                                          fontSize: 17.sp,
                                          fontWeight: FontWeight.bold,
                                          color: primary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),

                        // Add item button
                        InkWell(
                          onTap: cubit.addItem,
                          borderRadius: BorderRadius.circular(13.r),
                          child: Container(
                            width: double.infinity,
                            padding: EdgeInsets.symmetric(vertical: 15.h),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(13.r),
                              border: Border.all(
                                color: gold,
                                width: 1.2,
                              ),
                            ),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.add_circle_outline,
                                  color: primary,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'إضافة صنف جديد',
                                  style: TextStyle(
                                    fontFamily: 'Cairo',
                                    fontWeight: FontWeight.bold,
                                    color: primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        SizedBox(height: 16.h),

                        _totalCard(
                          title: 'إجمالي عدد البالتات',
                          value: _totalPallets(cubit.items),
                          icon: Icons.inventory_2_outlined,
                        ),

                        SizedBox(height: 10.h),

                        _totalCard(
                          title: 'إجمالي عدد الزجاجات',
                          value: _totalBottles(cubit.items),
                          icon: Icons.water_drop_outlined,
                          isPrimary: true,
                        ),

                        SizedBox(height: 24.h),

                        // Address
                        _sectionTitle(
                          'بيانات التوصيل',
                          Icons.location_on_outlined,
                        ),

                        SizedBox(height: 14.h),

                        _label('العنوان'),

                        AppInput(
                          label: 'أدخل عنوان الشركة',
                          controller: cubit.addressController,
                          validator: InputValidator.thirtyWords,
                        ),

                        SizedBox(height: 22.h),

                        // Notes
                        _sectionTitle(
                          'الوصف والملاحظات',
                          Icons.description_outlined,
                        ),

                        SizedBox(height: 14.h),

                        AppInput(
                          maxLines: 5,
                          label: 'اكتب وصف الشحنة والملاحظات',
                          controller: cubit.notesController,
                          validator: null,
                        ),

                        SizedBox(height: 28.h),

                        // Save
                        AppButton(
                          width: 390.w,
                          text: 'حفظ الشحنة',
                          onPressed: () {
                            cubit.sendData();
                          },
                        ),

                        SizedBox(height: 25.h),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  // Fetch bottles per pallet from Supabase
  static Future<void> _loadBottlesPerPallet(
      BuildContext context,
      CarItemControllers item,
      String productName,
      AddCarCubit cubit,
      ) async {
    try {
      final result = await Supabase.instance.client
          .from('glass_products')
          .select('bottles_per_pallet')
          .eq('name', productName)
          .single();

      final bottles =
      (result['bottles_per_pallet'] ?? 0).toString();

      item.bottlesController.text = bottles;
      item.bottlesPerPalletController.text = bottles;

      cubit.refreshItems();
    } catch (e) {
      item.bottlesController.clear();
      item.bottlesPerPalletController.clear();

      cubit.refreshItems();

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'تعذر جلب عدد الزجاجات بالبالتة من المخزن',
              style: TextStyle(fontFamily: 'Cairo'),
            ),
          ),
        );
      }
    }
  }

  static int _itemTotalBottles(CarItemControllers item) {
    final pallets = int.tryParse(item.quantityController.text) ?? 0;
    final bottlesPerPallet =
        int.tryParse(item.bottlesController.text) ?? 0;
    final looseBottles =
        int.tryParse(item.looseBottlesController.text) ?? 0;

    return (pallets * bottlesPerPallet) + looseBottles;
  }

  static int _totalPallets(List<CarItemControllers> items) {
    return items.fold<int>(
      0,
          (total, item) =>
      total + (int.tryParse(item.quantityController.text) ?? 0),
    );
  }

  static int _totalBottles(List<CarItemControllers> items) {
    return items.fold<int>(
      0,
          (total, item) => total + _itemTotalBottles(item),
    );
  }

  static String _formatNumber(num value) {
    if (value == value.toInt()) {
      return value.toInt().toString();
    }
    return value.toString();
  }

  static Widget _totalCard({
    required String title,
    required num value,
    required IconData icon,
    bool isPrimary = false,
  }) {
    final color = isPrimary ? const Color(0xff39734A) : primary;

    final cardColor = isPrimary
        ? const Color(0xffE9F1E9)
        : const Color(0xffF5F3F0);

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Row(
        children: [
          Icon(icon, color: color),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
          Text(
            _formatNumber(value),
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  static Widget _sectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(9.w),
          decoration: BoxDecoration(
            color: gold.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(11.r),
          ),
          child: Icon(
            icon,
            color: primary,
            size: 21.sp,
          ),
        ),
        SizedBox(width: 10.w),
        Text(
          title,
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
            color: primary,
          ),
        ),
      ],
    );
  }

  static Widget _label(String title) {
    return Padding(
      padding: EdgeInsets.only(bottom: 7.h),
      child: Text(
        title,
        style: TextStyle(
          fontFamily: 'Cairo',
          fontSize: 14.sp,
          fontWeight: FontWeight.w600,
          color: Colors.black87,
        ),
      ),
    );
  }

  static Widget _itemInput({
    required TextEditingController controller,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
    required ValueChanged<String> onChanged,
    bool readOnly = false,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      readOnly: readOnly,
      onChanged: onChanged,
      style: TextStyle(
        fontFamily: 'Cairo',
        fontSize: 14,
        color: readOnly ? Colors.grey.shade700 : Colors.black87,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
          fontFamily: 'Cairo',
          fontSize: 12.sp,
          color: Colors.grey.shade400,
        ),
        filled: true,
        fillColor:
        readOnly ? const Color(0xffF0EEE9) : const Color(0xffFAFAFA),
        contentPadding: EdgeInsets.symmetric(
          horizontal: 13.w,
          vertical: 13.h,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(11.r),
          borderSide: BorderSide(
            color: Colors.grey.shade300,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(11.r),
          borderSide: BorderSide(
            color: Colors.grey.shade300,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(11.r),
          borderSide: const BorderSide(
            color: gold,
            width: 1.4,
          ),
        ),
      ),
    );
  }
}
