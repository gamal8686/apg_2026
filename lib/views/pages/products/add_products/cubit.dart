
import 'package:company_apg_2026/core/logic/helper_methods.dart';
import 'package:company_apg_2026/views/pages/products/add_products/state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AddProductsCubit extends Cubit<AddProductsState> {
  AddProductsCubit() : super(AddProductsInitialState());

  final supabase = Supabase.instance.client;

  final fromKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final addController = TextEditingController();
  final numberOfRowsController = TextEditingController();
  final weightController = TextEditingController();
  final bottlePriceController = TextEditingController();

  // ألوان الزجاجات
  final List<String> glassTypes = ['عسلي', 'أبيض'];

  String? selectedGlassType;

  bool get isLoading => state is AddProductsLoadingState;

  void selectGlassType(String? value) {
    selectedGlassType = value;
    emit(AddProductsInitialState());
  }

  Future<void> sendData() async {
    if (isLoading) return;

    if (fromKey.currentState == null ||
        !fromKey.currentState!.validate()) {
      return;
    }

    final name = nameController.text.trim();

    final bottlesPerPallet =
    int.tryParse(addController.text.trim());

    final rowsPerPallet =
    int.tryParse(numberOfRowsController.text.trim());

    final weight = weightController.text.trim();

    // السعر اختياري، والقيمة الافتراضية صفر
    final bottlePrice = bottlePriceController.text.trim().isEmpty
        ? 0.0
        : double.tryParse(bottlePriceController.text.trim());

    if (selectedGlassType == null) {
      showMessage('من فضلك اختر لون الزجاجة', isError: true);
      return;
    }

    if (bottlesPerPallet == null || bottlesPerPallet <= 0) {
      showMessage('عدد الزجاجات غير صحيح', isError: true);
      return;
    }

    if (rowsPerPallet == null || rowsPerPallet <= 0) {
      showMessage('عدد الصفوف غير صحيح', isError: true);
      return;
    }

    if (weight.isEmpty) {
      showMessage('الوزن مطلوب', isError: true);
      return;
    }

    if (bottlePrice == null ||
        !bottlePrice.isFinite ||
        bottlePrice < 0) {
      showMessage('سعر الزجاجة غير صحيح', isError: true);
      return;
    }

    try {
      emit(AddProductsLoadingState());

      await supabase.from('glass_products').insert({
        'name': name,
        'glass_type': selectedGlassType,
        'weight': weight,
        'bottles_per_pallet': bottlesPerPallet,
        'rows_per_pallet': rowsPerPallet,
        'bottle_price': bottlePrice,

      });

      // تفريغ الحقول بعد نجاح الحفظ
      nameController.clear();
      addController.clear();
      numberOfRowsController.clear();
      weightController.clear();
      bottlePriceController.clear();

      selectedGlassType = null;

// إعلان نجاح الإضافة
      emit(AddProductsSuccessState());

      showMessage('تم إضافة الصنف بنجاح');

    } catch (e) {
      debugPrint('ADD PRODUCT ERROR: $e');

      bool isUnauthorized = false;

      if (e is PostgrestException) {
        isUnauthorized =
            e.code == '42501' ||
                e.message.toLowerCase().contains('row-level security') ||
                e.message.toLowerCase().contains('permission denied');
      }

      if (isUnauthorized) {
        emit(AddProductsUnauthorizedState());
        return;
      }

      emit(AddProductsErrorState(e.toString()));

      showMessage(
        'حدث خطأ أثناء إضافة الصنف',
        isError: true,
      );
    }
  }

  @override
  Future<void> close() {
    nameController.dispose();
    addController.dispose();
    numberOfRowsController.dispose();
    weightController.dispose();
    bottlePriceController.dispose();

    return super.close();
  }
}
