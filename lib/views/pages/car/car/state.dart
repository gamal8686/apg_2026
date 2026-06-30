 import 'model.dart';

abstract class  CarState {}
 class CarInitialState extends CarState {}
  class CarLoadingState extends CarState {}
  class CarSuccessState extends CarState {
   final List<CarModel> cars;

   CarSuccessState(this.cars);
  }
  class CarErrorState extends CarState {
  final String error;
  CarErrorState(this.error);
}