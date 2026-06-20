abstract class AddOrderState {}
class AddOrderInitialState extends AddOrderState {}
class AddOrderLoadingState extends AddOrderState {}
class AddOrderSuccessState extends AddOrderState {
}
class AddOrderErrorState extends AddOrderState {
  final String message;
  AddOrderErrorState(this.message);
}