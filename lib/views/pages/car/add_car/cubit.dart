import 'package:company_apg_2026/core/logic/dio_helper.dart';
import 'package:company_apg_2026/views/pages/car/add_car/state.dart';
import 'package:expansion_tile_card/expansion_tile_card.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/logic/helper_methods.dart';

class AddCarCubit extends Cubit<AddCarState> {
  AddCarCubit() : super(AddCarInitialState()) {
    getCompany();
  }

  final nameController = TextEditingController();
  final numberPackagesController = TextEditingController();
  final dateRegistrationController = TextEditingController();
  final packageDescriptionController = TextEditingController();
  final numberController = TextEditingController();
  final GlobalKey<ExpansionTileCardState> tileKey = GlobalKey();
  final fromKey = GlobalKey<FormState>();
  List<Map<String, dynamic>> company = [];

  Map<String, dynamic>? selectedCompany;

  @override
  Future<void> close() {
    nameController.dispose();
    numberPackagesController.dispose();
    dateRegistrationController.dispose();
    numberController.dispose();
    packageDescriptionController.dispose();

    return super.close();
  }
  void selectCompany(Map<String, dynamic> company) {
    selectedCompany = company;
    emit(AddCarSuccessState());
  }
  Future<void> getCompany() async {
    try {
      emit(AddCarLoadingState());
      final resp = await Supabase.instance.client.from('companies').select();
      company = List<Map<String, dynamic>>.from(resp);

      emit(AddCarSuccessState());
    } catch (e) {
      emit(AddCarFailedState(e.toString()));
    }
  }

  Future<void> sendData() async {
    if (fromKey.currentState!.validate()) {
      emit(AddCarLoadingState());
      try {
        // قف هنا علشان اضيف حجات انسيرت ناقصة طالبها سوبا بيزانا وا
        await Supabase.instance.client.from('car').insert({

          "pallet_count": numberPackagesController.text,
          "delivery_date": dateRegistrationController.text,
          "notes": packageDescriptionController.text,
          "order_number": numberController.text,
          "company_name": selectedCompany,
        });

        emit(AddCarSuccessState());
        showMessage('تم اضافة السيارة بنجاح',);
      } catch (e) {
        emit(AddCarFailedState(e.toString()));
        print(e);
        showMessage('يوجد خطا', isError: true);
      }
    }
  }
}
