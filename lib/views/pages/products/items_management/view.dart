
import 'package:company_apg_2026/core/components/app_back.dart';
import 'package:company_apg_2026/core/components/app_button.dart';
import 'package:company_apg_2026/core/components/app_image.dart';
import 'package:company_apg_2026/core/components/app_search.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/components/app_parson.dart';
import '../../../../core/components/app_container_par.dart';
import 'cubit.dart';
import 'state.dart';

class ItemsManagementView extends StatefulWidget {
  final String? productId;

  const ItemsManagementView({super.key, this.productId});

  @override
  State<ItemsManagementView> createState() =>
      _ItemsManagementViewState();
}

class _ItemsManagementViewState extends State<ItemsManagementView> {
  final TextEditingController searchController =
  TextEditingController();

  bool _isNoteDialogOpen = false;

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // ==========================================
  // نافذة إضافة وتعديل الملاحظة
  // ==========================================

  Future<void> _showNoteDialog({
    required BuildContext context,
    required ItemsManagementCubit cubit,
    required String productId,
    String currentNote = '',
  }) async {
    // منع فتح أكثر من نافذة ملاحظات في نفس الوقت
    if (_isNoteDialogOpen) return;

    _isNoteDialogOpen = true;

    try {
      final result = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return _ProductNoteDialog(
            productId: productId,
            currentNote: currentNote,
            cubit: cubit,
          );
        },
      );

      if (!mounted) return;

