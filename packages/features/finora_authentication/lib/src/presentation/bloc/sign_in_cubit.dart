import 'package:equatable/equatable.dart';
import 'package:finora_analytics/finora_analytics.dart';
import 'package:finora_authentication/src/domain/entities/credentials.dart';
import 'package:finora_authentication/src/domain/repositories/auth_repository.dart';
import 'package:finora_authentication/src/domain/services/auth_validators.dart';
import 'package:finora_core/finora_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

final class SignInState extends Equatable {
  const SignInState({
    this.email = '',
    this.password = '',
    this.errors,
    this.isSubmitting = false,
    this.failure,
    this.isSignedIn = false,
  });

  final String email;
  final String password;

  /// Null until the first submit; after that, kept current on every edit.
  final SignInErrors? errors;
  final bool isSubmitting;
  final Failure? failure;
  final bool isSignedIn;

  SignInState copyWith({
    String? email,
    String? password,
    SignInErrors? Function()? errors,
    bool? isSubmitting,
    Failure? Function()? failure,
    bool? isSignedIn,
  }) => SignInState(
    email: email ?? this.email,
    password: password ?? this.password,
    errors: errors != null ? errors() : this.errors,
    isSubmitting: isSubmitting ?? this.isSubmitting,
    failure: failure != null ? failure() : this.failure,
    isSignedIn: isSignedIn ?? this.isSignedIn,
  );

  @override
  List<Object?> get props => [
    email,
    password,
    errors,
    isSubmitting,
    failure,
    isSignedIn,
  ];
}

/// Sign-in form. Validation errors appear after the first submit and then
/// follow the user's edits; the server failure clears as soon as they type.
final class SignInCubit extends Cubit<SignInState> {
  SignInCubit({
    required this._repository,
    required this._analytics,
  }) : super(const SignInState());

  final AuthRepository _repository;
  final AnalyticsTracker _analytics;

  void emailChanged(String email) => _edit(state.copyWith(email: email));

  void passwordChanged(String password) =>
      _edit(state.copyWith(password: password));

  void _edit(SignInState next) {
    emit(
      next.copyWith(
        errors: () => next.errors == null ? null : _validate(next),
        failure: () => null,
      ),
    );
  }

  SignInErrors _validate(SignInState s) =>
      AuthValidators.signIn(email: s.email, password: s.password);

  Future<void> submit() => _signIn(
    Credentials(email: state.email, password: state.password),
    method: 'password',
    validate: true,
  );

  /// Signs in with a known demo account; skips form validation because the
  /// credentials did not come from the form.
  Future<void> signInWithDemo(Credentials credentials) =>
      _signIn(credentials, method: 'demo', validate: false);

  Future<void> _signIn(
    Credentials credentials, {
    required String method,
    required bool validate,
  }) async {
    if (state.isSubmitting) return;
    if (validate) {
      final errors = _validate(state);
      emit(state.copyWith(errors: () => errors, failure: () => null));
      if (!errors.isValid) return;
    }
    emit(state.copyWith(isSubmitting: true, failure: () => null));
    final result = await _repository.signIn(credentials);
    if (isClosed) return;
    switch (result) {
      case Success():
        _analytics.track(
          AnalyticsEvent('sign_in_succeeded', parameters: {'method': method}),
        );
        emit(state.copyWith(isSubmitting: false, isSignedIn: true));
      case FailureResult(:final failure):
        _analytics.track(
          AnalyticsEvent(
            'sign_in_failed',
            parameters: {
              'method': method,
              'reason': failure.runtimeType.toString(),
            },
          ),
        );
        emit(state.copyWith(isSubmitting: false, failure: () => failure));
    }
  }
}
