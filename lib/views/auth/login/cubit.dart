
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/logic/shared_preferences.dart';
import 'state.dart';

class LoginCubit extends Cubit<StateLogin> {
  LoginCubit() : super(StateLoginInitial()) {
    loadSavedCredentials();
  }

  final formKey = GlobalKey<FormState>();

  final email = TextEditingController();
  final password = TextEditingController();

  final supabase = Supabase.instance.client;

  // استرجاع بيانات الدخول المحفوظة عند فتح صفحة الدخول
  Future<void> loadSavedCredentials() async {
    try {
      email.text = CashHelper.savedLoginEmail;
      password.text = await CashHelper.getSavedLoginPassword();
    } catch (e) {
      debugPrint('Error loading saved login data: $e');
    }
  }

  Future<void> sentData() async {
    try {
      emit(StateLoginLoading());

      final enteredEmail = email.text.trim();
      final enteredPassword = password.text.trim();

      await supabase.auth.signInWithPassword(
        email: enteredEmail,
        password: enteredPassword,
      );

      final userId = supabase.auth.currentUser!.id;

      await CashHelper.saveLoginData(
        userId: userId,
        email: enteredEmail,
      );

      // حفظ بيانات الحساب الذي سجل الدخول بنجاح
      await CashHelper.saveRememberedCredentials(
        email: enteredEmail,
        password: enteredPassword,
      );

      emit(StateLoginSuccess());
    } on AuthException catch (e) {
      emit(StateLoginError(e.message));
    } catch (e) {
      emit(StateLoginError(e.toString()));
    }
  }

  @override
  Future<void> close() {
    email.dispose();
    password.dispose();
    return super.close();
  }
}
