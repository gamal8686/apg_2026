
import 'package:company_apg_2026/views/pages/products/items_management/state.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ItemsManagementCubit extends Cubit<ItemsManagementState> {
  ItemsManagementCubit() : super(ItemsManagementInitialState());

  final SupabaseClient supabase = Supabase.instance.client;

  List<Map<String, dynamic>> products = [];

  String? _selectedProductId;

  final Map<String, int> pendingChanges = {};

  // ==========================================
  // جلب الأصناف
  // ==========================================

  Future<void> getProducts({String? productId}) async {
    if (productId != null) {
      _selectedProductId = productId.isNotEmpty ? productId : null;
    }

    if (isClosed) return;

    emit(ItemsManagementLoadingState());

    try {
      final response = _selectedProductId != null
          ? await supabase
          .from('glass_products')
          .select('id, name, weight, pallet_balance, notes')
          .eq('id', _selectedProductId!)
          .order('name')
          : await supabase
          .from('glass_products')
          .select('id, name, weight, pallet_balance, notes')
          .order('name');

      if (isClosed) return;

      products = List<Map<String, dynamic>>.from(response);

      pendingChanges.clear();

      _emitSuccess();
    } catch (e, stackTrace) {
      debugPrint('ITEMS LOAD ERROR: $e');
      debugPrint('$stackTrace');

      if (!isClosed) {
        emit(ItemsManagementErrorState(e.toString()));
      }
    }
  }

  // ==========================================
  // الرصيد الحالي
  // ==========================================

  num getCurrentBalance(Map<String, dynamic> product) {
    final id = product['id'].toString();

    final num originalBalance =
        (product['pallet_balance'] as num?) ?? 0;

    return originalBalance + (pendingChanges[id] ?? 0);
  }

  // ==========================================
  // تعديل البالتات
  // ==========================================

  void changeQuantity(String productId, int amount) {
    final index = products.indexWhere(
          (item) => item['id'].toString() == productId,
    );

    if (index == -1) return;

    final product = products[index];

    final currentBalance = getCurrentBalance(product);
    final newBalance = currentBalance + amount;

    if (newBalance < 0) return;

    final newDifference = (pendingChanges[productId] ?? 0) + amount;

    if (newDifference == 0) {
      pendingChanges.remove(productId);
    } else {
      pendingChanges[productId] = newDifference;
    }

    _emitSuccess();
  }

  // ==========================================
  // حفظ ملاحظة الصنف
  // ==========================================

  Future<bool> saveProductNote({
    required String productId,
    required String note,
  }) async {
    if (isClosed) return false;

    final cleanNote = note.trim();

    if (cleanNote.isEmpty) return false;

    try {
      debugPrint('========== NOTE SAVE STARTED ==========');
      debugPrint('PRODUCT ID: $productId');

      final response = await supabase
          .from('glass_products')
          .update({'notes': cleanNote})
          .eq('id', productId)
          .select('id, notes');

      if (response.isEmpty) {
        throw Exception('لم يتم حفظ الملاحظة. تحقق من الصلاحيات.');
      }

      final index = products.indexWhere(
            (item) => item['id'].toString() == productId,
      );

      if (index != -1) {
        products[index]['notes'] = cleanNote;
      }

      debugPrint('PRODUCT NOTE SAVED SUCCESSFULLY');

      return true;
    } catch (e, stackTrace) {
      debugPrint('SAVE NOTE ERROR: $e');
      debugPrint('$stackTrace');

      return false;
    }
  }

  // ==========================================
  // حذف ملاحظة الصنف
  // ==========================================

  Future<bool> deleteProductNote({
    required String productId,
  }) async {
    if (isClosed) return false;

    try {
      final response = await supabase
          .from('glass_products')
          .update({'notes': null})
          .eq('id', productId)
          .select('id');

      if (response.isEmpty) {
        throw Exception('لم يتم حذف الملاحظة.');
      }

      final index = products.indexWhere(
            (item) => item['id'].toString() == productId,
      );

      if (index != -1) {
        products[index]['notes'] = null;
      }

      if (!isClosed) {
        _emitSuccess();
      }

      return true;
    } catch (e, stackTrace) {
      debugPrint('DELETE NOTE ERROR: $e');
      debugPrint('$stackTrace');

      return false;
    }
  }

  // ==========================================
  // تحديث الواجهة
  // ==========================================

  void _emitSuccess() {
    if (isClosed) return;

    emit(
      ItemsManagementSuccessState(
        products: products,
        pendingChanges: Map<String, int>.from(pendingChanges),
      ),
    );
  }

  void refreshProductsView() {
    _emitSuccess();
  }

  // ==========================================
  // حفظ البالتات
  // ==========================================

  Future<bool> saveQuantities() async {
    if (pendingChanges.isEmpty || isClosed) {
      return false;
    }

    debugPrint('========== SAVE STARTED ==========');
    debugPrint('PENDING PALLETS: $pendingChanges');

    emit(ItemsManagementLoadingState());

    try {
      for (final productId in pendingChanges.keys.toList()) {
        final product = products.firstWhere(
              (item) => item['id'].toString() == productId,
        );

        final num originalBalance =
            (product['pallet_balance'] as num?) ?? 0;

        final newBalance =
            originalBalance + pendingChanges[productId]!;

        if (newBalance < 0) {
          throw Exception('لا يمكن أن يكون رصيد البالتات أقل من صفر');
        }

        final response = await supabase
            .from('glass_products')
            .update({
          'pallet_balance': newBalance,
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        })
            .eq('id', productId)
            .select('id');

        if (response.isEmpty) {
          throw Exception(
            'لم يتم تحديث المنتج $productId. تحقق من صلاحيات التعديل.',
          );
        }

        if (isClosed) return false;
      }

      pendingChanges.clear();

      await getProducts();

      if (state is ItemsManagementErrorState) {
        return false;
      }

      return true;
    } catch (e, stackTrace) {
      debugPrint('SAVE ERROR: $e');
      debugPrint('$stackTrace');

      if (!isClosed) {
        emit(ItemsManagementErrorState(e.toString()));
      }

      return false;
    }
  }

  // ==========================================
  // البحث
  // ==========================================

  List<Map<String, dynamic>> searchProducts(String value) {
    if (value.trim().isEmpty) {
      return products;
    }

    final query = value.trim().toLowerCase();

    return products.where((product) {
      final name =
      (product['name'] ?? '').toString().toLowerCase();

      final weight =
      (product['weight'] ?? '').toString().toLowerCase();

      return name.contains(query) || weight.contains(query);
    }).toList();
  }
}
