
import 'package:company_apg_2026/core/components/app_back.dart';
import 'package:company_apg_2026/core/components/app_container_par.dart';
import 'package:company_apg_2026/core/components/app_light_dark.dart';
import 'package:company_apg_2026/core/components/app_parson.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'add_storage_location/view.dart';

class ProductLocationView extends StatefulWidget {
  final String productId;

  const ProductLocationView({
    super.key,
    required this.productId,
  });

  @override
  State<ProductLocationView> createState() => _ProductPageState();
}

class _ProductPageState extends State<ProductLocationView> {
  static const Color primary = Color(0xff5A3A22);
  static const Color gold = Color(0xffC49A55);
  static const Color background = Color(0xffF5F3F0);

  late Future<Map<String, dynamic>?> productFuture;
  late Future<List<Map<String, dynamic>>> storageFuture;

  final supabase = Supabase.instance.client;

  @override
  void initState() {
    super.initState();
    productFuture = getProduct();
    storageFuture = getProductLocations();
  }

  Future<Map<String, dynamic>?> getProduct() async {
    return await supabase
        .from('glass_products')
        .select(
      'id, name, glass_type, weight, rows_per_pallet, '
          'bottles_per_pallet, pallet_balance',
    )
        .eq('id', widget.productId)
        .maybeSingle();
  }

  Future<List<Map<String, dynamic>>> getProductLocations() async {
    final response = await supabase
        .from('product_storage')
        .select('id, note, storage_locations(name)')
        .eq('product_id', widget.productId)
        .order('id');

    return List<Map<String, dynamic>>.from(response);
  }

