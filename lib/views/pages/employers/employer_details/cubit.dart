import 'package:company_apg_2026/views/pages/employers/employer_details/state.dart';
import 'package:expansion_tile_card/expansion_tile_card.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class EmployerDetailsCubit extends Cubit<EmployerDetailsState>{
  EmployerDetailsCubit():super(EmployerDetailsInitialState());
  final ScrollController scrollController = ScrollController();
  final GlobalKey<ExpansionTileCardState> holidayKey = GlobalKey();
  final GlobalKey<ExpansionTileCardState> penaltiesKey = GlobalKey();
  final GlobalKey<ExpansionTileCardState> salaryKey = GlobalKey();
  final GlobalKey<ExpansionTileCardState> order = GlobalKey();
}
