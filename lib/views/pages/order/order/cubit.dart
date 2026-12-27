
import 'package:company_apg_2026/views/pages/order/order/state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'model.dart';

class OrderCubit extends Cubit<OrderState> {
  OrderCubit() : super(OrderInitialState()) {
    getOrders();
  }

  final supabase = Supabase.instance.client;

  List<OrderModel> generalOrders = [];
  List<OrderModel> departmentOrders = [];
  List<OrderModel> shiftOrders = [];

  // رسائل الموظفين المرسلة من مدير الوردية أو غير الدكتور
  List<OrderModel> employeeOrders = [];

  // رسائل الموظفين المرسلة من الدكتور فقط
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

      // جلب أسماء الدكاترة
      final doctorsResponse =
      await supabase.from('doctor').select('name');

      final doctorNames = (doctorsResponse as List)
          .map((doctor) =>
      doctor['name']?.toString().trim().toLowerCase() ?? '')
          .where((name) => name.isNotEmpty)
          .toSet();

      generalOrders = allOrders
          .where((order) => order.targetType == 'company')
          .toList();

      departmentOrders = allOrders
          .where((order) => order.targetType == 'department')
          .toList();

      shiftOrders = allOrders
          .where((order) => order.targetType == 'shift')
          .toList();

      final directEmployeeOrders = allOrders
          .where((order) => order.targetType == 'employee')
          .toList();

      // رسائل الدكتور فقط
      doctorOrders = directEmployeeOrders.where((order) {
        return doctorNames.contains(
          order.senderName.toLowerCase(),
        );
      }).toList();

      // رسائل الموظفين المرسلة من غير الدكتور
      employeeOrders = directEmployeeOrders.where((order) {
        return !doctorNames.contains(
          order.senderName.toLowerCase(),
        );
      }).toList();

      emit(OrderSuccessState());
    } catch (e) {
      emit(OrderErrorState(e.toString()));
    }
  }
}
