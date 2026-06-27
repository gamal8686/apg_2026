import 'package:company_apg_2026/core/components/app_back.dart';
import 'package:company_apg_2026/core/components/app_image.dart';
import 'package:company_apg_2026/core/components/app_search.dart';
import 'package:company_apg_2026/core/logic/helper_methods.dart';
import 'package:company_apg_2026/views/pages/products/product/model.dart';
import 'package:company_apg_2026/views/pages/products/product_location/view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:company_apg_2026/core/components/app_parson.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/components/app_container_par.dart';
import '../../../../core/components/app_light_dark.dart';

import '../add_products/view.dart';
import 'app_product.dart';

class ProductPage extends StatefulWidget {
  const ProductPage({super.key});

  @override
  State<ProductPage> createState() => _ProductPageState();
}

class _ProductPageState extends State<ProductPage> {
  final List<GlassProductModel> response = [];

  Future<void> getProduct() async {
    final data = await Supabase.instance.client.from('glass_products').select();
    response.clear();
    response.addAll(data.map((e) => GlassProductModel.fromJson(e)).toList());
    setState(() {});
  }

  @override
  void initState() {
    super.initState();
    getProduct();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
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
              onPressed: () {},
              labelText: 'ابحث عن منتج او زجاج او عبوه',
            ),
            SizedBox(height: 10.h),
            Expanded(
              child: ListView.builder(
                itemCount: response.length,
                itemBuilder: (context, index) {
                  final respo = response[index];
                  return GestureDetector(
                    onTap: () {
                      goTo(ProductLocationView());
                    },
                    child:AppProduct()
                  );
                },
              ),
            ),

            //               GridView.builder(
            //                 itemCount: response.length,
            //                 gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            //                   crossAxisCount: 2,
            //                   crossAxisSpacing: 10,
            //                   mainAxisSpacing: 10,
            //                   childAspectRatio: 0.7,
            //                 ),
            //                 itemBuilder: (context, index) {
            //                   final respo = response[index];
            //                   return GestureDetector(
            //                     onTap: () {
            //                       goTo(ProductLocationView());
            //                     },
            //                     child: Container(
            //                       decoration: BoxDecoration(
            //                         color: Color(0xffFDF0E9),
            //                         border: Border.all(color: Color(0xffFFDECC)),
            //                         borderRadius: BorderRadius.circular(16.r),
            //                       ),
            //                       child: Padding(
            //                         padding: const EdgeInsets.all(8.0),
            //                         child: Column(
            //                           crossAxisAlignment: CrossAxisAlignment.center,
            //                           children: [
            //                             SizedBox(height: 10.h),
            //
            //                             Row(
            //                               mainAxisAlignment: MainAxisAlignment.center,
            //                               children: [
            //                                 AppImage(
            //                                   path: 'bottel_product.png',
            //                                   height: 70.h,
            //                                   width: 70.w,
            //                                 ),
            //
            //                                 //SizedBox(width: 35.w,),
            //                                 //  AppBack(pass: 'Remove.png')
            //                               ],
            //                             ),
            //                             SizedBox(height: 10.h),
            // //todo
            //                             Text(
            //                               respo.name,
            //                               style: TextStyle(
            //                                 fontFamily: 'Cairo',
            //                                 fontSize: 18.sp,
            //                                 fontWeight: FontWeight.w700,
            //                               ),
            //                             ),
            //                             SizedBox(height: 10.h),
            //                             Row(
            //                               children: [
            //                                 AppImage(
            //                                   path: 'array.png',
            //                                   height: 20.h,
            //                                   width: 20.w,
            //                                 ),
            //                                 SizedBox(width: 5.w),
            //                                 Text.rich(
            //                                   TextSpan(
            //                                     text: respo.bottlesPerPallet.toString(),
            //                                     style: TextStyle(color: Colors.black),
            //                                   ),
            //                                 ),
            //                               ],
            //                             ),
            //                             SizedBox(height: 5.h),
            //                             Row(
            //                               children: [
            //                                 AppImage(
            //                                   path: 'array.png',
            //                                   height: 20.h,
            //                                   width: 20.w,
            //                                 ),
            //                                 SizedBox(width: 5.h),
            //                                 Text.rich(
            //                                   TextSpan(
            //                                     text: respo.rowsPerPallet.toString(),
            //                                     style: TextStyle(color: Colors.black),
            //                                     children: [
            //                                       TextSpan(
            //                                         text: 'عدد الصفوف',
            //                                         style: TextStyle(
            //                                           color: Theme.of(context).primaryColor,
            //                                           fontWeight: FontWeight.bold,
            //                                         ),
            //                                       ),
            //                                     ],
            //                                   ),
            //                                 ),
            //                               ],
            //                             ),
            //                             SizedBox(height: 5.h),
            //                             Row(
            //                               children: [
            //                                 AppImage(
            //                                   path: 'home_project.png',
            //                                   height: 20.h,
            //                                   width: 20.w,
            //                                 ),
            //                                 SizedBox(width: 5.h),
            //                                 FittedBox(
            //                                   fit: BoxFit.scaleDown,
            //                                   child: Text.rich(
            //                                     TextSpan(
            //                                       text: respo.glassType,
            //                                       style: TextStyle(
            //                                         color: Theme.of(context).primaryColor,
            //                                         fontWeight: FontWeight.bold,
            //                                       ),
            //                                     ),
            //                                   ),
            //                                 ),
            //                               ],
            //                             ),
            //                           ],
            //                         ),
            //                       ),
            //                     ),
            //                   );
            //                 },
            //               ),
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
  }
}
