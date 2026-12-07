
import 'package:company_apg_2026/core/logic/helper_methods.dart';
import 'package:company_apg_2026/views/pages/car/add_car/model.dart';
import 'package:company_apg_2026/views/pages/car/add_car/state.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../car/view.dart';

class CarItemControllers {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController quantityController = TextEditingController();
  final TextEditingController qualityController = TextEditingController();
  final TextEditingController bottlesController = TextEditingController();

  void dispose() {
    nameController.dispose();
    quantityController.dispose();
    qualityController.dispose();
    bottlesController.dispose();
  }
}

class AddCarCubit extends Cubit<AddCarState> {
  AddCarCubit() : super(AddCarInitialState()) {
    getCompany();
    getProducts();
  }

  final supabase = Supabase.instance.client;

  final formKey = GlobalKey<FormState>();

  final orderNumberController = TextEditingController();
  final addressController = TextEditingController();
  final notesController = TextEditingController();
  final quantityMlController = TextEditingController();

  List<ModelCompany> companies = [];
  ModelCompany? selectedCompany;

  List<String> products = [];

  DateTime? selectedDate;

  List<CarItemControllers> items = [
    CarItemControllers(),
  ];

  // إضافة صنف جديد
  void addItem() {
    items.add(CarItemControllers());
    emit(AddCarSuccessState());
  }

  // حذف صنف
  void removeItem(int index) {
    if (items.length <= 1) return;

    items[index].dispose();
    items.removeAt(index);

    emit(AddCarSuccessState());
  }

  // تحديث الصفحة
  void refreshItems() {
    emit(AddCarSuccessState());
  }

  // إجمالي عدد البالتات
  int get totalQuantity {
    int total = 0;

    for (final item in items) {
      total += int.tryParse(item.quantityController.text) ?? 0;
    }

    return total;
  }

  // إجمالي عدد الزجاجات
  int get totalBottles {
    int total = 0;

    for (final item in items) {
      final quantity =
          int.tryParse(item.quantityController.text) ?? 0;

      final bottles =
          int.tryParse(item.bottlesController.text) ?? 0;

      total += quantity * bottles;
    }

    return total;
  }

  // اختيار التاريخ
  Future<void> pickDate(BuildContext context) async {
    final date = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (date != null) {
      selectedDate = date;
      emit(AddCarSuccessState());
    }
  }

  // اختيار الشركة
  void selectCompany(ModelCompany company) {
    selectedCompany = company;
    emit(AddCarSuccessState());
  }

  // جلب الشركات
  Future<void> getCompany() async {
    try {
      final response = await supabase
          .from('companies')
          .select();

      companies = response
          .map<ModelCompany>(
            (e) => ModelCompany.fromJson(e),
      )
          .toList();

      emit(AddCarSuccessState());
    } catch (e) {
      showMessage(
        'حدث خطأ أثناء تحميل الشركات: $e',
        isError: true,
      );
    }
  }

  // جلب الأصناف
  Future<void> getProducts() async {
    try {
      final response = await supabase
          .from('glass_products')
          .select('name')
          .order('name');

      products = response
          .map<String>((e) => e['name'].toString())
          .toList();

      emit(AddCarSuccessState());
    } catch (e) {
      showMessage(
        'حدث خطأ أثناء تحميل الأصناف: $e',
        isError: true,
      );
    }
  }


