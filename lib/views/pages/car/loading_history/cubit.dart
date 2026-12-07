
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../car/model.dart';
import 'state.dart';

class LoadingHistoryCubit extends Cubit<LoadingHistoryState> {
  LoadingHistoryCubit()
      : super(
    LoadingHistoryState(
      selectedMonth: DateTime.now().month,
      selectedYear: DateTime.now().year,
    ),
  );

  final supabase = Supabase.instance.client;

  Future<void> initializeDateLocale() async {
    await initializeDateFormatting('ar', null);
  }

  // جلب التحميلات الفعلية من جدول التخزين الجديد
  Future<void> getCars() async {
    try {
      emit(state.copyWith(
        isLoading: true,
        clearError: true,
        clearExpandedDate: true,
        cars: [],
        itemsByCarId: {},
      ));

      final startDate = DateTime(
        state.selectedYear,
        state.selectedMonth,
        1,
      );

      final endDate = DateTime(
        state.selectedYear,
        state.selectedMonth + 1,
        1,
      );

      final data = await supabase
          .from('new_storage')
          .select()
          .eq('status', 'loaded')
          .gte('created_at', startDate.toIso8601String())
          .lt('created_at', endDate.toIso8601String())
          .order('created_at', ascending: false);

      emit(state.copyWith(
        cars: List<Map<String, dynamic>>.from(data),
        itemsByCarId: {},
        isLoading: false,
      ));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
      ));
    }
  }

  // تغيير الشهر
  void changeMonth(int month) {
    emit(state.copyWith(
      selectedMonth: month,
      clearExpandedDate: true,
    ));

    getCars();
  }

  // تغيير السنة
  void changeYear(int year) {
    emit(state.copyWith(
      selectedYear: year,
      clearExpandedDate: true,
    ));

    getCars();
  }

  // فتح أو إغلاق تفاصيل يوم معين
  Future<void> toggleDate(DateTime date) async {
    final isExpanded = state.expandedDate != null &&
        state.expandedDate!.year == date.year &&
        state.expandedDate!.month == date.month &&
        state.expandedDate!.day == date.day;

    if (isExpanded) {
      emit(state.copyWith(clearExpandedDate: true));
      return;
    }

    emit(state.copyWith(
      expandedDate: date,
      isLoading: true,
      clearError: true,
    ));

    try {
      // تحميلات اليوم المحدد
      final dayCars = state.cars.where((car) {
        final createdAt = DateTime.tryParse(
          car['created_at']?.toString() ?? '',
        );

        return createdAt != null &&
            createdAt.year == date.year &&
            createdAt.month == date.month &&
            createdAt.day == date.day;
      }).toList();

      if (dayCars.isEmpty) {
        emit(state.copyWith(isLoading: false));
        return;
      }

      // استخراج أرقام التخزين
      final storageIds = dayCars
          .map((car) => (car['id'] as num).toInt())
          .toList();

      // جلب الأصناف من جدول التخزين الجديد
      final itemsData = await supabase
          .from('new_storage_items')
          .select()
          .inFilter('storage_id', storageIds)
          .order('id', ascending: true);

      final items =
      List<Map<String, dynamic>>.from(itemsData);

      // تجميع الأصناف حسب رقم التخزين
      final Map<int, List<Map<String, dynamic>>> groupedItems = {};

      for (final item in items) {
        final storageId =
        (item['storage_id'] as num).toInt();

        groupedItems.putIfAbsent(storageId, () => []);
        groupedItems[storageId]!.add(item);
      }

      emit(state.copyWith(
        itemsByCarId: {
          ...state.itemsByCarId,
          ...groupedItems,
        },
        isLoading: false,
      ));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
      ));
    }
  }
}
