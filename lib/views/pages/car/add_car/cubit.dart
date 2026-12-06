
import 'package:company_apg_2026/views/pages/car/add_car/model.dart';
import 'package:company_apg_2026/views/pages/car/add_car/state.dart';
import 'package:company_apg_2026/views/pages/car/car/view.dart';
import 'package:expansion_tile_card/expansion_tile_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/logic/helper_methods.dart';

class CarItemControllers {
  final nameController = TextEditingController();
  final quantityController = TextEditingController();
  final qualityController = TextEditingController();
  final bottlesController = TextEditingController();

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

  final nameController = TextEditingController();
  final numberPackagesController = TextEditingController();
  final dateRegistrationController = TextEditingController();
  final packageDescriptionController = TextEditingController();
  final numberController = TextEditingController();
  final qualityMlController = TextEditingController();
  final addressController = TextEditingController();

  final GlobalKey<ExpansionTileCardState> tileKey = GlobalKey();
  final fromKey = GlobalKey<FormState>();

  List<ModelCompany> company = [];

  // أسماء الأصناف الموجودة في المخزن
  List<String> products = [];
  bool isProductsLoading = true;

  String? selectedCompany;
  DateTime? selectedDate;

  List<CarItemControllers> items = [
    CarItemControllers(),
  ];

  // إضافة صنف
  void addItem() {
    items.add(CarItemControllers());
    emit(AddCarSuccessState());
  }

  // حذف صنف
  void removeItem(int index) {
    if (items.length > 1) {
      items[index].dispose();
      items.removeAt(index);
      emit(AddCarSuccessState());
    }
  }

  // تحديث الواجهة
  void refreshItems() {
    emit(AddCarSuccessState());
  }

  // اختيار اسم الصنف
  void selectProduct(CarItemControllers item, String productName) {
    item.nameController.text = productName;
    emit(AddCarSuccessState());
  }

  // جلب أسماء الأصناف من جدول glass_products
  Future<void> getProducts() async {
    try {
      isProductsLoading = true;
      emit(AddCarSuccessState());

      final response = await Supabase.instance.client
          .from('glass_products')
          .select('name')
          .order('name', ascending: true);

      products = response
          .map<String>((e) => e['name'].toString())
          .where((name) => name.trim().isNotEmpty)
          .toSet()
          .toList();

      isProductsLoading = false;
      emit(AddCarSuccessState());
    } catch (e) {
      isProductsLoading = false;
      debugPrint('Get products error: $e');
      emit(AddCarSuccessState());
    }
  }

  // حساب إجمالي العبوات
  int get totalQuantity {
    return items.fold(0, (total, item) {
      return total +
          (int.tryParse(item.quantityController.text) ?? 0);
    });
  }

  // حساب إجمالي الزجاجات
  int get totalBottles {
    return items.fold(0, (total, item) {
      final quantity =
          int.tryParse(item.quantityController.text) ?? 0;

      final bottles =
          int.tryParse(item.bottlesController.text) ?? 0;

      return total + (quantity * bottles);
    });
  }

  // اختيار التاريخ
  void pickDate(DateTime date) {
    selectedDate = date;
    dateRegistrationController.text =
        DateFormat('dd/MM/yyyy').format(date);

    emit(AddCarSuccessState());
  }

  // اختيار الشركة
  void selectCompany(ModelCompany companyItem) {
    selectedCompany = companyItem.companyName;
    emit(AddCarSuccessState());
  }

  // جلب الشركات
  Future<void> getCompany() async {
    try {
      emit(AddCarLoadingState());

      final resp = await Supabase.instance.client
          .from('companies')
          .select('company_name');

      company = resp
          .map((e) => ModelCompany.fromJson(e))
          .toList();

      emit(AddCarSuccessState());
    } catch (e) {
      debugPrint('Get company error: $e');
      emit(AddCarFailedState(e.toString()));
    }
  }

  // حفظ الشحنة والأصناف
  Future<void> sendData() async {
    if (!(fromKey.currentState?.validate() ?? false)) {
      return;
    }

    if (selectedCompany == null) {
      showMessage('من فضلك اختر الشركة', isError: true);
      return;
    }

    final orderNumber = int.tryParse(numberController.text.trim());
    if (orderNumber == null) {
      showMessage(
        'رقم الشحنة يجب أن يكون رقمًا صحيحًا',
        isError: true,
      );
      return;
    }

    if (selectedDate == null) {
      showMessage(
        'من فضلك اختر تاريخ التسجيل',
        isError: true,
      );
      return;
    }

    final List<Map<String, dynamic>> carItems = [];

    for (int i = 0; i < items.length; i++) {
      final item = items[i];

      final name = item.nameController.text.trim();

      final quantity =
      int.tryParse(item.quantityController.text.trim());

      final quality =
      double.tryParse(item.qualityController.text.trim());

      final bottles =
      int.tryParse(item.bottlesController.text.trim());

      if (name.isEmpty) {
        showMessage(
          'من فضلك اختر الصنف رقم ${i + 1}',
          isError: true,
        );
        return;
      }

      if (quantity == null || quantity <= 0) {
        showMessage(
          'كمية الصنف رقم ${i + 1} غير صحيحة',
          isError: true,
        );
        return;
      }

      if (quality == null || quality <= 0) {
        showMessage(
          'حجم الصنف رقم ${i + 1} غير صحيح',
          isError: true,
        );
        return;
      }

      if (bottles == null || bottles <= 0) {
        showMessage(
          'عدد الزجاجات بالعبوة للصنف رقم ${i + 1} غير صحيح',
          isError: true,
        );
        return;
      }

      carItems.add({
        'product_name': name,
        'quantity': quantity,
        'quality_ml': quality,
        'bottles_per_package': bottles,
      });
    }

    try {
      emit(AddCarLoadingState());

      debugPrint('========== CAR SAVE REQUEST ==========');
      debugPrint('Order Number: $orderNumber');
      debugPrint('Company: $selectedCompany');
      debugPrint('Address: ${addressController.text.trim()}');
      debugPrint('Date: ${selectedDate!.toIso8601String()}');
      debugPrint('Items: $carItems');
      debugPrint('=======================================');

      final result = await Supabase.instance.client.rpc(
        'create_car_with_items',
        params: {
          'p_order_number': orderNumber,
          'p_company_name': selectedCompany,
          'p_address': addressController.text.trim(),
          'p_notes': packageDescriptionController.text.trim(),
          'p_created_at': selectedDate!.toIso8601String(),
          'p_items': carItems,
        },
      );

      debugPrint('Car saved successfully. Result: $result');

      emit(AddCarSuccessState());

      showMessage('تم حفظ الشحنة وأصنافها بنجاح');

      goTo(CarView());
    } catch (e, stackTrace) {
      debugPrint('========== CAR SAVE ERROR ==========');
      debugPrint('Error: $e');
      debugPrint('StackTrace: $stackTrace');
      debugPrint('=====================================');

      emit(AddCarFailedState(e.toString()));

      showMessage(
        'خطأ الحفظ: $e',
        isError: true,
      );
    }
  }

  @override
  Future<void> close() {
    nameController.dispose();
    numberPackagesController.dispose();
    dateRegistrationController.dispose();
    packageDescriptionController.dispose();
    numberController.dispose();
    qualityMlController.dispose();
    addressController.dispose();

    for (var item in items) {
      item.dispose();
    }

    return super.close();
  }
}
