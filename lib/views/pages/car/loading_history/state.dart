
class LoadingHistoryState {
  final int selectedMonth;
  final int selectedYear;
  final DateTime? expandedDate;

  final bool isLoading;
  final String? errorMessage;

  final List<Map<String, dynamic>> cars;
  final Map<int, List<Map<String, dynamic>>> itemsByCarId;

  const LoadingHistoryState({
    required this.selectedMonth,
    required this.selectedYear,
    this.expandedDate,
    this.isLoading = false,
    this.errorMessage,
    this.cars = const [],
    this.itemsByCarId = const {},
  });

  LoadingHistoryState copyWith({
    int? selectedMonth,
    int? selectedYear,
    DateTime? expandedDate,
    bool clearExpandedDate = false,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
    List<Map<String, dynamic>>? cars,
    Map<int, List<Map<String, dynamic>>>? itemsByCarId,
  }) {
    return LoadingHistoryState(
      selectedMonth: selectedMonth ?? this.selectedMonth,
      selectedYear: selectedYear ?? this.selectedYear,
      expandedDate: clearExpandedDate
          ? null
          : expandedDate ?? this.expandedDate,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError
          ? null
          : errorMessage ?? this.errorMessage,
      cars: cars ?? this.cars,
      itemsByCarId: itemsByCarId ?? this.itemsByCarId,
    );
  }
}
