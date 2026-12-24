
import 'package:company_apg_2026/core/logic/helper_methods.dart';
import 'package:company_apg_2026/views/pages/car/add_car/model.dart';
import 'package:company_apg_2026/views/pages/car/add_car/state.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../car/view.dart';

class CarItemControllers {
  final TextEditingController nameController = TextEditingController();

  // عدد البالتات الكاملة
  final TextEditingController quantityController = TextEditingController();

  // حجم العبوة بالمللي
  final TextEditingController qualityController = TextEditingController();

  // عدد الزجاجات بالبالتة من Supabase
  final TextEditingController bottlesPerPalletController =
  TextEditingController();

  // عدد الزجاجات المفردة
  final TextEditingController looseBottlesController =
  TextEditingController();

  // متروك للتوافق مع أي استخدام آخر في الواجهة
  final TextEditingController bottlesController = TextEditingController();

  void dispose() {
    nameController.dispose();
    quantityController.dispose();
    qualityController.dispose();
    bottlesPerPalletController.dispose();
    looseBottlesController.dispose();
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
  final companyNameController = TextEditingController();
  final orderNumberController = TextEditingController();
  final addressController = TextEditingController();
  final notesController = TextEditingController();
  final quantityMlController = TextEditingController();

  List<ModelCompany> companies = [];
  ModelCompany? selectedCompany;

  List<String> products = [];

  // ربط اسم الصنف بعدد الزجاجات بالبالتة
  Map<String, int> productBottlesPerPallet = {};

  DateTime? selectedDate;

  List<CarItemControllers> items = [
    CarItemControllers(),
  ];

  void addItem() {
    items.add(CarItemControllers());
    emit(AddCarSuccessState());
  }

  String getFriendlyError(dynamic error) {
    if (error is PostgrestException) {
      final message = error.message;

      final productMatch = RegExp(
        r'رصيد الصنف (.+?) غير كافٍ',
      ).firstMatch(message);

      final availableMatch = RegExp(
        r'المتاح:\s*([\d.]+)',
      ).firstMatch(message);

      final requiredMatch = RegExp(
        r'المطلوب:\s*([\d.]+)',
      ).firstMatch(message);

      final shortageMatch = RegExp(
        r'العجز:\s*([\d.]+)',
      ).firstMatch(message);

      if (availableMatch != null &&
          requiredMatch != null &&
          shortageMatch != null) {
        final product = productMatch?.group(1) ?? '';

        final available = num.parse(availableMatch.group(1)!);
        final required = num.parse(requiredMatch.group(1)!);
        final shortage = num.parse(shortageMatch.group(1)!);

        return '''
رصيد الصنف $product غير كافٍ

المطلوب: ${_formatNumber(required)} زجاجة
المتاح: ${_formatNumber(available)} زجاجة
العجز: ${_formatNumber(shortage)} زجاجة
''';
      }
    }

    return 'حدث خطأ أثناء حفظ الشحنة، حاول مرة أخرى';
  }

  String _formatNumber(num value) {
    if (value == value.toInt()) {
      return value.toInt().toString();
    }

    return value.toString();
  }

  void removeItem(int index) {
    if (items.length <= 1) return;

    items[index].dispose();
    items.removeAt(index);

    emit(AddCarSuccessState());
  }

  void refreshItems() {
    emit(AddCarSuccessState());
  }

  // إجمالي البالتات الكاملة
  double get totalQuantity {
    double total = 0;

    for (final item in items) {
      total +=
          double.tryParse(item.quantityController.text.trim()) ?? 0;
    }

    return total;
  }

  // إجمالي الزجاجات = البالتات الكاملة + الزجاجات المفردة
  double get totalBottles {
    double total = 0;

    for (final item in items) {
      final pallets =
          double.tryParse(item.quantityController.text.trim()) ?? 0;

      final bottlesPerPallet = int.tryParse(
        item.bottlesPerPalletController.text.trim(),
      ) ??
          0;

      final looseBottles = int.tryParse(
        item.looseBottlesController.text.trim(),
      ) ??
          0;

      total += (pallets * bottlesPerPallet) + looseBottles;
    }

    return total;
  }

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

  void selectCompany(ModelCompany company) {
    selectedCompany = company;
    companyNameController.clear();
    emit(AddCarSuccessState());
  }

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
      print(e);

      showMessage(
        'حدث خطأ أثناء تحميل الشركات: $e',
        isError: true,
      );
    }
  }

  // جلب الأصناف وعدد الزجاجات بالبالتة من Supabase
  Future<void> getProducts() async {
    try {
      final response = await supabase
          .from('glass_products')
          .select('name, bottles_per_pallet')
          .order('name');

      products = [];
      productBottlesPerPallet = {};

      for (final row in response) {
        final name = row['name']?.toString() ?? '';
        final bottles = row['bottles_per_pallet'];

        if (name.isEmpty) continue;

        products.add(name);

        productBottlesPerPallet[name] =
            int.tryParse(bottles?.toString() ?? '') ?? 0;
      }

      emit(AddCarSuccessState());
    } catch (e) {
      print(e);

      showMessage(
        'حدث خطأ أثناء تحميل الأصناف: $e',
        isError: true,
      );
    }
  }

  // اختيار الصنف وتعبئة عدد الزجاجات بالبالتة تلقائيًا
  void selectProduct(
      CarItemControllers item,
      String productName,
      ) {
    item.nameController.text = productName;

    final bottles =
        productBottlesPerPallet[productName] ?? 0;

    item.bottlesPerPalletController.text = bottles.toString();

    emit(AddCarSuccessState());
  }

  Future<void> sendData() async {
    // التحقق من حقول الفورم
    if (formKey.currentState == null ||
        !formKey.currentState!.validate()) {
      return;
    }

    final companyName = companyNameController.text.trim().isNotEmpty
        ? companyNameController.text.trim()
        : selectedCompany?.companyName ?? '';

    if (companyName.isEmpty) {
      showMessage(
        'من فضلك اختر الشركة أو اكتب اسم شركة جديدة',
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

    final orderNumber =
    int.tryParse(orderNumberController.text.trim());

    if (orderNumber == null) {
      showMessage(
        'رقم الشحنة غير صحيح',
        isError: true,
      );
      return;
    }

    try {
      final List<Map<String, dynamic>> carItems = [];

      for (final item in items) {
        final name = item.nameController.text.trim();

        final pallets =
            double.tryParse(item.quantityController.text.trim()) ?? 0;

        final quality =
            double.tryParse(item.qualityController.text.trim()) ?? 0;

        final bottlesPerPallet = int.tryParse(
          item.bottlesPerPalletController.text.trim(),
        ) ??
            0;

        final looseBottles = int.tryParse(
          item.looseBottlesController.text.trim(),
        ) ??
            0;

        // التحقق من بيانات الصنف
        if (name.isEmpty ||
            !pallets.isFinite ||
            pallets < 0 ||
            !quality.isFinite ||
            quality <= 0 ||
            bottlesPerPallet <= 0 ||
            looseBottles < 0 ||
            (pallets == 0 && looseBottles == 0)) {
          showMessage(
            'تأكد من إدخال بيانات جميع الأصناف بشكل صحيح',
            isError: true,
          );
          return;
        }

        // منع إدخال زجاجات مفردة تعادل بالتة كاملة أو أكثر
        if (looseBottles >= bottlesPerPallet) {
          showMessage(
            'عدد الزجاجات المفردة يجب أن يكون أقل من عدد الزجاجات بالبالتة',
            isError: true,
          );
          return;
        }

        // تحويل البالتات والزجاجات المفردة إلى كمية مكافئة بالبالتة
        final equivalentPallets =
            pallets + (looseBottles / bottlesPerPallet);

        carItems.add({
          'product_name': name,
          'quantity': equivalentPallets,
          'quality_ml': quality,
          'bottles_per_package': bottlesPerPallet,
        });
      }

      emit(AddCarLoadingState());

      await supabase.rpc(
        'create_car_with_items',
        params: {
          'p_order_number': orderNumber,
          'p_company_name': companyName,
          'p_address': addressController.text.trim(),
          'p_notes': notesController.text.trim(),
          'p_created_at': DateTime.now().toUtc().toIso8601String(),
          'p_items': carItems,
        },
      );

      emit(AddCarSuccessState());

      showMessage('تم حفظ الشحنة وخصم المخزون بنجاح');

      goTo(CarView());
    } catch (e, stackTrace) {
      print('========== CREATE CAR ERROR ==========');
      print(e);
      print(stackTrace);

      emit(AddCarFailedState(e.toString()));

      showMessage(
        getFriendlyError(e),
        isError: true,
      );
    }
  }

  @override
  Future<void> close() {
    orderNumberController.dispose();
    addressController.dispose();
    notesController.dispose();
    quantityMlController.dispose();
    companyNameController.dispose();

    for (final item in items) {
      item.dispose();
    }

    return super.close();
  }
}
