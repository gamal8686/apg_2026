
abstract class DetailsCarState {}

class DetailsCarInitialState extends DetailsCarState {}

class DetailsCarLoadingState extends DetailsCarState {}

class DetailsCarSuccessState extends DetailsCarState {
  final List<dynamic> items;

  DetailsCarSuccessState(this.items);
}

class DetailsCarErrorState extends DetailsCarState {
  final String error;

  DetailsCarErrorState(this.error);
}
