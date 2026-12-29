import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../car/car/view.dart';
import '../employers/employer/view.dart';
import '../order/order/view.dart';
import '../order/order_type/view.dart';
import '../products/product/view.dart';
import '../category/view.dart' as category;
class HomepageCubit extends Cubit<HomePageState> {
  HomepageCubit({this.initialIndex = 0})
    : currentIndex = 0,
      super(HomePageInitialState()) {
    loadAccess();
  }

  final int initialIndex;
  int currentIndex;

  bool isAccessLoaded = false;
  bool isFullAccess = false;
  bool canSendInstructions = false;

  // الأقسام المسموح لها بإرسال التعليمات.
  static const Set<int> instructionSenderDepartmentIds = {
    14, // مهندسين
    15, // مدير وردية ب
    16, // مدير وردية أ
    17, // مدير وردية ج
    18, // مدير وردية د
    19, // رئيس قطاع الإنتاج
    20, // رئيس القطاع الإداري
    21, // رئيس قطاع المخازن
    22, // رئيس قطاع الأمن الإداري
    23, // رئيس قطاع الجراج
    24, // رئيس قطاع الأمن الصناعي
    25, // رئيس قطاع الصيانة
    26, // رئيس قطاع الجودة
  };

  final List<Model> list = [
    Model(category.CategoryPage()),
    Model(ProductPage()),
    Model(CarView()),
    Model(EmployerView()),
    Model(OrderPage()),
    Model(const OrderTypeView()),
  ];

  List<int> get visiblePageIndices {
    if (isFullAccess) {
      final pages = [0, 1, 2, 3, 4];

      if (canSendInstructions) {
        pages.add(5);
      }

      return pages;
    }

    final pages = [0, 3, 4];

    if (canSendInstructions) {
      pages.add(5);
    }

    return pages;
  }

  bool canOpenPage(int index) {
    return visiblePageIndices.contains(index);
  }

  Future<void> loadAccess() async {
    try {
      final client = Supabase.instance.client;
      final user = client.auth.currentUser;

      if (user == null) {
        isFullAccess = false;
        canSendInstructions = false;
        return;
      }

      // فحص قسم الموظف.
      final employee = await client
          .from('employees')
          .select('department_id')
          .eq('user_id', user.id)
          .maybeSingle();

      final departmentId = int.tryParse(
        employee?['department_id']?.toString() ?? '',
      );

      // صلاحية إرسال التعليمات للمديرين ورؤساء القطاعات والمهندسين.
      canSendInstructions =
          departmentId != null &&
          instructionSenderDepartmentIds.contains(departmentId);

      // المنتج النهائي له كل الصلاحيات.
      if (departmentId == 1) {
        isFullAccess = true;
      } else {
        // فحص صلاحية أدمن النظام.
        try {
          final admin = await client
              .from('system_admins')
              .select('id')
              .eq('user_id', user.id)
              .maybeSingle();

          isFullAccess = admin != null;
        } catch (e) {
          debugPrint('CHECK ADMIN ACCESS ERROR: $e');
          isFullAccess = false;
        }
      }

      debugPrint('HOME DEPARTMENT ID: $departmentId');
      debugPrint('HOME FULL ACCESS: $isFullAccess');
      debugPrint('HOME CAN SEND INSTRUCTIONS: $canSendInstructions');
    } catch (e) {
      debugPrint('LOAD HOME ACCESS ERROR: $e');
      isFullAccess = false;
      canSendInstructions = false;
    } finally {
      isAccessLoaded = true;

      if (canOpenPage(initialIndex)) {
        currentIndex = initialIndex;
      } else {
        currentIndex = 0;
      }

      if (!isClosed) {
        emit(HomePageChangeBottomNavState());
      }
    }
  }

  void changeIndex(int index) {
    if (!isAccessLoaded || !canOpenPage(index)) {
      return;
    }

    currentIndex = index;
    emit(HomePageChangeBottomNavState());
  }
}

class Model {
  final Widget page;

  Model(this.page);
}

abstract class HomePageState {}

class HomePageInitialState extends HomePageState {}

class HomePageLoadingState extends HomePageState {}

class HomePageSuccessState extends HomePageState {}

class HomePageChangeBottomNavState extends HomePageState {}

class HomePageErrorState extends HomePageState {
  final String error;

  HomePageErrorState(this.error);
}
