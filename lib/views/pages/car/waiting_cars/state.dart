
class WaitingCarsState {
  final bool isLoading;
  final String? error;
  final List<Map<String, dynamic>> cars;
  final List<Map<String, dynamic>> filteredCars;
  final Map<int, List<Map<String, dynamic>>> itemsByCarId;
  final Set<int> processingCars;

  const WaitingCarsState({
    this.isLoading = false,
    this.error,
    this.cars = const [],
    this.filteredCars = const [],
    this.itemsByCarId = const {},
    this.processingCars = const {},
  });

  WaitingCarsState copyWith({
    bool? isLoading,
    String? error,
    bool clearError = false,
    List<Map<String, dynamic>>? cars,
    List<Map<String, dynamic>>? filteredCars,
    Map<int, List<Map<String, dynamic>>>? itemsByCarId,
    Set<int>? processingCars,
  }) {
    return WaitingCarsState(
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : error ?? this.error,
      cars: cars ?? this.cars,
      filteredCars: filteredCars ?? this.filteredCars,
      itemsByCarId: itemsByCarId ?? this.itemsByCarId,
      processingCars: processingCars ?? this.processingCars,
    );
  }
}
