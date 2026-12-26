import 'dart:io';

import 'package:company_apg_2026/core/services/storage_image.dart';
import 'package:company_apg_2026/views/pages/employers/edite/model.dart';
import 'package:company_apg_2026/views/pages/employers/edite/state.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class EditEmployerCubit extends Cubit<EditEmployerState> {
  EditEmployerCubit(this.employeeId) : super(EditEmployerLoadingState()) {
    init();
  }

  final int employeeId;

  final supabase = Supabase.instance.client;

  final fromKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();
  final numberController = TextEditingController();
  final jobTitleController = TextEditingController();
  final nationalIdController = TextEditingController();

  final picker = ImagePicker();

  File? imageFile;
  String? currentImageUrl;

  int? departmentId;
  int? shiftId;

  List<Department> departments = [];
  List<Shift> shifts = [];

  bool dataLoaded = false;

  Future<void> init() async {
    try {
      await getDepartments();
      await getShifts();
      await getEmployeeData();

      dataLoaded = true;
      emit(EditEmployerUpdateState());
    } catch (e) {
      emit(EditEmployerErrorState(e.toString()));
    }
  }

  Future<void> getDepartments() async {
    final response = await supabase.from('departments').select();

    departments = (response as List)
        .map((e) => Department.fromJson(e))
        .toList();
  }

  Future<void> getShifts() async {
    final response = await supabase.from('shifts').select();

    shifts = (response as List).map((e) => Shift.fromJson(e)).toList();
  }

  Future<void> getEmployeeData() async {
    final response = await supabase
        .from('employees')
        .select()
        .eq('id', employeeId)
        .single();

    nameController.text = response['name'] ?? '';
    phoneController.text = response['phone'] ?? '';
    addressController.text = response['address'] ?? '';
    numberController.text = response['employee_number']?.toString() ?? '';
    jobTitleController.text = response['job_title'] ?? '';
    nationalIdController.text = response['national_id']?.toString() ?? '';

    departmentId = response['department_id'] as int?;
    shiftId = response['shift_id'] as int?;

    currentImageUrl = await createStorageImageUrl(
      client: supabase,
      value: response['image']?.toString(),
      bucket: 'employees',
    );
  }

  Future<String> uploadImage() async {
    if (imageFile == null) {
      return currentImageUrl ?? '';
    }

    final fileName =
        '${employeeId}_${DateTime.now().millisecondsSinceEpoch}.jpg';

    await supabase.storage.from('employees').upload(fileName, imageFile!);

    return 'employees/$fileName';
  }

  void pickImage(File file) {
    imageFile = file;
    emit(EditEmployerUpdateState());
  }

  void changeDepartment(int? value) {
    departmentId = value;
    emit(EditEmployerUpdateState());
  }

  void changeShift(int? value) {
    shiftId = value;
    emit(EditEmployerUpdateState());
  }

  Future<void> sentData() async {
    if (fromKey.currentState == null || !fromKey.currentState!.validate()) {
      return;
    }

    emit(EditEmployerLoadingState());

    try {
      String? imageUrl;

      if (imageFile != null) {
        imageUrl = await uploadImage();
      }

      final response = await supabase
          .from('employees')
          .update({
            'employee_number': numberController.text.trim(),
            'name': nameController.text.trim(),
            'phone': phoneController.text.trim(),
            'address': addressController.text.trim(),
            'department_id': departmentId,
            'shift_id': shiftId,
            'job_title': jobTitleController.text.trim(),
            'national_id': nationalIdController.text.trim(),
            if (imageUrl != null) 'image': imageUrl,
          })
          .eq('id', employeeId)
          .select('id')
          .maybeSingle();

      if (response == null) {
        emit(
          EditEmployerErrorState(
            'لم يتم تعديل أي بيانات. تأكد من رقم الموظف وصلاحيات التعديل RLS',
          ),
        );
        return;
      }

      if (imageUrl != null) {
        currentImageUrl = await createStorageImageUrl(
          client: supabase,
          value: imageUrl,
          bucket: 'employees',
        );
        imageFile = null;
      }

      emit(EditEmployerSuccessState('تم تعديل بيانات الموظف بنجاح'));
    } on PostgrestException catch (e) {
      emit(EditEmployerErrorState(e.message));
    } on StorageException catch (e) {
      emit(EditEmployerErrorState(e.message));
    } catch (e) {
      emit(EditEmployerErrorState(e.toString()));
    }
  }

  @override
  Future<void> close() {
    nameController.dispose();
    phoneController.dispose();
    addressController.dispose();
    numberController.dispose();
    jobTitleController.dispose();
    nationalIdController.dispose();

    return super.close();
  }
}