  // تأكيد حذف مكان التخزين
  Future<void> deleteProductLocation({
    required int locationId,
    required String locationName,
  }) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
          ),
          title: Text(
            'تأكيد الحذف',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 18.sp,
              fontWeight: FontWeight.w800,
              color: primary,
            ),
          ),
          content: Text(
            'هل أنت متأكد أنك تريد حذف مكان التخزين "$locationName" من هذا المنتج؟',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 14.sp,
              color: Colors.black87,
            ),
          ),
          actionsAlignment: MainAxisAlignment.spaceEvenly,
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: Text(
                'إلغاء',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontWeight: FontWeight.w700,
                  color: Colors.grey.shade700,
                ),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.r),
                ),
              ),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: Text(
                'حذف',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (confirm != true || !mounted) return;

    try {
      await supabase
          .from('product_storage')
          .delete()
          .eq('id', locationId)
          .eq('product_id', widget.productId);

      if (!mounted) return;

      setState(() {
        storageFuture = getProductLocations();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم حذف مكان التخزين بنجاح'),
          backgroundColor: Color(0xff39734A),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('حدث خطأ أثناء الحذف: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  String displayValue(dynamic value) {
    if (value == null || value.toString().isEmpty) {
      return '-';
    }

    if (value is num && value % 1 == 0) {
      return value.toInt().toString();
    }

    return value.toString();
  }

  Widget sectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: gold, size: 21.sp),
        SizedBox(width: 8.w),
        Text(
          title,
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 17.sp,
            fontWeight: FontWeight.w800,
            color: primary,
          ),
        ),
      ],
    );
  }

  Widget infoCard({
    required String title,
    required String value,
    required IconData icon,
    required String subtitle,
  }) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 18.h, horizontal: 8.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(
            color: gold.withValues(alpha: .35),
          ),
          boxShadow: [
            BoxShadow(
              color: primary.withValues(alpha: .06),
              blurRadius: 7,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: gold, size: 30.sp),
            SizedBox(height: 10.h),
            Text(
              value,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 21.sp,
                fontWeight: FontWeight.w800,
                color: primary,
              ),
            ),
            Text(
              title,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 14.sp,
                fontWeight: FontWeight.w800,
                color: primary,
              ),
            ),
            SizedBox(height: 3.h),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 11.sp,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget detailRow(String title, String value, IconData icon) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 10.h),
      child: Row(
        children: [
          Icon(icon, color: gold, size: 19.sp),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 13.sp,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 14.sp,
              color: primary,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget productHeader({
    required String name,
    required String glassType,
  }) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(17.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: gold.withValues(alpha: .35)),
        boxShadow: [
          BoxShadow(
            color: primary.withValues(alpha: .06),
            blurRadius: 7,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'اسم المنتج',
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 12.sp,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 5.h),
          Text(
            name,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 21.sp,
              fontWeight: FontWeight.w800,
              color: primary,
            ),
          ),
          SizedBox(height: 13.h),
          Divider(color: gold.withValues(alpha: .25)),
          SizedBox(height: 8.h),
          Row(
            children: [
              Icon(Icons.palette_outlined, color: gold, size: 20.sp),
              SizedBox(width: 7.w),
              Text(
                'لون / نوع الزجاج',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 13.sp,
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 13.w,
                  vertical: 5.h,
                ),
                decoration: BoxDecoration(
                  color: background,
                  borderRadius: BorderRadius.circular(9.r),
                  border: Border.all(color: gold.withValues(alpha: .5)),
                ),
                child: Text(
                  glassType,
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w800,
                    color: primary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget storageLocationsList() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: storageFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (snapshot.hasError) {
          return Container(
            width: double.infinity,
            padding: EdgeInsets.all(18.r),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(
                color: gold.withValues(alpha: .35),
              ),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.error_outline,
                  color: Colors.red,
                  size: 35,
                ),
                SizedBox(height: 8.h),
                Text(
                  'حدث خطأ أثناء تحميل أماكن التخزين',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 13.sp,
                    color: primary,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      storageFuture = getProductLocations();
                    });
                  },
                  child: const Text('إعادة المحاولة'),
                ),
              ],
            ),
          );
        }

        final locations = snapshot.data ?? [];

        if (locations.isEmpty) {
          return Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(
              horizontal: 15.w,
              vertical: 25.h,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(
                color: gold.withValues(alpha: .35),
              ),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.warehouse_outlined,
                  color: gold,
                  size: 40.sp,
                ),
                SizedBox(height: 10.h),
                Text(
                  'لا توجد أماكن تخزين مرتبطة بالمنتج',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 13.sp,
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: locations.length,
          itemBuilder: (context, index) {
            final location = locations[index];

            final storage = location['storage_locations'];
            final storageName = storage is Map
                ? storage['name']?.toString() ?? '-'
                : '-';

            final note = location['note']?.toString() ?? '';
            final locationId = int.tryParse(
              location['id'].toString(),
            );

            return GestureDetector(
              onLongPress: locationId == null
                  ? null
                  : () {
                deleteProductLocation(
                  locationId: locationId,
                  locationName: storageName,
                );
              },
              child: Container(
                margin: EdgeInsets.only(bottom: 10.h),
                padding: EdgeInsets.all(14.r),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14.r),
                  border: Border.all(
                    color: gold.withValues(alpha: .35),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: primary.withValues(alpha: .05),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(11.r),
                      decoration: BoxDecoration(
                        color: background,
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      child: Icon(
                        Icons.warehouse_outlined,
                        color: gold,
                        size: 25.sp,
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            storageName,
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w800,
                              color: primary,
                            ),
                          ),
                          if (note.isNotEmpty) ...[
                            SizedBox(height: 4.h),
                            Text(
                              note,
                              style: TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 12.sp,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    Icon(
                      Icons.check_circle,
                      color: const Color(0xff39734A),
                      size: 22.sp,
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      floatingActionButton: AppAdmin(
        onTap: () async {
          final result = await Navigator.push<bool>(
            context,
            MaterialPageRoute(
              builder: (context) => AddStorageLocationView(
                productId: widget.productId,
              ),
            ),
          );

          if (result == true && mounted) {
            setState(() {
              storageFuture = getProductLocations();
            });
          }
        },
      ),
      appBar: AppBar(
        leading: AppBack(
          pass: 'arrow-left.svg',
          radius: 20.r,
          onTap: () {
            Navigator.maybePop(context);
          },
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'تفاصيل المنتج',
          style: TextStyle(
            color: Theme.of(context).primaryColor,
            fontSize: 18.sp,
            fontFamily: 'Cairo',
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: FutureBuilder<Map<String, dynamic>?>(
        future: productFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    color: Colors.red,
                    size: 45.sp,
                  ),
                  SizedBox(height: 12.h),
                  Text(
                    'حدث خطأ أثناء تحميل المنتج',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontWeight: FontWeight.w700,
                      fontSize: 16.sp,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        productFuture = getProduct();
                      });
                    },
                    child: const Text('إعادة المحاولة'),
                  ),
                ],
              ),
            );
          }

          final product = snapshot.data;

          if (product == null) {
            return Center(
              child: Text(
                'لم يتم العثور على المنتج',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            );
          }

          final name = displayValue(product['name']);
          final glassType = displayValue(product['glass_type']);
          final weight = displayValue(product['weight']);
          final bottles = displayValue(product['bottles_per_pallet']);
          final pallets = displayValue(product['pallet_balance']);
          final rows = displayValue(product['rows_per_pallet']);

          return ListView(
            padding: EdgeInsets.all(15.r),
            children: [
              AppContainerPar(),
              SizedBox(height: 15.h),

              productHeader(
                name: name,
                glassType: glassType,
              ),

              SizedBox(height: 22.h),

              sectionTitle(
                'رصيد المنتج',
                Icons.inventory_2_outlined,
              ),
              SizedBox(height: 12.h),

              Row(
                children: [
                  infoCard(
                    title: 'الزجاجات',
                    value: bottles,
                    icon: Icons.water_drop_outlined,
                    subtitle: 'زجاجة في البالتة',
                  ),
                  SizedBox(width: 12.w),
                  infoCard(
                    title: 'البالتات',
                    value: pallets,
                    icon: Icons.inventory_2_outlined,
                    subtitle: 'رصيد البالتات',
                  ),
                ],
              ),

              SizedBox(height: 22.h),

              sectionTitle(
                'مواصفات المنتج',
                Icons.tune,
              ),
              SizedBox(height: 12.h),

              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 15.w,
                  vertical: 5.h,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14.r),
                  border: Border.all(
                    color: gold.withValues(alpha: .35),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: primary.withValues(alpha: .06),
                      blurRadius: 7,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    detailRow(
                      'وزن / مقاس الزجاجة',
                      weight,
                      Icons.scale_outlined,
                    ),
                    Divider(color: gold.withValues(alpha: .2)),
                    detailRow(
                      'عدد الصفوف في البالتة',
                      rows,
                      Icons.view_module_outlined,
                    ),
                  ],
                ),
              ),

              SizedBox(height: 22.h),

              sectionTitle(
                'أماكن تخزين المنتج',
                Icons.location_on_outlined,
              ),
              SizedBox(height: 12.h),

              storageLocationsList(),

              SizedBox(height: 80.h),
            ],
          );
        },
      ),
    );
  }
}
