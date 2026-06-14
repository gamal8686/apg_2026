abstract class CategoryState {}
class CategoryInitialState extends CategoryState {}
class CategoryLoadingState extends CategoryState {}
class CategorySuccessState extends CategoryState {}
class CategoryErrorState extends CategoryState {
  final String error;
  CategoryErrorState(this.error);
}