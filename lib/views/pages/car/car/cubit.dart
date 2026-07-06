import 'dart:async';

import 'package:company_apg_2026/views/pages/car/car/state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'model.dart';

class CarCubit extends Cubit<CarState> {
  CarCubit() : super(CarInitialState()) {
    getCars();
  }

  List<CarModel> car = [];

  Future<void> getCars() async {
    try {
      emit(CarLoadingState());
      final data = await Supabase.instance.client.from('car').select();
      car = data.map((e) => CarModel.fromJson(e)).toList();
      emit(CarSuccessState(car));
    } catch (e) {

      emit(CarErrorState(e.toString()));
    }
  }

  Future<void> deleteCar(int carId) async {
    try {
      emit(CarLoadingState());
      final resp = await Supabase.instance.client
          .from('car')
          .delete()
          .eq('id', carId);

      await getCars();
      emit(CarSuccessState(car));
    } catch (e) {
      emit(CarErrorState(e.toString()));
    }
  }
}
