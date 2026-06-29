import 'package:company_apg_2026/views/pages/products/product/state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'model.dart';

class ProductCubit extends Cubit<ProductState> {
  ProductCubit() : super(ProductInitialState()) {
    init();
  }

  void init() {
    getProduct();
  }

  final List<GlassProductModel> data = [];
  List<GlassProductModel> filteredData = [];

  Future<void> getProduct() async {
   try{
     emit(ProductLoadingState());
     final response = await Supabase.instance.client
         .from('glass_products')
         .select();
     data.clear();
     data.addAll(response.map((e) => GlassProductModel.fromJson(e)).toList());
     filteredData = List.from(data);
     emit(ProductSuccessState());
   } catch(e){
     emit(ProductErrorState(e.toString()));
   }
  }

  void searchProduct(String value) {
   try{
     emit(ProductLoadingState());

     if (value.isEmpty) {
       filteredData = List.from(data);
     } else {
       filteredData = data.where((product) {
         return product.weight.toString() == value;
       }).toList();
       emit(ProductSuccessState());

     }
   } catch (e){
     emit(ProductErrorState(e.toString()));

   }
  }
}
