import 'model.dart';

class ProductState {}

class ProductInitialState extends ProductState {}

class ProductLoadingState extends ProductState {}

class ProductSuccessState extends ProductState {}

class ProductErrorState extends ProductState {
  final String error;

  ProductErrorState(this.error);
}
