abstract class SignUpState {
  const SignUpState();
}

class SignUpInitial extends SignUpState {
  const SignUpInitial();
}

class SignUpLoading extends SignUpState {
  const SignUpLoading();
}

class SignUpSuccess<T> extends SignUpState {
  const SignUpSuccess(this.data);
  final T data;
}

class SignUpError extends SignUpState {
  const SignUpError({required this.error});
  final String error;
}
