abstract class SignUpState {
  const SignUpState();
}
class SignUpInitial extends SignUpState { const SignUpInitial(); }
class SignUpLoading extends SignUpState { const SignUpLoading(); }
class SignUpSuccess<T> extends SignUpState {
  final T data;
  const SignUpSuccess(this.data);
}
class SignUpError extends SignUpState {
  final String error;
  const SignUpError({required this.error});
}