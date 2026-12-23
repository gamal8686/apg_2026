
import 'package:company_apg_2026/views/pages/order/order/state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../order/order/model.dart';

class OrderCubit extends Cubit<OrderState> {
  OrderCubit() : super(OrderInitialState()) {
    getOrders();
  }

  final supabase = Supabase.instance.client;

  List<OrderModel> generalOrders = [];
  List<OrderModel> departmentOrders = [];
  List<OrderModel> shiftOrders = [];
  List<OrderModel> doctorOrders = [];

  Future<void> getOrders() async {
    emit(OrderLoadingState());

    try {
      final response = await supabase
          .from('orders')
          .select()
          .order('created_at', ascending: false);

      final allOrders = (response as List)
          .map((e) => OrderModel.fromJson(e))
          .toList();

      generalOrders = allOrders
          .where((order) => order.targetType == 'company')
          .toList();

      departmentOrders = allOrders
          .where((order) => order.targetType == 'department')
          .toList();

      shiftOrders = allOrders
          .where((order) => order.targetType == 'shift')
          .toList();

      doctorOrders = allOrders
          .where((order) => order.targetType == 'employee')
          .toList();

      emit(OrderSuccessState());
    } catch (e) {
      emit(OrderErrorState(e.toString()));
    }
  }
}
