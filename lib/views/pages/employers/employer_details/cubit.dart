
import 'dart:async';

import 'package:expansion_tile_card/expansion_tile_card.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'state.dart';

class EmployerDetailsCubit extends Cubit<EmployerDetailsState> {
  EmployerDetailsCubit() : super(EmployerDetailsInitialState());

  final ScrollController scrollController = ScrollController();

  final GlobalKey<ExpansionTileCardState> holidayKey = GlobalKey();
  final GlobalKey<ExpansionTileCardState> penaltiesKey = GlobalKey();
  final GlobalKey<ExpansionTileCardState> salaryKey = GlobalKey();
  final GlobalKey<ExpansionTileCardState> order = GlobalKey();

  final SupabaseClient _supabase = Supabase.instance.client;

  StreamSubscription<List<Map<String, dynamic>>>? _ordersSubscription;

  List<Map<String, dynamic>> employeeOrders = [];

  bool ordersLoading = false;
  String? ordersError;

  Future<void> loadEmployeeOrders(int employeeId) async {
    await _ordersSubscription?.cancel();

    ordersLoading = true;
    ordersError = null;

    emit(EmployerOrdersLoadingState());

    try {
      final ordersStream = _supabase
          .from('orders')
          .stream(primaryKey: ['id'])
          .eq('employee_id', employeeId)
          .order('created_at', ascending: false);

      _ordersSubscription = ordersStream.listen(
            (rows) {
          final now = DateTime.now().toUtc();

          employeeOrders = rows.where((item) {
            if (item['target_type'] != 'employee') {
              return false;
            }

            final expiresAt = item['expires_at'];

            if (expiresAt == null) {
              return true;
            }

            final expiryDate = DateTime.tryParse(
              expiresAt.toString(),
            );

            if (expiryDate == null) {
              return false;
            }

            return expiryDate.isAfter(now);
          }).toList();

          employeeOrders.sort((a, b) {
            final dateA = DateTime.tryParse(
              a['created_at']?.toString() ?? '',
            ) ??
                DateTime.fromMillisecondsSinceEpoch(0);

            final dateB = DateTime.tryParse(
              b['created_at']?.toString() ?? '',
            ) ??
                DateTime.fromMillisecondsSinceEpoch(0);

            return dateB.compareTo(dateA);
          });

          ordersLoading = false;
          ordersError = null;

          emit(EmployerOrdersSuccessState(employeeOrders));
        },
        onError: (error) {
          ordersLoading = false;
          ordersError = error.toString();

          emit(EmployerOrdersErrorState(error.toString()));
        },
      );
    } catch (error) {
      ordersLoading = false;
      ordersError = error.toString();

      emit(EmployerOrdersErrorState(error.toString()));
    }
  }

  @override
  Future<void> close() async {
    await _ordersSubscription?.cancel();
    scrollController.dispose();

    return super.close();
  }
}

// ==========================================
// حالات الراتب المستقلة
// ==========================================

abstract class EmployerSalaryState {}

class EmployerSalaryInitialState extends EmployerSalaryState {}

class EmployerSalaryLoadingState extends EmployerSalaryState {}

class EmployerSalarySuccessState extends EmployerSalaryState {}

class EmployerSalaryErrorState extends EmployerSalaryState {
  final String message;

  EmployerSalaryErrorState(this.message);
}

// ==========================================
// Cubit الراتب مع Supabase Realtime
// ==========================================

class EmployerSalaryCubit extends Cubit<EmployerSalaryState> {
  EmployerSalaryCubit() : super(EmployerSalaryInitialState());

  final SupabaseClient _supabase = Supabase.instance.client;

  List<Map<String, dynamic>> salary = [];

  List<Map<String, dynamic>> salaryItems = [];

  Map<String, String> salaryItemTypes = {};

  RealtimeChannel? _salaryChannel;

  Timer? _refreshTimer;

  int? _employeeId;

  bool _isLoadingInitially = false;

  // ==========================================
  // تحميل الراتب والاشتراك في Realtime
  // ==========================================

