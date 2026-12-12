
import 'package:company_apg_2026/views/pages/products/product/state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'model.dart';

class ProductCubit extends Cubit<ProductState> {
  ProductCubit() : super(ProductInitialState()) {
    init();
  }

  final supabase = Supabase.instance.client;
  bool _refreshRequested = false;
  RealtimeChannel? _channel;

  final List<GlassProductModel> data = [];
  List<GlassProductModel> filteredData = [];

  String _searchValue = '';

  bool _isClosed = false;
  bool _isFetching = false;

  void init() {
    // جلب المنتجات أول مرة
    getProduct();

    // الاشتراك في تغييرات جدول المنتجات
    _channel = supabase
        .channel('glass_products_realtime')
        .onPostgresChanges(
      event: PostgresChangeEvent.all,
      schema: 'public',
      table: 'glass_products',
      callback: (payload) {
        print('🔔 GLASS PRODUCTS CHANGE RECEIVED');
        print('Event: ${payload.eventType}');
        print('New Record: ${payload.newRecord}');
        print('Old Record: ${payload.oldRecord}');

        getProduct(showLoading: false);
      },
    )
        .subscribe((status, error) {
      print('📡 Realtime Status: $status');

      if (error != null) {
        print('❌ Realtime Error: $error');
      }
    });
  }

  Future<void> getProduct({
    bool showLoading = true,
  }) async {
    if (_isClosed) return;

    // لو فيه طلب شغال، نسجل إن فيه تحديث جديد مطلوب
    if (_isFetching) {
      _refreshRequested = true;
      return;
    }

    _isFetching = true;

    try {
      if (showLoading) {
        emit(ProductLoadingState());
      }

      do {
        _refreshRequested = false;

        final response = await supabase
            .from('glass_products')
            .select();

        if (_isClosed) return;

        data
          ..clear()
          ..addAll(
            response.map(
                  (e) => GlassProductModel.fromJson(e),
            ),
          );
        print('========== PRODUCT DEBUG ==========');

        for (final product in data) {
          print(
            'Product: ${product.name} | '
                'Bottles Per Pallet: ${product.bottlesPerPallet} | '
                'Pallet Balance: ${product.palletBalance}',
          );
        }

        print('===================================');
        _applySearch();

        emit(ProductSuccessState());

        print('✅ Products Updated: ${data.length}');
        print('📦 Pallet Balances: ${data.map((e) => e.palletBalance).toList()}');

      } while (_refreshRequested && !_isClosed);

    } catch (e) {
      if (!_isClosed) {
        print('❌ Get Products Error: $e');
        emit(ProductErrorState(e.toString()));
      }
    } finally {
      _isFetching = false;
    }
  }

  void searchProduct(String value) {
    if (_isClosed) return;

    _searchValue = value.trim();
    _applySearch();

    emit(ProductSuccessState());
  }

  void _applySearch() {
    if (_searchValue.isEmpty) {
      filteredData = List.from(data);
    } else {
      filteredData = data.where((product) {
        return product.weight?.trim() == _searchValue;
      }).toList();
    }
  }

  @override
  Future<void> close() async {
    _isClosed = true;

    if (_channel != null) {
      await supabase.removeChannel(_channel!);
      _channel = null;
    }

    return super.close();
  }
}
