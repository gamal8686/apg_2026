import 'package:flutter/cupertino.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class InputValidator {
  static String? phoneValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your Email';
    }
    return null;
  }

  static String? passwordValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'كلمة  يجب أن تكون اكثر من 10 حرفًا';
    } else if (value.length > 20) {
      return 'كلمة  يجب أن تكون أقل من 15 حرفًا';
    }
    return null;
  }

  static String? tenWords(String? value) {
    if (value == null || value.isEmpty) {
      return 'يجب أن تكون أكثر من 5 حرفًا';
    } else if (value.length > 10) {
      return 'يجب أن تكون أقل من 10 حرفًا';
    }
    return null;
  }

  static String? fiveWords(String? value) {
    if (value == null || value.isEmpty) {
      return 'يجب أن تكون أكثر من 3 حرفًا';
    } else if (value.length > 10) {
      return 'يجب أن تكون أقل من 5 حرفًا';
    }
    return null;
  }  static String? thirtyWords(String? value) {
    if (value == null || value.isEmpty) {
      return 'يجب أن تكون أكثر من 25 حرفًا';
    } else if (value.length > 10) {
      return 'يجب أن تكون أقل من 30 حرفًا';
    }
    return null;
  }
}