  Future<void> sendData() async {
    if (!formKey.currentState!.validate()) return;

    if (selectedCompany == null) {
      showMessage(
        'من فضلك اختر الشركة',
        isError: true,
      );
      return;
    }

    if (orderNumberController.text.trim().isEmpty) {
      showMessage(
        'من فضلك أدخل رقم الشحنة',
        isError: true,
      );
      return;
    }

    if (selectedDate == null) {
      showMessage(
        'من فضلك اختر التاريخ',
        isError: true,
      );
      return;
    }

    try {
      final List<Map<String, dynamic>> carItems = [];

      for (final item in items) {
        final name = item.nameController.text.trim();

        final quantity =
            int.tryParse(item.quantityController.text) ?? 0;

        final quality =
            double.tryParse(item.qualityController.text) ?? 0;

        final bottlesPerPackage =
            int.tryParse(item.bottlesController.text) ?? 0;

        if (name.isEmpty ||
            quantity <= 0 ||
            quality <= 0 ||
            bottlesPerPackage <= 0) {
          showMessage(
            'تأكد من إدخال بيانات جميع الأصناف بشكل صحيح',
            isError: true,
          );
          return;
        }

        carItems.add({
          'product_name': name,
          'quantity': quantity,
          'quality_ml': quality,
          'bottles_per_package': bottlesPerPackage,
        });
      }

      // طباعة البيانات قبل إرسالها إلى SQL
      print('========== CAR ITEMS ==========');
      print(carItems);

      print('========== SELECTED COMPANY ==========');
      print(selectedCompany!.companyName);

      emit(AddCarLoadingState());

      // إنشاء السيارة وإضافة التفاصيل وخصم المخزون من SQL
      final response = await supabase.rpc(
        'create_car_with_items',
        params: {
          'p_order_number':
          int.parse(orderNumberController.text.trim()),

          'p_company_name': selectedCompany!.companyName,

          'p_address': addressController.text.trim(),

          'p_notes': notesController.text.trim(),

          'p_created_at':
          DateFormat('yyyy-MM-dd').format(selectedDate!),

          'p_items': carItems,
        },
      );

      // طباعة نتيجة الحفظ
      print('========== CREATE CAR RESPONSE ==========');
      print(response);

      emit(AddCarSuccessState());

      showMessage('تم حفظ الشحنة وخصم المخزون بنجاح');

      goTo(CarView());
    } catch (e, stackTrace) {
      // طباعة الخطأ بالتفصيل
      print('========== CREATE CAR ERROR ==========');
      print(e);
      print(stackTrace);

      emit(AddCarFailedState(e.toString()));

      showMessage(
        'حدث خطأ أثناء حفظ الشحنة: $e',
        isError: true,
      );
    }
  }

  // Future<void> sendData() async {
  //   if (!formKey.currentState!.validate()) return;
  //
  //   if (selectedCompany == null) {
  //     showMessage(
  //       'من فضلك اختر الشركة',
  //       isError: true,
  //     );
  //     return;
  //   }
  //
  //   if (orderNumberController.text.trim().isEmpty) {
  //     showMessage(
  //       'من فضلك أدخل رقم الشحنة',
  //       isError: true,
  //     );
  //     return;
  //   }
  //
  //   if (selectedDate == null) {
  //     showMessage(
  //       'من فضلك اختر التاريخ',
  //       isError: true,
  //     );
  //     return;
  //   }
  //
  //   try {
  //     final List<Map<String, dynamic>> carItems = [];
  //
  //     for (final item in items) {
  //       final name = item.nameController.text.trim();
  //
  //       final quantity =
  //           int.tryParse(item.quantityController.text) ?? 0;
  //
  //       final quality =
  //           double.tryParse(item.qualityController.text) ?? 0;
  //
  //       final bottlesPerPackage =
  //           int.tryParse(item.bottlesController.text) ?? 0;
  //
  //       if (name.isEmpty ||
  //           quantity <= 0 ||
  //           quality <= 0 ||
  //           bottlesPerPackage <= 0) {
  //         showMessage(
  //           'تأكد من إدخال بيانات جميع الأصناف بشكل صحيح',
  //           isError: true,
  //         );
  //         return;
  //       }
  //
  //       carItems.add({
  //         'product_name': name,
  //         'quantity': quantity,
  //         'quality_ml': quality,
  //         'bottles_per_package': bottlesPerPackage,
  //       });
  //     }
  //
  //     emit(AddCarLoadingState());
  //
  //     // إنشاء السيارة وإضافة التفاصيل وخصم المخزون من SQL
  //     await supabase.rpc(
  //       'create_car_with_items',
  //       params: {
  //         'p_order_number':
  //         int.parse(orderNumberController.text.trim()),
  //
  //         'p_company_name': selectedCompany!.companyName,
  //
  //         'p_address': addressController.text.trim(),
  //
  //         'p_notes': notesController.text.trim(),
  //
  //         'p_created_at':
  //         DateFormat('yyyy-MM-dd').format(selectedDate!),
  //
  //         'p_items': carItems,
  //       },
  //     );
  //
  //     emit(AddCarSuccessState());
  //
  //     showMessage('تم حفظ الشحنة وخصم المخزون بنجاح');
  //
  //     goTo(CarView());
  //   } catch (e) {
  //     emit(AddCarFailedState(e.toString()));
  //
  //     showMessage(
  //       'حدث خطأ أثناء حفظ الشحنة: $e',
  //       isError: true,
  //     );
  //   }
  // }

  @override
  Future<void> close() {
    orderNumberController.dispose();
    addressController.dispose();
    notesController.dispose();
    quantityMlController.dispose();

    for (final item in items) {
      item.dispose();
    }

    return super.close();
  }
}
