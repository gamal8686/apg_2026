
import 'package:company_apg_2026/core/components/app_back.dart';
import 'package:company_apg_2026/core/components/app_image.dart';
import 'package:company_apg_2026/core/components/app_search.dart';
import 'package:company_apg_2026/core/logic/helper_methods.dart';
import 'package:company_apg_2026/views/pages/products/product/cubit.dart';
import 'package:company_apg_2026/views/pages/products/product/model.dart';
import 'package:company_apg_2026/views/pages/products/product/state.dart';
import 'package:company_apg_2026/views/pages/products/product_location/view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:company_apg_2026/core/components/app_parson.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/components/app_container_par.dart';
import '../../../../core/components/app_light_dark.dart';
import '../add_products/view.dart';
import '../items_management/view.dart';
import 'app_product.dart';

class ProductPage extends StatefulWidget {
  const ProductPage({super.key});


  @override
  State<ProductPage> createState() => _ProductPageState();
}

class _ProductPageState extends State<ProductPage> {
  final TextEditingController searchController =
  TextEditingController();

  static const Color primary = Color(0xff5A3A22);
  static const Color gold = Color(0xffC49A55);
  static const Color background = Color(0xffF5F3F0);

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ProductCubit(),
      child: Builder(
        builder: (context) {
          final cubit = BlocProvider.of<ProductCubit>(context);

          return PopScope(
            canPop: searchController.text.isEmpty,
            onPopInvokedWithResult: (didPop, result) {
              if (didPop) return;

              if (searchController.text.isNotEmpty) {
                searchController.clear();
                cubit.searchProduct('');
                setState(() {});
              }
            },
            child: Scaffold(
              backgroundColor:
              Theme.of(context).scaffoldBackgroundColor,
              appBar: AppBar(
                leading: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [

                    IconButton(
                      onPressed: () async {
                        final result = await Navigator.push<bool>(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const AddProductView(),
                          ),
                        );

                        if (!mounted) return;

                        if (result == true) {
                          await context.read<ProductCubit>().getProduct();
                        }
                      },
                      icon: Icon(
                        Icons.add_circle_outline,
                        color: Theme.of(context).primaryColor,
                        size: 25.sp,
                      ),
                      tooltip: 'إضافة نوع زجاج',
                    ),
                  ],
                ),

                title: Text(
                  'إدارة الإنتاج',
                  style: TextStyle(
                    color: Theme.of(context).primaryColor,
                    fontFamily: 'Cairo',
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                centerTitle: true,
                backgroundColor: Colors.transparent,
                elevation: 0,
              ),
              body: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: 14.w,
                  vertical: 10.h,
                ),
                child: Column(
                  children: [
                    AppContainerPar(),
                    SizedBox(height: 18.h),

                    Container(
                      padding: EdgeInsets.all(12.w),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(16.r),
                        border: Border.all(
                          color: gold.withOpacity(0.25),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: EdgeInsets.all(8.w),
                                decoration: BoxDecoration(
                                  color: gold.withOpacity(0.15),
                                  borderRadius:
                                  BorderRadius.circular(10.r),
                                ),
                                child: Icon(
                                  Icons.inventory_2_outlined,
                                  color: primary,
                                  size: 21.sp,
                                ),
                              ),
                              SizedBox(width: 10.w),
                              Text(
                                'قائمة المنتجات',
                                style: TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 15.sp,
                                  fontWeight: FontWeight.w800,
                                  color:
                                  Theme.of(context).primaryColor,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 12.h),

                          AppSearch(
                            controller: searchController,
                            onChanged: (value) {
                              cubit.searchProduct(value);
                              setState(() {});
                            },
                            onPressed: () {},
                            labelText:
                            '   البحث بحجم الزجاجة',
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 14.h),

                    Expanded(
                      child: BlocBuilder<ProductCubit, ProductState>(
                        builder: (context, state) {
                          final cubit =
                          context.read<ProductCubit>();

                          if (state is ProductLoadingState &&
                              cubit.filteredData.isEmpty) {
                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          }

                          if (state is ProductErrorState) {
                            return Center(
                              child: Text(
                                state.error,
                                style: TextStyle(
                                  fontFamily: 'Cairo',
                                  color: Colors.red,
                                  fontSize: 13.sp,
                                ),
                              ),
                            );
                          }

                          if (cubit.filteredData.isEmpty) {
                            return Center(
                              child: Column(
                                mainAxisAlignment:
                                MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.inventory_2_outlined,
                                    size: 55.sp,
                                    color: gold.withOpacity(0.65),
                                  ),
                                  SizedBox(height: 10.h),
                                  Text(
                                    'لا توجد منتجات',
                                    style: TextStyle(
                                      fontFamily: 'Cairo',
                                      fontSize: 15.sp,
                                      fontWeight: FontWeight.bold,
                                      color: Theme.of(context)
                                          .primaryColor,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }

                          return ListView.builder(
                            physics:
                            const BouncingScrollPhysics(),
                            padding:
                            EdgeInsets.only(bottom: 85.h),
                            itemCount: cubit.filteredData.length,
                            itemBuilder: (context, index) {
                              final dataProduct =
                              cubit.filteredData[index];

                              return Padding(
                                padding: EdgeInsets.only(bottom: 10.h),
                                child: Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    onLongPress: () {
                                      if (dataProduct.id == null || dataProduct.id!.isEmpty) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(
                                            content: Text('رقم المنتج غير موجود'),
                                          ),
                                        );
                                        return;
                                      }

                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => ItemsManagementView(
                                            productId: dataProduct.id!,
                                          ),
                                        ),
                                      );
                                    },
                                    borderRadius: BorderRadius.circular(14.r),
                                    onTap: () {
                                      if (dataProduct.id == null || dataProduct.id!.isEmpty) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(
                                            content: Text('رقم المنتج غير موجود'),
                                          ),
                                        );
                                        return;
                                      }

                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => ProductLocationView(
                                            productId: dataProduct.id!,
                                          ),
                                        ),
                                      );
                                    },
                                    child: AppProduct(
                                      productName: dataProduct.name,
                                      productType: dataProduct.glassType,
                                      productCount: dataProduct.bottlesPerPallet,
                                      productSize: dataProduct.weight,
                                      productRows: dataProduct.palletBalance,
                                    ),
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),

            ),
          );
        },
      ),
    );
  }
}
