
import 'dart:io';

import 'package:company_apg_2026/core/components/app_back.dart';
import 'package:company_apg_2026/core/components/app_button.dart';
import 'package:company_apg_2026/core/components/app_container_par.dart';
import 'package:company_apg_2026/core/components/app_image.dart';
import 'package:company_apg_2026/core/components/app_input.dart';
import 'package:company_apg_2026/core/components/app_validator.dart';
import 'package:company_apg_2026/core/logic/helper_methods.dart';
import 'package:company_apg_2026/views/pages/employers/edite/cubit.dart';
import 'package:company_apg_2026/views/pages/employers/edite/state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';

class EditeEmployerView extends StatelessWidget {
  const EditeEmployerView({
    super.key,
    required this.employeeId,
  });

  final int employeeId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => EditEmployerCubit(employeeId),
      child: BlocConsumer<EditEmployerCubit, EditEmployerState>(
        listener: (context, state) {
          if (state is EditEmployerSuccessState) {
            showMessage(state.message);
            Navigator.pop(context);
          }

          if (state is EditEmployerErrorState) {
            showMessage(state.error);
          }
        },
        builder: (context, state) {
          final cubit = context.read<EditEmployerCubit>();

          return Scaffold(
            appBar: AppBar(
              leading: Padding(
                padding: const EdgeInsets.all(15),
                child: AppBack(
                  pass: 'arrow-left.svg',
                  onTap: () {
                    Navigator.pop(context);
                  },
                ),
              ),
              centerTitle: true,
              backgroundColor: Colors.transparent,
              title: Text(
                'تعديل بيانات الموظف',
                style: TextStyle(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xff1E1E1E),
                  fontFamily: 'Cairo',
                ),
              ),
            ),
            body: state is EditEmployerLoadingState &&
                !cubit.dataLoaded
                ? const Center(
              child: CircularProgressIndicator(),
            )
                : SingleChildScrollView(
              padding: EdgeInsets.all(15.w),
              child: Form(
                key: cubit.fromKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppContainerPar(),

                    SizedBox(height: 10.h),

                    Center(
                      child: GestureDetector(
                        onTap: () async {
                          final XFile? image =
                          await cubit.picker.pickImage(
                            source: ImageSource.gallery,
                          );

                          if (image != null) {
                            cubit.pickImage(File(image.path));
                          }
                        },
                        child: cubit.imageFile != null
                            ? ClipRRect(
                          borderRadius:
                          BorderRadius.circular(100),
                          child: Image.file(
                            cubit.imageFile!,
                            width: 150,
                            height: 150,
                            fit: BoxFit.cover,
                          ),
                        )
                            : cubit.currentImageUrl != null &&
                            cubit.currentImageUrl!.isNotEmpty
                            ? ClipRRect(
                          borderRadius:
                          BorderRadius.circular(100),
                          child: Image.network(
                            cubit.currentImageUrl!,
                            width: 150,
                            height: 150,
                            fit: BoxFit.cover,
                            errorBuilder: (
                                context,
                                error,
                                stackTrace,
                                ) {
                              return AppImage(
                                path: 'edite_image.png',
                                height: 200.h,
                                width: 200.w,
                              );
                            },
                          ),
                        )
                            : AppImage(
                          path: 'edite_image.png',
                          height: 200.h,
                          width: 200.w,
                        ),
                      ),
                    ),

                    _title(context, 'الرقم الوظيفي'),
                    AppInput(
                      isKeyboardType: true,
                      controller: cubit.numberController,
                      label: 'ادخل الرقم الوظيفي',
                      validator:
                      InputValidator.passwordValidator,
                    ),

                    _title(context, 'الاسم الكامل'),
                    AppInput(
                      label: 'ادخل الاسم الكامل',
                      controller: cubit.nameController,
                      validator: InputValidator.phoneValidator,
                    ),

                    _title(context, 'رقم الهاتف'),
                    AppInput(
                      label: '01xxxxxxxxx',
                      controller: cubit.phoneController,
                      validator: InputValidator.phoneValidator,
                      isKeyboardType: true,
                    ),

                    _title(context, 'العنوان'),
                    AppInput(
                      label: 'ادخل العنوان',
                      controller: cubit.addressController,
                      validator: InputValidator.phoneValidator,
                    ),

                    _title(context, 'المسمى الوظيفي'),
                    AppInput(
                      label: 'ادخل المسمى الوظيفي',
                      controller: cubit.jobTitleController,
                    ),

                    _title(context, 'الرقم القومي'),
                    AppInput(
                      isKeyboardType: true,
                      label: 'ادخل الرقم القومي',
                      controller: cubit.nationalIdController,
                    ),

                    _title(context, 'القسم'),
                    _dropdownContainer(
                      child: DropdownButton<int>(
                        value: cubit.departments.any(
                              (e) => e.id == cubit.departmentId,
                        )
                            ? cubit.departmentId
                            : null,
                        isExpanded: true,
                        hint: const Text('اختر القسم'),
                        underline: const SizedBox(),
                        items: cubit.departments.map((department) {
                          return DropdownMenuItem<int>(
                            value: department.id,
                            child: Text(department.name),
                          );
                        }).toList(),
                        onChanged: cubit.departments.isEmpty
                            ? null
                            : cubit.changeDepartment,
                      ),
                    ),

                    _title(context, 'الوردية'),
                    _dropdownContainer(
                      child: DropdownButton<int>(
                        value: cubit.shifts.any(
                              (e) => e.id == cubit.shiftId,
                        )
                            ? cubit.shiftId
                            : null,
                        isExpanded: true,
                        hint: const Text('اختر الوردية'),
                        underline: const SizedBox(),
                        items: cubit.shifts.map((shift) {
                          return DropdownMenuItem<int>(
                            value: shift.id,
                            child: Text(shift.name),
                          );
                        }).toList(),
                        onChanged: cubit.shifts.isEmpty
                            ? null
                            : cubit.changeShift,
                      ),
                    ),

                    SizedBox(height: 20.h),

                    AppButton(
                      width: 390.w,
                      text: 'تعديل',
                      onPressed: cubit.sentData,
                      isLoading:
                      state is EditEmployerLoadingState,
                    ),

                    SizedBox(height: 20.h),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _title(BuildContext context, String title) {
    return Padding(
      padding: EdgeInsets.only(top: 8.h, bottom: 5.h),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 18.sp,
          fontWeight: FontWeight.w600,
          fontFamily: 'Cairo',
          color: Theme.of(context).primaryColor,
        ),
      ),
    );
  }

  Widget _dropdownContainer({required Widget child}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade400),
      ),
      child: child,
    );
  }
}
