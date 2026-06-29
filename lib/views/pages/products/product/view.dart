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
import 'app_product.dart';

class ProductPage extends StatelessWidget {
  const ProductPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ProductCubit(),
      child: Builder(
        builder: (context) {
          final cubit = BlocProvider.of<ProductCubit>(context);
          return Scaffold(
            appBar: AppBar(
              actions: [AppLightDark()],
              title: Text(
                'اداره الانتاج',
                style: TextStyle(
                  color: Theme.of(context).primaryColor,
                  fontFamily: 'Cairo',
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
              centerTitle: true,
              backgroundColor: Colors.transparent,
            ),
            body: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                children: [
                  AppContainerPar(),
                  SizedBox(height: 20.h),
                  AppSearch(
                    onChanged: cubit.searchProduct,
                    onPressed: () {},
                    labelText: 'ابحث عن منتج او زجاج او عبوه',
                  ),
                  SizedBox(height: 10.h),
                  Expanded(
                    child: BlocBuilder<ProductCubit, ProductState>(
                      builder: (context, state) {
                        final cubit = context.read<ProductCubit>();

                        return ListView.builder(
                          itemCount: cubit.filteredData.length,
                          itemBuilder: (context, index) {
                            final dataProduct = cubit.filteredData[index];

                            return GestureDetector(
                              onTap: () {
                                goTo(ProductLocationView());
                              },
                              child: AppProduct(
                                productCount: dataProduct.bottlesPerPallet,
                                productName: dataProduct.name,
                                productSize: dataProduct.weight,
                                productType: dataProduct.glassType,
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
            floatingActionButton:
                //todo
                // Admin.isAdmin ?
                AppAdmin(
                  onTap: () {
                    goTo(AddProductView());
                  },
                ),

            // : null,
          );
        },
      ),
    );
  }
}
