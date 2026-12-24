
abstract class EmployerDetailsState {}

class EmployerDetailsInitialState extends EmployerDetailsState {}

class EmployerOrdersLoadingState extends EmployerDetailsState {}

class EmployerOrdersSuccessState extends EmployerDetailsState {
  final List<Map<String, dynamic>> orders;

  EmployerOrdersSuccessState(this.orders);

  int get ordersCount => orders.length;
}

class EmployerOrdersErrorState extends EmployerDetailsState {
  final String message;

  EmployerOrdersErrorState(this.message);
}

class EmployerSalaryItemsLoadingState extends EmployerDetailsState {}

class EmployerSalaryItemsSuccessState extends EmployerDetailsState {
  final List<Map<String, dynamic>> salaryItems;

  EmployerSalaryItemsSuccessState(this.salaryItems);
}

class EmployerSalaryItemsErrorState extends EmployerDetailsState {
  final String message;

  EmployerSalaryItemsErrorState(this.message);
}
