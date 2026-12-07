import 'package:equatable/equatable.dart';
import 'package:finora_security/finora_security.dart';
import 'package:finora_settings/src/domain/entities/app_preferences.dart';

enum SettingsStatus { loading, ready }

final class SettingsState extends Equatable {
  const SettingsState({
    this.status = SettingsStatus.loading,
    this.preferences = AppPreferences.defaults,
    this.biometrics = BiometricAvailability.unsupported,
    this.isVerifyingBiometrics = false,
  });

  final SettingsStatus status;
  final AppPreferences preferences;

  /// What the device can do, probed once on load.
  final BiometricAvailability biometrics;
  final bool isVerifyingBiometrics;

  SettingsState copyWith({
    SettingsStatus? status,
    AppPreferences? preferences,
    BiometricAvailability? biometrics,
    bool? isVerifyingBiometrics,
  }) => SettingsState(
    status: status ?? this.status,
    preferences: preferences ?? this.preferences,
    biometrics: biometrics ?? this.biometrics,
    isVerifyingBiometrics: isVerifyingBiometrics ?? this.isVerifyingBiometrics,
  );

  @override
  List<Object?> get props => [
    status,
    preferences,
    biometrics,
    isVerifyingBiometrics,
  ];
}
