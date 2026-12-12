import 'package:company_apg_2026/views/pages/products/product/model.dart';

abstract class ProductLocationState {}

class ProductLocationInitialState extends ProductLocationState {}

class ProductLocationLoadingState extends ProductLocationState {}

class ProductLocationSuccessState extends ProductLocationState {
  final GlassProductModel product;

  ProductLocationSuccessState(this.product);
}

class ProductLocationErrorState extends ProductLocationState {
  final String message;

  ProductLocationErrorState(this.message);
}