
import 'dart:io';

import 'package:company_apg_2026/core/logic/helper_methods.dart';
import 'package:company_apg_2026/views/pages/employers/add/state.dart';
import 'package:company_apg_2026/views/pages/home_page/view.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'model.dart';

class AddEmployerCubit extends Cubit<AddEmployerState> {
  AddEmployerCubit() : super(AddEmployerInitialState()) {
    getDepartments();
    getShifts();
  }

  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();
  final numberController = TextEditingController();
  final jobTitleController = TextEditingController();
  final nationalIdController = TextEditingController();

  final fromKey = GlobalKey<FormState>();
  final picker = ImagePicker();

  List<Department> departments = [];
  List<Shift> shifts = [];

  File? imageFile;

  int? departmentId;
  int? shiftId;

  SupabaseClient get client => Supabase.instance.client;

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

  Future<void> getDepartments() async {
    try {
      final response = await client
          .from('departments')
          .select('id, name')
          .order('id');

      departments = (response as List)
          .map((e) => Department.fromJson(e))
          .toList();

      emit(AddEmployerUpdateState());
    } catch (e) {
      emit(AddEmployerErrorState('تعذر تحميل الأقسام: $e'));
    }
  }

  Future<void> getShifts() async {
    try {
      final response = await client
          .from('shifts')
          .select('id, name')
          .order('id');

      shifts = (response as List)
          .map((e) => Shift.fromJson(e))
          .toList();

      emit(AddEmployerUpdateState());
    } catch (e) {
      emit(AddEmployerErrorState('تعذر تحميل الورديات: $e'));
    }
  }

  void changeDepartment(int? value) {
    departmentId = value;
    emit(AddEmployerUpdateState());
  }

  void changeShift(int? value) {
    shiftId = value;
    emit(AddEmployerUpdateState());
  }

  void pickImage(File file) {
    imageFile = file;
    emit(AddEmployerUpdateState());
  }

  Future<String> uploadImage() async {
    if (imageFile == null) return '';

    final fileName =
        '${DateTime.now().millisecondsSinceEpoch}.jpg';

    await client.storage
        .from('employees')
        .upload(fileName, imageFile!);

    return client.storage
        .from('employees')
        .getPublicUrl(fileName);
  }

  Future<void> sentData() async {
    if (fromKey.currentState?.validate() != true) {
      return;
    }

    if (departmentId == null || shiftId == null) {
      showMessage('من فضلك اختر القسم والوردية');
      return;
    }

    emit(AddEmployerLoadingState());

    try {
      final user = client.auth.currentUser;

      if (user == null) {
        emit(AddEmployerErrorState('لا يوجد مستخدم مسجل دخول'));
        return;
      }

      String imageUrl = '';

      if (imageFile != null) {
        imageUrl = await uploadImage();
      }

      final updatedEmployee = await client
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
        if (imageFile != null) 'image': imageUrl,
      })
          .eq('user_id', user.id)
          .select('id')
          .maybeSingle();

      if (updatedEmployee == null) {
        throw Exception(
          'لم يتم العثور على سجل الموظف المرتبط بالحساب',
        );
      }

      emit(
        AddEmployerSuccessState(
          'تم استكمال بيانات الموظف بنجاح',
        ),
      );

      goTo(HomePage(initialIndex: 0));
    } on PostgrestException catch (e) {
      emit(AddEmployerErrorState(e.message));
    } on StorageException catch (e) {
      emit(
        AddEmployerErrorState(
          'خطأ في رفع الصورة: ${e.message}',
        ),
      );
    } catch (e) {
      emit(
        AddEmployerErrorState(
          'حدث خطأ أثناء حفظ بيانات الموظف: $e',
        ),
      );
    }
  }
}
