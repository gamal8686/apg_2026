abstract class ItemsManagementState {}

class ItemsManagementInitialState extends ItemsManagementState {}

class ItemsManagementLoadingState extends ItemsManagementState {}

class ItemsManagementSuccessState extends ItemsManagementState {
  final List<Map<String, dynamic>> products;
  final Map<String, int> pendingChanges;

  ItemsManagementSuccessState({
    required this.products,
    required this.pendingChanges,
  });
}

class ItemsManagementErrorState extends ItemsManagementState {
  final String error;

  ItemsManagementErrorState(this.error);
}