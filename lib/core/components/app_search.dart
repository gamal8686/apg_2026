
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AppSearch extends StatelessWidget {
  final String? labelText;
  final Function(String)? onChanged;
  final Function()? onPressed;
  final TextEditingController? controller;

  const AppSearch({
    super.key,
    this.onPressed,
    this.labelText,
    this.onChanged,
    this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      onTap: () {},
      keyboardType: const TextInputType.numberWithOptions(),
      decoration: InputDecoration(
        enabledBorder: OutlineInputBorder(
          borderSide: const BorderSide(
            color: Colors.black,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(8.r),
        ),
        border: OutlineInputBorder(
          borderSide: const BorderSide(
            color: Colors.black,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(25.r),
        ),
        labelText: labelText,
        suffixIcon: IconButton(
          icon: const Icon(Icons.search, size: 30),
          onPressed: onPressed,
        ),
      ),
    );
  }
}
