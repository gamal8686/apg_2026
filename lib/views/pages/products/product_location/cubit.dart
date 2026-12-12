import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:company_apg_2026/views/pages/products/product/model.dart';
import 'package:company_apg_2026/views/pages/products/product_location/state.dart';

class ProductLocationCubit extends Cubit<ProductLocationState> {
  ProductLocationCubit() : super(ProductLocationInitialState());

  final supabase = Supabase.instance.client;

  Future<void> getProductDetails(int productId) async {
    try {
      emit(ProductLocationLoadingState());

      final result = await supabase
          .from('glass_products')
          .select()
          .eq('id', productId)
          .maybeSingle();

      if (result == null) {
        emit(ProductLocationErrorState('المنتج غير موجود'));
        return;
      }

      final product = GlassProductModel.fromJson(result);

      emit(ProductLocationSuccessState(product));
    } catch (e) {
      emit(ProductLocationErrorState('حدث خطأ أثناء تحميل بيانات المنتج: $e'));
    }
  }
}