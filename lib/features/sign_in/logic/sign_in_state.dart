abstract class SignInState {
  const SignInState();
}

class SignInInitial extends SignInState {
  const SignInInitial();
}

class SignInLoading extends SignInState {
  const SignInLoading();
}

class SignInSuccess<T> extends SignInState {
  const SignInSuccess(this.data);
  final T data;
}

class SignInError extends SignInState {
  const SignInError({required this.error});
  final String error;
}
