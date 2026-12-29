
import 'package:company_apg_2026/core/components/app_button.dart';
import 'package:company_apg_2026/views/pages/products/add_products/cubit.dart';
import 'package:company_apg_2026/views/pages/products/add_products/state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/components/app_back.dart';
import '../../../../../core/components/app_container_par.dart';
import '../../../../../core/components/app_input.dart';

class AddProductView extends StatefulWidget {
  const AddProductView({super.key});

  @override
  State<AddProductView> createState() => _AddProductViewState();
}

class _AddProductViewState extends State<AddProductView> {
  Widget fieldTitle(String title, BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 5.h),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 17.sp,
          fontWeight: FontWeight.w600,
          fontFamily: 'Cairo',
          color: Theme.of(context).primaryColor,
        ),
      ),
    );
  }

  Widget numberField({
    required String title,
    required String hint,
    required TextEditingController controller,
    required BuildContext context,
    bool requiredField = true,
    bool isKeyboardType = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        fieldTitle(title, context),
        AppInput(
          controller: controller,
          isKeyboardType: isKeyboardType,
          label: hint,
          validator: requiredField
              ? (value) {
            if (value == null || value.trim().isEmpty) {
              return 'هذا الحقل مطلوب';
            }
            if (value.trim().isEmpty) {
              return 'هذا الحقل مطلوب';
            }
            return null;
          }
              : null,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AddProductsCubit(),
      child: Builder(
        builder: (context) {
          final cubit = context.read<AddProductsCubit>();

          return BlocListener<AddProductsCubit, AddProductsState>(
            listener: (context, state) {
              // نجاح إضافة الصنف
              if (state is AddProductsSuccessState) {
                debugPrint('تم إضافة الصنف بنجاح');

                Navigator.of(context).pop(true);
              }

              // المستخدم غير مؤهل لهذه الصلاحية
              else if (state is AddProductsUnauthorizedState) {
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    const SnackBar(
                      content: Text(
                        'أنت غير مؤهل لهذه الصلاحية',
                        textDirection: TextDirection.rtl,
                        textAlign: TextAlign.center,
                      ),
                      backgroundColor: Colors.red,
                      duration: Duration(seconds: 3),
                    ),
                  );
              }
            },
            child: Scaffold(
              appBar: AppBar(
                leading: Padding(
                  padding: const EdgeInsets.all(15),
                  child: GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                    },
                    child: AppBack(pass: 'arrow-left.svg'),
                  ),
                ),
                centerTitle: true,
                backgroundColor: Colors.transparent,
                title: Text(
                  'إضافة صنف جديد',
                  style: TextStyle(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xff1E1E1E),
                    fontFamily: 'Cairo',
                  ),
                ),
              ),
              body: SingleChildScrollView(
                padding: EdgeInsets.all(15.w),
                child: Form(
                  key: cubit.fromKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const AppContainerPar(),

                      SizedBox(height: 15.h),

                      // اسم الصنف
                      fieldTitle('اسم الصنف', context),

                      AppInput(
                        controller: cubit.nameController,
                        label: 'ادخل اسم الصنف',
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'من فضلك أدخل اسم الصنف';
                          }
                          return null;
                        },
                      ),

                      // لون الزجاجة
                      fieldTitle('لون الزجاجة', context),

                      Container(
                        margin: EdgeInsets.only(bottom: 16.h),
                        padding: EdgeInsets.symmetric(horizontal: 12.w),
                        decoration: BoxDecoration(
                          color: const Color(0xffD9D9D9),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: Colors.grey.shade400,
                          ),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButtonFormField<String>(
                            value: cubit.selectedGlassType,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              border: InputBorder.none,
                            ),
                            hint: const Text(
                              'اختار لون الزجاجة',
                              style: TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 14,
                                color: Colors.black54,
                              ),
                            ),
                            icon: Icon(
                              Icons.arrow_drop_down,
                              color: Theme.of(context).primaryColor,
                            ),
                            items: cubit.glassTypes.map((type) {
                              return DropdownMenuItem<String>(
                                value: type,
                                child: Row(
                                  children: [
                                    Container(
                                      width: 18.w,
                                      height: 18.w,
                                      decoration: BoxDecoration(
                                        color: type == 'عسلي'
                                            ? const Color(0xffC49A55)
                                            : Colors.white,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: Colors.grey.shade500,
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 10.w),
                                    Text(
                                      type,
                                      style: TextStyle(
                                        fontFamily: 'Cairo',
                                        fontSize: 15.sp,
                                        color: const Color(0xff5A3A22),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                            onChanged: cubit.selectGlassType,
                            validator: (value) {
                              if (value == null) {
                                return 'من فضلك اختر لون الزجاجة';
                              }
                              return null;
                            },
                          ),
                        ),
                      ),

                      // الوزن
                      numberField(
                        title: 'الوزن',
                        hint: 'ادخل وزن الزجاجة',
                        controller: cubit.weightController,
                        context: context,
                        isKeyboardType: false,
                      ),

                      // العبوة
                      numberField(
                        title: 'العبوة',
                        hint: 'ادخل عدد الزجاجات بالعبوة',
                        controller: cubit.addController,
                        context: context,
                      ),

                      // عدد الصفوف
                      numberField(
                        title: 'عدد الصفوف',
                        hint: 'ادخل عدد الصفوف',
                        controller: cubit.numberOfRowsController,
                        context: context,
                      ),

                      // سعر الزجاجة
                      numberField(
                        title: 'سعر الزجاجة',
                        hint: 'ادخل سعر الزجاجة (اختياري)',
                        controller: cubit.bottlePriceController,
                        context: context,
                        requiredField: false,
                      ),

                      SizedBox(height: 15.h),

                      BlocBuilder<AddProductsCubit, AddProductsState>(
                        builder: (context, state) {
                          final loading =
                          state is AddProductsLoadingState;

                          return AppButton(
                            width: 390.w,
                            text: loading ? 'جاري الحفظ...' : 'حفظ',
                            onPressed: loading
                                ? () {}
                                : () => cubit.sendData(),
                          );
                        },
                      ),

                      SizedBox(height: 20.h),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
