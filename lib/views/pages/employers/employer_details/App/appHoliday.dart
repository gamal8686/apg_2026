import 'package:expansion_tile_card/expansion_tile_card.dart';
import 'package:flutter/material.dart';

import '../../../../../core/components/app_button.dart';
import '../../../../../core/logic/helper_methods.dart';
import '../../holidays/holiday/view.dart';

class AppHoliday extends StatelessWidget {
  final int employeeId;
  final GlobalKey<State<StatefulWidget>> tileKey;

  const AppHoliday({
    super.key,
    required this.employeeId,
    required this.tileKey,
  });

  @override
  Widget build(BuildContext context) {
    return ExpansionTileCard(
      key: tileKey,
      onExpansionChanged: (isExpanded) {
        if (isExpanded) {
          Future.delayed(const Duration(milliseconds: 300), () {
            Scrollable.ensureVisible(
              tileKey.currentContext!,
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeInOut,
            );
          });
        }
      },
      baseColor: Colors.grey[200],
      expandedColor: Colors.white,
      title: const Text(
        'سجل الاجازات',
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              AppButton(
                text: 'الاجازات',
                onPressed: () {
                  goTo(HolidayDetailsView(employeeId: employeeId));
                },
                width: double.infinity,
              ),
            ],
          ),
        ),
      ],
    );
  }
}