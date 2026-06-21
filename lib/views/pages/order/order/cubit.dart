import 'package:company_apg_2026/views/pages/order/order/state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../order/order/model.dart';

class OrderCubit extends Cubit<OrderState> {
  OrderCubit() : super(OrderInitialState()) {
    Future.delayed(Duration.zero, () async {
      await  getShifts();
      await getOrdersByShift();
    });
  }
  void changeIndex(int index) {
    selectedIndex = index;
    getOrdersByShift();
    emit(OrderSuccessState());
  }
  int selectedIndex = 0;
  List<Shift> shifts = [];
  List<OrderModel> orders = [];

  Future<void> getShifts() async {
    final response = await Supabase.instance.client.from('shifts').select();

    shifts = (response as List).map((e) => Shift.fromJson(e)).toList();
    emit(OrderSuccessState());
  }
  Future<void> getOrdersByShift() async {
    final shiftId = shifts[selectedIndex].id;

    final response = await Supabase.instance.client
        .from('orders')
        .select()
        .eq('shift_id', shiftId);

    orders = (response as List)
        .map((e) => OrderModel.fromJson(e))
        .toList();

    emit(OrderSuccessState());
  }
}
