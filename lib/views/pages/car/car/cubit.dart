
import 'dart:async';

import 'package:company_apg_2026/views/pages/car/car/state.dart';
import 'package:company_apg_2026/views/pages/car/details_car/model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'model.dart';

class CarCubit extends Cubit<CarState> {
  CarCubit() : super(CarInitialState()) {
    getCars();
  }

  final supabase = Supabase.instance.client;

  List<CarModel> car = [];

  // تخزين أصناف كل عربية حسب رقمها
  Map<int, List<DetailsCarModel>> carItemsById = {};

  // العربيات التي تم تحميلها
  List<CarModel> get loadedCars =>
      car.where((element) => element.status == 'loaded').toList();

  // العربيات التي لم يتم تحميلها
  List<CarModel> get waitingCars =>
      car.where((element) => element.status == 'waiting').toList();

  // جلب بيانات العربيات والأصناف
  Future<void> getCars() async {
    try {
      emit(CarLoadingState());

      final data = await supabase
          .from('car')
          .select()
          .order('created_at', ascending: false);

      car = data.map((e) => CarModel.fromJson(e)).toList();

      final itemsData = await supabase
          .from('car_items')
          .select()
          .order('id', ascending: true);

      final items = itemsData
          .map((e) => DetailsCarModel.fromJson(e))
          .toList();

      carItemsById = {};

      for (final item in items) {
        carItemsById.putIfAbsent(item.carId, () => []);
        carItemsById[item.carId]!.add(item);
      }

      emit(CarSuccessState(car));
    } catch (e) {
      emit(CarErrorState(e.toString()));
    }
  }

  // جلب أصناف عربية معينة
  List<DetailsCarModel> getItemsForCar(int carId) {
    return carItemsById[carId] ?? [];
  }

  // تغيير حالة العربية
  Future<void> updateCarStatus({
    required int carId,
    required String status,
  }) async {
    try {
      await supabase
          .from('car')
          .update({'status': status})
          .eq('id', carId);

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
