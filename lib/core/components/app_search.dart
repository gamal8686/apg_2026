
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AppSearch extends StatelessWidget {
  final String? labelText;
  final Function(String)? onChanged;
  final VoidCallback? onPressed;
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
      keyboardType: TextInputType.text,
      textInputAction: TextInputAction.search,

      style: TextStyle(
        fontFamily: 'Cairo',
        fontSize: 16.sp,
        fontWeight: FontWeight.w600,
        color: const Color(0xff3E2B20),
      ),

      decoration: InputDecoration(
        enabledBorder: OutlineInputBorder(
          borderSide: const BorderSide(
            color: Color(0xff5A3A22),
            width: 2,
          ),
          borderRadius: BorderRadius.circular(8.r),
        ),
        border: OutlineInputBorder(
          borderSide: const BorderSide(
            color: Color(0xff5A3A22),
            width: 2,
          ),
          borderRadius: BorderRadius.circular(25.r),
        ),
        labelText: labelText,
        labelStyle: TextStyle(
          fontFamily: 'Cairo',
          fontSize: 14.sp,
          fontWeight: FontWeight.w600,
          color: const Color(0xff5A3A22),
        ),
        floatingLabelStyle: TextStyle(
          fontFamily: 'Cairo',
          fontSize: 14.sp,
          fontWeight: FontWeight.bold,
          color: const Color(0xff5A3A22),
        ),
        suffixIcon: IconButton(
          icon: const Icon(
            Icons.search,
            size: 30,
            color: Color(0xff5A3A22),
          ),
          onPressed: onPressed,
        ),
      ),
    );
  }
}
