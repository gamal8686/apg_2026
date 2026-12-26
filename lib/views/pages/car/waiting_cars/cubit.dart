import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'state.dart';

class WaitingCarsCubit extends Cubit<WaitingCarsState> {
  WaitingCarsCubit() : super(const WaitingCarsState()) {
    getWaitingCars();
  }

  final supabase = Supabase.instance.client;

  bool _isPermissionError(Object error) {
    final value = error.toString().toLowerCase();

    return value.contains('42501') ||
        value.contains('permission denied') ||
        value.contains('permission') ||
        value.contains('forbidden') ||
        value.contains('not authorized') ||
        value.contains('not allowed') ||
        value.contains('not permitted') ||
        value.contains('insufficient privilege') ||
        value.contains('row-level security') ||
        value.contains('rls') ||
        value.contains('ليس لديك صلاحية') ||
        value.contains('لا تملك صلاحية') ||
        value.contains('غير مصرح') ||
        value.contains('غير مسموح') ||
        value.contains('صلاحية');
  }

  String _friendlyError(Object error) {
    if (_isPermissionError(error)) {
      return 'حسابك لا يملك الصلاحية المطلوبة لتنفيذ هذا الإجراء.';
    }
    return error.toString();
  }

  Future<bool> deleteWaitingCar(int carId) async {
    return performAction(
      carId: carId,
      functionName: 'delete_waiting_car',
    );
  }

  Future<void> getWaitingCars() async {
    try {
      emit(state.copyWith(
        isLoading: true,
        clearError: true,
      ));

      final carsResponse = await supabase
          .from('waiting_cars')
          .select()
          .order('moved_at', ascending: false);

      final itemsResponse = await supabase
          .from('waiting_car_items')
          .select()
          .order('created_at', ascending: true);

      final loadedCars = List<Map<String, dynamic>>.from(carsResponse);
      final loadedItems = List<Map<String, dynamic>>.from(itemsResponse);

      final Map<int, List<Map<String, dynamic>>> groupedItems = {};

      for (final item in loadedItems) {
        final carId = (item['waiting_car_id'] as num).toInt();

        groupedItems.putIfAbsent(carId, () => []);
        groupedItems[carId]!.add(item);
      }

      emit(state.copyWith(
        cars: loadedCars,
        filteredCars: _filterList(loadedCars, ''),
        itemsByCarId: groupedItems,
        isLoading: false,
        clearError: true,
      ));
    } catch (e, stackTrace) {
      print('GET WAITING CARS ERROR: $e');
      print('STACK TRACE: $stackTrace');

      emit(state.copyWith(
        isLoading: false,
        error: _friendlyError(e),
        isPermissionError: _isPermissionError(e),
      ));
    }
  }

  List<Map<String, dynamic>> _filterList(
      List<Map<String, dynamic>> source,
      String value,
      ) {
    final query = value.trim().toLowerCase();

    if (query.isEmpty) {
      return List.from(source);
    }

    return source.where((car) {
      final company = (car['company_name'] ?? '')
          .toString()
          .toLowerCase();

      final orderNumber = (car['order_number'] ?? '')
          .toString()
          .toLowerCase();

      final address = (car['address'] ?? '')
          .toString()
          .toLowerCase();

      return company.contains(query) ||
          orderNumber.contains(query) ||
          address.contains(query);
    }).toList();
  }

  void filterCars(String value) {
    emit(state.copyWith(
      filteredCars: _filterList(state.cars, value),
    ));
  }

  Future<bool> performAction({
    required int carId,
    required String functionName,
  }) async {
    if (state.processingCars.contains(carId)) return false;

    final updatedProcessing = Set<int>.from(state.processingCars)
      ..add(carId);

    emit(state.copyWith(
      processingCars: updatedProcessing,
      clearError: true,
    ));

    try {
      await supabase.rpc(
        functionName,
        params: {
          'p_waiting_car_id': carId,
        },
      );

      final remainingProcessing = Set<int>.from(state.processingCars)
        ..remove(carId);

      emit(state.copyWith(
        processingCars: remainingProcessing,
      ));

      await getWaitingCars();

      return true;
    } catch (e, stackTrace) {
      print('WAITING CAR ACTION ERROR ($functionName): $e');
      print('STACK TRACE: $stackTrace');

      final remainingProcessing = Set<int>.from(state.processingCars)
        ..remove(carId);

      emit(state.copyWith(
        processingCars: remainingProcessing,
        error: _friendlyError(e),
        isPermissionError: _isPermissionError(e),
      ));

      return false;
    }
  }
}