      if (result == true) {
        cubit.refreshProductsView();

        if (!mounted) return;

        ScaffoldMessenger.of(this.context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              content: Text(
                'تم حفظ الملاحظة بنجاح',
                textDirection: TextDirection.rtl,
              ),
              backgroundColor: Colors.green,
            ),
          );
      }
    } catch (e, stackTrace) {
      debugPrint('========== NOTE DIALOG ERROR ==========');
      debugPrint('ERROR: $e');
      debugPrint('STACK TRACE: $stackTrace');

      if (!mounted) return;

      ScaffoldMessenger.of(this.context).showSnackBar(
        SnackBar(
          content: Text(
            'خطأ في نافذة الملاحظة:\n$e',
            textDirection: TextDirection.rtl,
          ),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 15),
        ),
      );
    } finally {
      _isNoteDialogOpen = false;
    }
  }

  // ==========================================
  // تأكيد حذف الملاحظة
  // ==========================================

  Future<void> _deleteNote({
    required BuildContext context,
    required ItemsManagementCubit cubit,
    required String productId,
  }) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15.r),
          ),
          title: const Text(
            'حذف الملاحظة',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontWeight: FontWeight.bold,
            ),
          ),
          content: const Text(
            'هل أنت متأكد من حذف ملاحظة هذا الصنف؟',
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
            style: TextStyle(fontFamily: 'Cairo'),
          ),
          actionsAlignment: MainAxisAlignment.spaceEvenly,
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text(
                'إلغاء',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  color: Colors.grey,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text(
                'حذف',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (confirm != true || !context.mounted) return;

    final success = await cubit.deleteProductNote(
      productId: productId,
    );

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success ? 'تم حذف الملاحظة' : 'فشل حذف الملاحظة',
          textDirection: TextDirection.rtl,
        ),
        backgroundColor: success ? Colors.green : Colors.red,
      ),
    );
  }

  // ==========================================
  // واجهة الصفحة
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ItemsManagementCubit()
        ..getProducts(productId: widget.productId),
      child: Builder(
        builder: (context) {
          final cubit = context.read<ItemsManagementCubit>();

          return Scaffold(
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              title: Text(
                widget.productId != null
                    ? 'تعديل رصيد الصنف'
                    : 'إدارة الأصناف',
                style: TextStyle(
                  color: Theme.of(context).primaryColor,
                  fontFamily: 'Cairo',
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
              centerTitle: true,
              leading: AppBack(
                pass: 'arrow-left.svg',
                onTap: () => Navigator.pop(context),
              ),
            ),
            body: Padding(
              padding: const EdgeInsets.all(15.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppContainerPar(),
                  SizedBox(height: 10.h),

                  BlocConsumer<ItemsManagementCubit,
                      ItemsManagementState>(
                    listener: (context, state) {
                      if (state is ItemsManagementErrorState) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'حدث خطأ: ${state.error}',
                              textDirection: TextDirection.rtl,
                            ),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    },
                    builder: (context, state) {
                      if (state is ItemsManagementLoadingState) {
                        return const Expanded(
                          child: Center(
                            child: CircularProgressIndicator(),
                          ),
                        );
                      }

                      if (state is ItemsManagementErrorState) {
                        return Expanded(
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'تعذر تحميل الأصناف',
                                  style: TextStyle(
                                    fontFamily: 'Cairo',
                                    fontSize: 16.sp,
                                  ),
                                ),
                                SizedBox(height: 10.h),
                                ElevatedButton(
                                  onPressed: () => cubit.getProducts(
                                    productId: widget.productId,
                                  ),
                                  child: const Text('إعادة المحاولة'),
                                ),
                              ],
                            ),
                          ),
                        );
                      }

                      if (state is! ItemsManagementSuccessState) {
                        return const Expanded(
                          child: Center(
                            child: CircularProgressIndicator(),
                          ),
                        );
                      }

                      final allProducts = state.products;

                      final products = cubit.searchProducts(
                        searchController.text,
                      );

                      return Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(height: 8.h),

                            Expanded(
                              child: products.isEmpty
                                  ? Center(
                                child: Text(
                                  allProducts.isEmpty
                                      ? 'لا توجد أصناف مسجلة'
                                      : 'لا توجد نتائج للبحث',
                                  style: TextStyle(
                                    fontFamily: 'Cairo',
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              )
                                  : ListView.builder(
                                itemCount: products.length,
                                itemBuilder: (context, index) {
                                  final product = products[index];

                                  final productId =
                                  product['id'].toString();

                                  final productName =
                                      product['name']?.toString() ??
                                          'بدون اسم';

                                  final productSize =
                                      product['weight']?.toString() ??
                                          'غير محدد';

                                  final currentBalance =
                                  cubit.getCurrentBalance(product);

                                  final originalBalance =
                                      (product['pallet_balance']
                                      as num?) ??
                                          0;

                                  final hasPalletChanges =
                                      currentBalance != originalBalance;

                                  final note =
                                  (product['notes'] ?? '')
                                      .toString()
                                      .trim();

                                  return Padding(
                                    padding:
                                    const EdgeInsets.all(5.0),
                                    child: Container(
                                      width: double.infinity,
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                          width: 0.8,
                                          color: Theme.of(context)
                                              .primaryColor,
                                        ),
                                        borderRadius:
                                        BorderRadius.circular(10.r),
                                      ),
                                      child: Padding(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 8.w,
                                          vertical: 8.h,
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              crossAxisAlignment:
                                              CrossAxisAlignment
                                                  .center,
                                              children: [
                                                AppImage(
                                                  path:
                                                  'bottel_product.png',
                                                  height: 65.h,
                                                  width: 65.w,
                                                ),
                                                SizedBox(width: 12.w),
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment:
                                                    CrossAxisAlignment
                                                        .start,
                                                    mainAxisSize:
                                                    MainAxisSize.min,
                                                    children: [
                                                      Text(
                                                        productName,
                                                        maxLines: 2,
                                                        overflow:
                                                        TextOverflow
                                                            .ellipsis,
                                                        style: TextStyle(
                                                          fontFamily:
                                                          'Cairo',
                                                          fontSize: 16.sp,
                                                          fontWeight:
                                                          FontWeight
                                                              .w700,
                                                        ),
                                                      ),
                                                      SizedBox(
                                                          height: 5.h),
                                                      Text(
                                                        'الحجم: $productSize',
                                                        style: TextStyle(
                                                          fontFamily:
                                                          'Cairo',
                                                          fontSize: 13.sp,
                                                          fontWeight:
                                                          FontWeight
                                                              .w600,
                                                          color:
                                                          Colors.grey,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                SizedBox(width: 12.w),
                                                Padding(
                                                  padding:
                                                  EdgeInsets
                                                      .symmetric(
                                                    horizontal: 10.w,
                                                    vertical: 10.h,
                                                  ),
                                                  child: Column(
                                                    mainAxisSize:
                                                    MainAxisSize.min,
                                                    children: [
                                                      Text(
                                                        currentBalance
                                                            .toStringAsFixed(
                                                            2),
                                                        style: TextStyle(
                                                          fontFamily:
                                                          'Cairo',
                                                          fontSize: 21.sp,
                                                          fontWeight:
                                                          FontWeight
                                                              .w900,
                                                          color: Theme.of(
                                                              context)
                                                              .primaryColor,
                                                        ),
                                                      ),
                                                      Text(
                                                        'بالتة',
                                                        style: TextStyle(
                                                          fontFamily:
                                                          'Cairo',
                                                          fontSize: 12.sp,
                                                          fontWeight:
                                                          FontWeight
                                                              .w600,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),

                                            Divider(
                                              height: 15.h,
                                              color: Theme.of(context)
                                                  .primaryColor
                                                  .withValues(alpha: 0.50),
                                            ),

                                            Text(
                                              'تعديل البالتات',
                                              style: TextStyle(
                                                fontFamily: 'Cairo',
                                                fontSize: 14.sp,
                                                fontWeight:
                                                FontWeight.w700,
                                              ),
                                            ),
                                            SizedBox(height: 6.h),

                                            Wrap(
                                              spacing: 6.w,
                                              runSpacing: 6.h,
                                              children: [
                                                _quantityButton(
                                                  text: '+1',
                                                  color: Colors.green,
                                                  onTap: () {
                                                    cubit.changeQuantity(
                                                        productId, 1);
                                                  },
                                                ),
                                                _quantityButton(
                                                  text: '+10',
                                                  color: Colors.green,
                                                  onTap: () {
                                                    cubit.changeQuantity(
                                                        productId, 10);
                                                  },
                                                ),
                                                _quantityButton(
                                                  text: '-1',
                                                  color: Colors.red,
                                                  onTap: () {
                                                    cubit.changeQuantity(
                                                        productId, -1);
                                                  },
                                                ),
                                                _quantityButton(
                                                  text: '-10',
                                                  color: Colors.red,
                                                  onTap: () {
                                                    cubit.changeQuantity(
                                                        productId, -10);
                                                  },
                                                ),
                                              ],
                                            ),

                                            if (hasPalletChanges) ...[
                                              SizedBox(height: 5.h),
                                              Text(
                                                'رصيد البالتات الأصلي: '
                                                    '${originalBalance.toStringAsFixed(2)} | '
                                                    'التعديل: '
                                                    '${currentBalance - originalBalance > 0 ? '+' : ''}'
                                                    '${(currentBalance - originalBalance).toStringAsFixed(2)}',
                                                style: TextStyle(
                                                  fontFamily: 'Cairo',
                                                  fontSize: 12.sp,
                                                  fontWeight:
                                                  FontWeight.w600,
                                                  color: Colors.orange,
                                                ),
                                              ),
                                            ],

                                            SizedBox(height: 12.h),

                                            Divider(
                                              height: 1,
                                              color: Colors.grey
                                                  .withValues(alpha: 0.25),
                                            ),

                                            SizedBox(height: 10.h),

                                            Row(
                                              children: [
                                                Icon(
                                                  Icons
                                                      .sticky_note_2_outlined,
                                                  color: Theme.of(context)
                                                      .primaryColor,
                                                  size: 19.sp,
                                                ),
                                                SizedBox(width: 6.w),
                                                Expanded(
                                                  child: Text(
                                                    'ملاحظات الصنف',
                                                    style: TextStyle(
                                                      fontFamily: 'Cairo',
                                                      fontSize: 14.sp,
                                                      fontWeight:
                                                      FontWeight.w800,
                                                      color:
                                                      Theme.of(context)
                                                          .primaryColor,
                                                    ),
                                                  ),
                                                ),
                                                if (note.isNotEmpty) ...[
                                                  IconButton(
                                                    tooltip:
                                                    'تعديل الملاحظة',
                                                    visualDensity:
                                                    VisualDensity
                                                        .compact,
                                                    onPressed: () {
                                                      _showNoteDialog(
                                                        context: context,
                                                        cubit: cubit,
                                                        productId:
                                                        productId,
                                                        currentNote: note,
                                                      );
                                                    },
                                                    icon: Icon(
                                                      Icons.edit_outlined,
                                                      color: Colors.blue,
                                                      size: 20.sp,
                                                    ),
                                                  ),
                                                  IconButton(
                                                    tooltip:
                                                    'حذف الملاحظة',
                                                    visualDensity:
                                                    VisualDensity
                                                        .compact,
                                                    onPressed: () {
                                                      _deleteNote(
                                                        context: context,
                                                        cubit: cubit,
                                                        productId:
                                                        productId,
                                                      );
                                                    },
                                                    icon: Icon(
                                                      Icons.delete_outline,
                                                      color: Colors.red,
                                                      size: 21.sp,
                                                    ),
                                                  ),
                                                ] else
                                                  TextButton.icon(
                                                    onPressed: () {
                                                      _showNoteDialog(
                                                        context: context,
                                                        cubit: cubit,
                                                        productId:
                                                        productId,
                                                      );
                                                    },
                                                    icon: const Icon(
                                                      Icons.add,
                                                      color: Colors.green,
                                                    ),
                                                    label: const Text(
                                                      'إضافة ملاحظة',
                                                      style: TextStyle(
                                                        fontFamily:
                                                        'Cairo',
                                                        color:
                                                        Colors.green,
                                                        fontWeight:
                                                        FontWeight.bold,
                                                      ),
                                                    ),
                                                  ),
                                              ],
                                            ),

                                            if (note.isNotEmpty) ...[
                                              SizedBox(height: 5.h),
                                              Container(
                                                width: double.infinity,
                                                padding:
                                                EdgeInsets.all(10.r),
                                                decoration: BoxDecoration(
                                                  color: Colors.orange
                                                      .withValues(
                                                      alpha: 0.07),
                                                  borderRadius:
                                                  BorderRadius
                                                      .circular(9.r),
                                                  border: Border.all(
                                                    color: Colors.orange
                                                        .withValues(
                                                        alpha: 0.25),
                                                  ),
                                                ),
                                                child: Text(
                                                  note,
                                                  textDirection:
                                                  TextDirection.rtl,
                                                  textAlign:
                                                  TextAlign.right,
                                                  style: TextStyle(
                                                    fontFamily: 'Cairo',
                                                    fontSize: 13.sp,
                                                    height: 1.6,
                                                    color: Colors
                                                        .grey.shade800,
                                                    fontWeight:
                                                    FontWeight.w600,
                                                  ),
                                                ),
                                              ),
                                            ] else
                                              Padding(
                                                padding: EdgeInsets.only(
                                                    bottom: 4.h),
                                                child: Text(
                                                  'لا توجد ملاحظات مسجلة لهذا الصنف',
                                                  style: TextStyle(
                                                    fontFamily: 'Cairo',
                                                    fontSize: 11.sp,
                                                    color: Colors
                                                        .grey.shade500,
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),

                            SizedBox(height: 8.h),

                            AppButton(
                              text: 'حفظ الكمية',
                              onPressed: () async {
                                if (!context.mounted) return;

                                if (cubit.pendingChanges.isEmpty) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'لا توجد تعديلات لحفظها',
                                        textDirection: TextDirection.rtl,
                                      ),
                                    ),
                                  );

                                  await Future.delayed(
                                    const Duration(milliseconds: 700),
                                  );

                                  if (context.mounted) {
                                    Navigator.pop(context);
                                  }

                                  return;
                                }

                                final success =
                                await cubit.saveQuantities();

                                if (!context.mounted) return;

                                if (success) {
                                  Navigator.pop(context);
                                  return;
                                }

                                final goBack = await showDialog<bool>(
                                  context: context,
                                  barrierDismissible: false,
                                  builder: (dialogContext) {
                                    return AlertDialog(
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                        BorderRadius.circular(15.r),
                                      ),
                                      title: const Text(
                                        'فشل تعديل الكمية',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontFamily: 'Cairo',
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      content: const Text(
                                        'الكمية لم يتم تعديلها أو حفظها.\n'
                                            'هل تريد المحاولة مرة أخرى أم الرجوع للصفحة السابقة؟',
                                        textAlign: TextAlign.center,
                                        textDirection: TextDirection.rtl,
                                        style: TextStyle(
                                            fontFamily: 'Cairo'),
                                      ),
                                      actionsAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                      actions: [
                                        TextButton(
                                          onPressed: () {
                                            Navigator.pop(
                                                dialogContext, true);
                                          },
                                          child: const Text(
                                            'تعديل مرة أخرى',
                                            style: TextStyle(
                                              fontFamily: 'Cairo',
                                              color: Colors.green,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        TextButton(
                                          onPressed: () {
                                            Navigator.pop(
                                                dialogContext, false);
                                          },
                                          child: const Text(
                                            'الرجوع',
                                            style: TextStyle(
                                              fontFamily: 'Cairo',
                                              color: Colors.red,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ],
                                    );
                                  },
                                );

                                if (goBack == false && context.mounted) {
                                  Navigator.pop(context);
                                }
                              },
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // ==========================================
  // أزرار تعديل البالتات
  // ==========================================

  Widget _quantityButton({
    required String text,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20.r),
      child: Container(
        height: 34.h,
        width: 48.w,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: Border.all(color: color, width: 1.2),
          borderRadius: BorderRadius.circular(20.r),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 12.sp,
            fontWeight: FontWeight.w900,
            color: color,
          ),
        ),
      ),
    );
  }
}

// ==========================================
// نافذة إضافة وتعديل الملاحظة
// ==========================================

class _ProductNoteDialog extends StatefulWidget {
  final String productId;
  final String currentNote;
  final ItemsManagementCubit cubit;

  const _ProductNoteDialog({
    required this.productId,
    required this.currentNote,
    required this.cubit,
  });

  @override
  State<_ProductNoteDialog> createState() =>
      _ProductNoteDialogState();
}

class _ProductNoteDialogState extends State<_ProductNoteDialog> {
  late final TextEditingController controller;

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  bool isSaving = false;

  @override
  void initState() {
    super.initState();

    controller = TextEditingController(
      text: widget.currentNote,
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> _saveNote() async {
    if (isSaving) return;

    if (!formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      final success = await widget.cubit.saveProductNote(
        productId: widget.productId,
        note: controller.text,
      );

      if (!mounted) return;

      if (success) {
        Navigator.of(context).pop(true);
      } else {
        setState(() {
          isSaving = false;
        });

        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              content: Text(
                'فشل حفظ الملاحظة. الدالة أعادت false.',
                textDirection: TextDirection.rtl,
              ),
              backgroundColor: Colors.red,
              duration: Duration(seconds: 8),
            ),
          );
      }
    } catch (e, stackTrace) {
      debugPrint('========== NOTE SAVE ERROR ==========');
      debugPrint('ERROR: $e');
      debugPrint('STACK TRACE: $stackTrace');

      if (!mounted) return;

      setState(() {
        isSaving = false;
      });

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'خطأ الحفظ:\n$e',
              textDirection: TextDirection.rtl,
            ),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 15),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.r),
      ),
      title: Text(
        widget.currentNote.isEmpty
            ? 'إضافة ملاحظة للصنف'
            : 'تعديل ملاحظة الصنف',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: 'Cairo',
          fontSize: 17.sp,
          fontWeight: FontWeight.w800,
        ),
      ),
      content: Form(
        key: formKey,
        child: TextFormField(
          controller: controller,
          autofocus: true,
          maxLines: 5,
          minLines: 3,
          textDirection: TextDirection.rtl,
          textAlign: TextAlign.right,
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 14.sp,
          ),
          decoration: InputDecoration(
            hintText: 'اكتب الملاحظة الخاصة بهذا الصنف...',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide(
                color: Theme.of(context).primaryColor,
                width: 1.5,
              ),
            ),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'اكتب الملاحظة أولاً';
            }

            return null;
          },
        ),
      ),
      actionsAlignment: MainAxisAlignment.spaceEvenly,
      actions: [
        TextButton(
          onPressed: isSaving
              ? null
              : () {
            Navigator.of(context).pop(false);
          },
          child: const Text(
            'إلغاء',
            style: TextStyle(
              fontFamily: 'Cairo',
              color: Colors.grey,
            ),
          ),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Theme.of(context).primaryColor,
            foregroundColor: Colors.white,
          ),
          onPressed: isSaving ? null : _saveNote,
          child: isSaving
              ? SizedBox(
            height: 18.h,
            width: 18.w,
            child: const CircularProgressIndicator(
              color: Colors.white,
              strokeWidth: 2,
            ),
          )
              : Text(
            'حفظ',
            style: TextStyle(
              fontFamily: 'Cairo',
              fontWeight: FontWeight.bold,
              fontSize: 13.sp,
            ),
          ),
        ),
      ],
    );
  }
}
