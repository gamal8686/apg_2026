
import 'package:company_apg_2026/views/pages/car/car/state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'model.dart';

class CarCubit extends Cubit<CarState> {
  CarCubit() : super(CarInitialState()) {
    getCars();
  }

  final supabase = Supabase.instance.client;

  List<CarModel> car = [];

  Map<int, List<DetailsCarModel>> carItemsById = {};

  // عدد السيارات المضافة خلال يوم التشغيل الحالي
  int addedTodayCount = 0;

  // عدد السيارات التي تم تحميلها خلال يوم التشغيل الحالي
  int loadedTodayCount = 0;

  // العربيات التي تم تحميلها من القائمة الحالية
  List<CarModel> get loadedCars =>
      car.where((element) => element.status == 'loaded').toList();

  // العربيات التي لم يتم تحميلها
  List<CarModel> get waitingCars =>
      car.where((element) => element.status == 'waiting').toList();

  // تحديد يوم التشغيل من الساعة 8 صباحاً إلى 8 صباحاً في اليوم التالي
  DateTime get loadingDayStart {
    final now = DateTime.now();

    DateTime start = DateTime(
      now.year,
      now.month,
      now.day,
      8,
    );

    if (now.isBefore(start)) {
      start = start.subtract(const Duration(days: 1));
    }

    return start;
  }

  // جلب بيانات العربيات والأصناف وعدد الإضافات والتحميلات اليومية
  Future<void> getCars() async {
    try {
      emit(CarLoadingState());

      // STEP 1: جلب العربيات
      final data = await supabase
          .from('car')
          .select()
          .order('created_at', ascending: false);

      car = data.map((e) => CarModel.fromJson(e)).toList();

      // STEP 2: جلب أصناف العربيات
      final itemsResponse = await supabase
          .from('car_items')
          .select()
          .order('created_at', ascending: true);

      final loadedItems =
      List<Map<String, dynamic>>.from(itemsResponse);

      final Map<int, List<DetailsCarModel>> groupedItems = {};

      for (final item in loadedItems) {
        final carId = (item['car_id'] as num).toInt();

        groupedItems.putIfAbsent(carId, () => []);

        groupedItems[carId]!.add(
          DetailsCarModel.fromJson(item),
        );
      }

      carItemsById = groupedItems;

      // STEP 3: حساب يوم التشغيل من الساعة 8 صباحاً
      final start = loadingDayStart;
      final end = start.add(const Duration(days: 1));

      final startUtc = start.toUtc().toIso8601String();
      final endUtc = end.toUtc().toIso8601String();

      // STEP 4: حساب السيارات المضافة اليوم من created_at
      addedTodayCount = car.where((element) {
        return !element.createdAt.isBefore(start) &&
            element.createdAt.isBefore(end);
      }).length;

      // STEP 5: جلب عدد السيارات المحملة من وقت التحميل الفعلي
      final loadedData = await supabase
          .from('new_storage')
          .select('id, loaded_at')
          .gte('loaded_at', startUtc)
          .lt('loaded_at', endUtc);

      loadedTodayCount = loadedData.length;

      emit(CarSuccessState(car));
    } catch (e, stackTrace) {
      print('ERROR: $e');
      print('STACK TRACE: $stackTrace');

      emit(CarErrorState(e.toString()));
    }
  }

  // جلب أصناف عربية معينة
  List<DetailsCarModel> getItemsForCar(int carId) {
    return carItemsById[carId] ?? [];
  }

  // نقل العربية وأصنافها إلى التخزين الجديد
  Future<void> moveCarToStorage(int carId) async {
    try {
      emit(CarLoadingState());

      await supabase.rpc(
        'move_car_to_new_storage',
        params: {
          'p_car_id': carId,
        },
      );

      // إعادة تحميل البيانات وتحديث العدادات
      await getCars();
    } catch (e) {
      emit(CarErrorState(e.toString()));
    }
  }

  // نقل العربية وأصنافها إلى جدول السيارات المنتظرة
  Future<void> moveCarToWaiting(int carId) async {
    try {
      emit(CarLoadingState());

      await supabase.rpc(
        'move_car_to_waiting',
        params: {
          'p_car_id': carId,
        },
      );

      await getCars();
    } catch (e) {
      emit(CarErrorState(e.toString()));
    }
  }

  // حذف عربية
  Future<void> deleteCar(int carId) async {
    try {
      await supabase
          .from('car')
          .delete()
          .eq('id', carId);

      await getCars();
    } catch (e) {
      emit(CarErrorState(e.toString()));
    }
  }
}
