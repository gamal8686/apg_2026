
import 'package:company_apg_2026/views/pages/car/details_car/model.dart';
import 'package:company_apg_2026/views/pages/car/details_car/state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DetailsCarCubit extends Cubit<DetailsCarState> {
  DetailsCarCubit() : super(DetailsCarInitialState());

  List<DetailsCarModel> items = [];

  Future<void> getData(int carId) async {
    try {
      emit(DetailsCarLoadingState());

      final data = await Supabase.instance.client
          .from('car_items')
          .select()
          .eq('car_id', carId)
          .order('id', ascending: true);

      items = data
          .map<DetailsCarModel>((e) => DetailsCarModel.fromJson(e))
          .toList();

      emit(DetailsCarSuccessState(items));
    } catch (e) {
      emit(DetailsCarErrorState(e.toString()));
    }
  }
}
