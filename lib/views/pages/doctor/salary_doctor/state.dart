
abstract class SalaryDoctorState {}

class SalaryDoctorInitialState extends SalaryDoctorState {}

class SalaryDoctorLoadingState extends SalaryDoctorState {}

class SalaryDoctorSuccessState extends SalaryDoctorState {}

class SalaryDoctorErrorState extends SalaryDoctorState {
  final String message;
  SalaryDoctorErrorState(this.message);
}