  Future<void> loadSalary(int employeeId) async {
    if (_isLoadingInitially) return;

    _isLoadingInitially = true;
    _employeeId = employeeId;

    emit(EmployerSalaryLoadingState());

    try {
      // الاشتراك في التغييرات أولاً
      _subscribeToSalaryChanges(employeeId);

      // تحميل البيانات أول مرة
      await _fetchSalaryData(
        employeeId,
        loadTypes: true,
      );

      if (!isClosed) {
        debugPrint('Salary loaded successfully');
        debugPrint('Salary item types: $salaryItemTypes');

        emit(EmployerSalarySuccessState());
      }
    } catch (error) {
      debugPrint('loadSalary error: $error');

      if (!isClosed) {
        emit(EmployerSalaryErrorState(error.toString()));
      }
    } finally {
      _isLoadingInitially = false;
    }
  }

  // ==========================================
  // قراءة البيانات من Supabase
  // ==========================================

  Future<void> _fetchSalaryData(
      int employeeId, {
        bool loadTypes = false,
      }) async {
    // الراتب الأساسي
    final salaryResponse = await _supabase
        .from('salary_details')
        .select('id, employee_id, employee_name, total_salary')
        .eq('employee_id', employeeId)
        .maybeSingle();

    salary = salaryResponse == null
        ? []
        : [Map<String, dynamic>.from(salaryResponse)];

    // بنود الراتب
    final itemsResponse = await _supabase
        .from('salary_items')
        .select()
        .eq('employee_id', employeeId)
        .maybeSingle();

    salaryItems = itemsResponse == null
        ? []
        : [Map<String, dynamic>.from(itemsResponse)];

    // التصنيفات: نحتاج تحميلها عند فتح الصفحة
    if (loadTypes) {
      final typesResponse = await _supabase.rpc(
        'get_salary_item_types',
      );

      salaryItemTypes = {
        for (final item in typesResponse)
          item['column_name'].toString():
          item['item_type'].toString().toLowerCase().trim(),
      };
    }
  }

  // ==========================================
  // الاشتراك في تغييرات الراتب
  // ==========================================

  void _subscribeToSalaryChanges(int employeeId) {
    // إلغاء أي اشتراك سابق
    if (_salaryChannel != null) {
      _supabase.removeChannel(_salaryChannel!);
      _salaryChannel = null;
    }

    final channel = _supabase.channel(
      'employee-salary-$employeeId',
    );

    // مراقبة جدول الراتب الأساسي
    channel.onPostgresChanges(
      event: PostgresChangeEvent.all,
      schema: 'public',
      table: 'salary_details',
      filter: PostgresChangeFilter(
        type: PostgresChangeFilterType.eq,
        column: 'employee_id',
        value: employeeId,
      ),
      callback: (payload) {
        debugPrint(
          'Realtime: salary_details changed',
        );

        _scheduleSalaryRefresh();
      },
    );

    // مراقبة جدول بنود الراتب
    channel.onPostgresChanges(
      event: PostgresChangeEvent.all,
      schema: 'public',
      table: 'salary_items',
      filter: PostgresChangeFilter(
        type: PostgresChangeFilterType.eq,
        column: 'employee_id',
        value: employeeId,
      ),
      callback: (payload) {
        debugPrint(
          'Realtime: salary_items changed',
        );

        _scheduleSalaryRefresh();
      },
    );

    _salaryChannel = channel;

    channel.subscribe((status, error) {
      debugPrint('Salary Realtime status: $status');

      if (error != null) {
        debugPrint('Salary Realtime error: $error');
      }
    });
  }

  // ==========================================
  // تأخير بسيط لتجميع التغييرات المتتالية
  // ==========================================

  void _scheduleSalaryRefresh() {
    _refreshTimer?.cancel();

    _refreshTimer = Timer(
      const Duration(milliseconds: 300),
          () {
        _refreshSalarySilently();
      },
    );
  }

  // ==========================================
  // تحديث صامت بدون شاشة تحميل
  // ==========================================

  Future<void> _refreshSalarySilently() async {
    if (isClosed || _employeeId == null) return;

    try {
      await _fetchSalaryData(_employeeId!);

      if (!isClosed) {
        debugPrint('Salary updated automatically');

        // إعادة بناء كارت الراتب بدون Loading
        emit(EmployerSalarySuccessState());
      }
    } catch (error) {
      debugPrint('Realtime salary refresh error: $error');
    }
  }

  // ==========================================
  // إغلاق الاشتراك عند الخروج من الصفحة
  // ==========================================

  @override
  Future<void> close() async {
    _refreshTimer?.cancel();

    if (_salaryChannel != null) {
      await _supabase.removeChannel(_salaryChannel!);
      _salaryChannel = null;
    }

    return super.close();
  }
}
