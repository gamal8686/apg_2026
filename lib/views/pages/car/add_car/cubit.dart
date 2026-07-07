import 'package:company_apg_2026/views/pages/car/add_car/model.dart';
import 'package:company_apg_2026/views/pages/car/add_car/state.dart';
import 'package:company_apg_2026/views/pages/car/car/view.dart';
import 'package:expansion_tile_card/expansion_tile_card.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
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
  final qualityMlController = TextEditingController();
  final addressController = TextEditingController();
  final GlobalKey<ExpansionTileCardState> tileKey = GlobalKey();
  final fromKey = GlobalKey<FormState>();
  List<ModelCompany> company = [];

  String? selectedCompany;
  DateTime? selectedDate;

  void pickDate(DateTime date) {
    selectedDate = date;
    dateRegistrationController.text = DateFormat('dd/MM/yyyy').format(date);

    emit(AddCarSuccessState());
  }

  @override
  Future<void> close() {
    nameController.dispose();
    numberPackagesController.dispose();
    dateRegistrationController.dispose();
    numberController.dispose();
    packageDescriptionController.dispose();

    return super.close();
  }

  void selectCompany(ModelCompany  company) {
    selectedCompany = company.companyName;
    emit(AddCarSuccessState());
  }

  Future<void> getCompany() async {
    try {
      emit(AddCarLoadingState());
      final resp = await Supabase.instance.client
          .from('companies')
          .select('company_name');
     company =resp.map((e)=>ModelCompany.fromJson(e)).toList();
      emit(AddCarSuccessState());
    } catch (e) {
      emit(AddCarFailedState(e.toString()));
    }
  }

  Future<void> sendData() async {
    if (fromKey.currentState!.validate()) {
      emit(AddCarLoadingState());
      try {
        await Supabase.instance.client.from('car').insert({
          "pallet_count": numberPackagesController.text,
          "created_at": selectedDate?.toIso8601String(),
          "order_number": numberController.text,
          "company_name": selectedCompany,
          'quantity_ml': qualityMlController.text,
          'address': addressController.text,
          'notes': packageDescriptionController.text,
        });

        emit(AddCarSuccessState());
        showMessage('تم اضافة السيارة بنجاح');

        goTo(CarView());
      } catch (e) {
        emit(AddCarFailedState(e.toString()));
print(e.runtimeType);
        showMessage('يوجد خطا', isError: true);
      }
    }
  }
}
