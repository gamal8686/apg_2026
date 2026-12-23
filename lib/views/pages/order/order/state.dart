abstract class OrderState {}

class OrderInitialState extends OrderState {}

class OrderLoadingState extends OrderState {}

class OrderSuccessState extends OrderState {}

class OrderErrorState extends OrderState {
  final String message;

  OrderErrorState(this.message);
}