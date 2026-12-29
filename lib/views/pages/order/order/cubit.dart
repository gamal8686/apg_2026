
import 'package:company_apg_2026/views/pages/order/order/state.dart';
import 'package:flutter/cupertino.dart';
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
  List<OrderModel> employeeOrders = [];
  List<OrderModel> doctorOrders = [];

  Future<void> getOrders() async {
    emit(OrderLoadingState());

    try {
      // التأكد من المستخدم الحالي.
      final user = supabase.auth.currentUser;

      if (user == null) {
        throw Exception('لا يوجد مستخدم مسجل الدخول');
      }

      // جلب رقم الموظف المرتبط بحساب المستخدم الحالي.
      final employeeData = await supabase
          .from('employees')
          .select('id')
          .eq('user_id', user.id)
          .maybeSingle();

      final currentEmployeeId =
      (employeeData?['id'] as num?)?.toInt();

      // جلب التعليمات.
      final response = await supabase
          .from('orders')
          .select()
          .order('created_at', ascending: false);

      final allOrders = (response as List)
          .map((e) => OrderModel.fromJson(e))
          .toList();

      debugPrint('========== ORDERS DEBUG ==========');
      debugPrint('CURRENT USER: ${user.id}');
      debugPrint('CURRENT EMPLOYEE ID: $currentEmployeeId');
      debugPrint('TOTAL ORDERS: ${allOrders.length}');

      // تعليمات الشركة العامة.
      generalOrders = allOrders
          .where((order) => order.targetType == 'company')
          .toList();

      // تعليمات الأقسام.
      departmentOrders = allOrders
          .where((order) => order.targetType == 'department')
          .toList();

      // تعليمات الورديات.
      shiftOrders = allOrders
          .where((order) => order.targetType == 'shift')
          .toList();

      // جلب الرسائل الخاصة الموجهة للموظف الحالي فقط.
      final myEmployeeOrders = currentEmployeeId == null
          ? <OrderModel>[]
          : allOrders.where((order) {
        return order.targetType == 'employee' &&
            order.employeeId == currentEmployeeId;
      }).toList();

      // تعليمات الدكتور الموجهة لهذا الموظف.
      doctorOrders = myEmployeeOrders
          .where((order) => order.senderType == 'doctor')
          .toList();

      // التعليمات الخاصة المرسلة من موظفين آخرين.
      employeeOrders = myEmployeeOrders
          .where((order) => order.senderType == 'employee')
          .toList();

      debugPrint(
        'GENERAL ORDER IDS: ${generalOrders.map((e) => e.id).toList()}',
      );

      debugPrint(
        'DOCTOR ORDER IDS: ${doctorOrders.map((e) => e.id).toList()}',
      );

      debugPrint(
        'EMPLOYEE ORDER IDS: ${employeeOrders.map((e) => e.id).toList()}',
      );

      debugPrint(
        'OLD ORDERS WITHOUT SENDER TYPE: ${myEmployeeOrders.where((e) => e.senderType.isEmpty).map((e) => e.id).toList()}',
      );

      emit(OrderSuccessState());
    } catch (e) {
      debugPrint('GET ORDERS ERROR: $e');
      emit(OrderErrorState(e.toString()));
    }
  }
}
