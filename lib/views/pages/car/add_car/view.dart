import 'dart:io';
import 'package:company_apg_2026/core/components/app_button.dart';
import 'package:company_apg_2026/core/logic/admin.dart';
import 'package:company_apg_2026/core/logic/helper_methods.dart';
import 'package:company_apg_2026/views/pages/car/add_car/cubit.dart';
import 'package:company_apg_2026/views/pages/car/add_car/state.dart';
import 'package:company_apg_2026/views/pages/home_page/view.dart';
import 'package:expansion_tile_card/expansion_tile_card.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../../core/components/app_back.dart';
import '../../../../../core/components/app_container_par.dart';
import '../../../../../core/components/app_image.dart';
import '../../../../../core/components/app_input.dart';
import '../../../../../core/components/app_validator.dart';

class AddCarView extends StatelessWidget {
  const AddCarView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AddCarCubit(),
      child: Builder(
        builder: (context) {
          final cubitFirst = BlocProvider.of<AddCarCubit>(context);
          return Scaffold(
            appBar: AppBar(
              leading: Padding(
                padding: const EdgeInsets.all(15.0),
                child: AppBack(
                  pass: 'arrow-left.svg',
                  onTap: () {
                    goTo(HomePage(initialIndex: 2));
                  },
                ),
              ),
              centerTitle: true,
              backgroundColor: Colors.transparent,
              title: Text(
                'اضافه شحنه جديده',
                style: TextStyle(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w600,
                  color: Color(0xff1E1E1E),
                  fontFamily: 'Cairo',
                ),
              ),
            ),
            body: SingleChildScrollView(
              padding: EdgeInsetsGeometry.all(15.w),
              child: Form(
                key: cubitFirst.fromKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppContainerPar(),
                    SizedBox(height: 10.h),

                    Text(
                      'رقم الشحنه ',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Cairo',
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                    SizedBox(height: 5.h),
                    AppInput(
                      isKeyboardType: true,
                      controller: cubitFirst.numberController,
                      label: 'ادخل الرقم الشحنه',
                      validator: InputValidator.passwordValidator,
                    ),
                    SizedBox(height: 5.h),
                    Text(
                      'اسم الشركه   ',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Cairo',
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                    SizedBox(height: 5.h),
                    BlocBuilder<AddCarCubit, AddCarState>(
                      builder: (context, state) {
                        final cubit = BlocProvider.of<AddCarCubit>(context);

                        return Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey.shade400),
                          ),
                          child: ExpansionTileCard(
                            key: cubit.tileKey,

                            elevation: 0,
                            baseColor: Colors.transparent,
                            expandedColor: Colors.white,
                            shadowColor: Colors.transparent,

                            onExpansionChanged: (isExpanded) {
                              if (isExpanded) {
                                Future.delayed(Duration(milliseconds: 300), () {
                                  Scrollable.ensureVisible(
                                    cubit.tileKey.currentContext!,
                                    duration: Duration(milliseconds: 500),
                                    curve: Curves.easeInOut,
                                  );
                                });
                              }
                            },

                            title: Text(
                              cubit.selectedCompany ?? 'اختار الشركة',

                              style: TextStyle(
                                fontSize: 16,
                                color: cubit.selectedCompany == null
                                    ? Colors.grey
                                    : Colors.black,
                              ),
                            ),

                            trailing: Icon(Icons.arrow_drop_down),

                            children: cubit.company.map((dept) {
                              return ListTile(
                                title: Text(dept['company_name']),
                                leading: const Icon(Icons.business),
                                onTap: () {
                                  cubit.selectCompany(dept);
                                  cubit.tileKey.currentState?.collapse();

                                },
                              );
                            }).toList(),
                          ),
                        );
                      },
                    ),

                    SizedBox(height: 10.h),

                    Text(
                      'عدد العبوات  ',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Cairo',
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                    SizedBox(height: 5.h),
                    AppInput(
                      label: 'ادخل عدد العبوات',
                      controller: cubitFirst.numberPackagesController,
                      validator: InputValidator.phoneValidator,
                    ),
                    SizedBox(height: 10.h),

                    Text(
                      'حجم العبوات  ',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Cairo',
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                    SizedBox(height: 5.h),
                    AppInput(
                      label: 'ادخل حجم العبوات',
                      controller: cubitFirst.qualityMlController,
                      validator: InputValidator.phoneValidator,
                    ),   SizedBox(height: 10.h),

                    Text(
                      ' العنوان  ',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Cairo',
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                    SizedBox(height: 5.h),
                    AppInput(
                   label: 'ادخل عنوان الشركة',
                      controller: cubitFirst.addressController,
                      validator: InputValidator.phoneValidator,
                    ),
                    SizedBox(height: 5.h),
                    Text(
                      'تاريخ التسجيل',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Cairo',
                        color: Theme.of(context).primaryColor,
                      ),
                    ),

                    SizedBox(height: 5.h),

                    GestureDetector(
                      onTap: () async {
                        final DateTime? date = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime(2025),
                          lastDate: DateTime(2035),
                        );

                        if (date != null) {

                          cubitFirst.pickDate(date);

                        }
                      },
                      child: AbsorbPointer(
                        child: AppInput(
                          label: 'تاريخ التسجيل',
                          controller: cubitFirst.dateRegistrationController,
                          isData: true,
                          validator: InputValidator.phoneValidator,
                          isKeyboardType: false,
                        ),
                      ),
                    ),
                    SizedBox(height: 5.h),
                    Text(
                      'وصف الشحنه والملاحظات ',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Cairo',
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                    SizedBox(height: 5.h),
                    AppInput(
                      maxLines: 5,
                      label: 'ادخل العنوان',
                      controller: cubitFirst.packageDescriptionController,
                      validator: InputValidator.phoneValidator,
                    ),
                    SizedBox(height: 5.h),

                    AppButton(
                      width: 390.w,
                      text: 'حفظ الشحنه',
                      onPressed: () {
                        cubitFirst.sendData();
                      },
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
