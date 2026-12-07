import 'package:equatable/equatable.dart';
import 'package:finora_analytics/finora_analytics.dart';
import 'package:finora_authentication/src/domain/entities/credentials.dart';
import 'package:finora_authentication/src/domain/repositories/auth_repository.dart';
import 'package:finora_authentication/src/domain/services/auth_validators.dart';
import 'package:finora_core/finora_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

final class RegisterState extends Equatable {
  const RegisterState({
    this.displayName = '',
    this.email = '',
    this.password = '',
    this.confirmPassword = '',
    this.errors,
    this.isSubmitting = false,
    this.failure,
    this.isRegistered = false,
  });

  final String displayName;
  final String email;
  final String password;
  final String confirmPassword;
  final RegistrationErrors? errors;
  final bool isSubmitting;
  final Failure? failure;
  final bool isRegistered;

  RegisterState copyWith({
    String? displayName,
    String? email,
    String? password,
    String? confirmPassword,
    RegistrationErrors? Function()? errors,
    bool? isSubmitting,
    Failure? Function()? failure,
    bool? isRegistered,
  }) => RegisterState(
    displayName: displayName ?? this.displayName,
    email: email ?? this.email,
    password: password ?? this.password,
    confirmPassword: confirmPassword ?? this.confirmPassword,
    errors: errors != null ? errors() : this.errors,
    isSubmitting: isSubmitting ?? this.isSubmitting,
    failure: failure != null ? failure() : this.failure,
    isRegistered: isRegistered ?? this.isRegistered,
  );

  @override
  List<Object?> get props => [
    displayName,
    email,
    password,
    confirmPassword,
    errors,
    isSubmitting,
    failure,
    isRegistered,
  ];
}

final class RegisterCubit extends Cubit<RegisterState> {
  RegisterCubit({
    required this._repository,
    required this._analytics,
  }) : super(const RegisterState());

  final AuthRepository _repository;
  final AnalyticsTracker _analytics;

  void displayNameChanged(String value) =>
      _edit(state.copyWith(displayName: value));

  void emailChanged(String value) => _edit(state.copyWith(email: value));

  void passwordChanged(String value) => _edit(state.copyWith(password: value));

  void confirmPasswordChanged(String value) =>
      _edit(state.copyWith(confirmPassword: value));

  void _edit(RegisterState next) => emit(
    next.copyWith(
      errors: () => next.errors == null ? null : _validate(next),
      failure: () => null,
    ),
  );

  RegistrationErrors _validate(RegisterState s) => AuthValidators.registration(
    displayName: s.displayName,
    email: s.email,
    password: s.password,
    confirmPassword: s.confirmPassword,
  );

  Future<void> submit() async {
    if (state.isSubmitting) return;
    final errors = _validate(state);
    emit(state.copyWith(errors: () => errors, failure: () => null));
    if (!errors.isValid) return;
    emit(state.copyWith(isSubmitting: true));
    final result = await _repository.register(
      RegistrationDetails(
        displayName: state.displayName,
        email: state.email,
        password: state.password,
      ),
    );
    if (isClosed) return;
    switch (result) {
      case Success():
        _analytics.track(AnalyticsEvent('registration_succeeded'));
        emit(state.copyWith(isSubmitting: false, isRegistered: true));
      case FailureResult(:final failure):
        _analytics.track(
          AnalyticsEvent(
            'registration_failed',
            parameters: {'reason': failure.runtimeType.toString()},
          ),
        );
        emit(state.copyWith(isSubmitting: false, failure: () => failure));
    }
  }
}
