import 'package:finora_feature_flags/finora_feature_flags.dart';
import 'package:finora_settings/finora_settings.dart';
import 'package:finora_storage/finora_storage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late FeatureFlags flags;

  setUp(() {
    flags = FeatureFlags(
      registry: FinoraFlags.all,
      overrides: OverrideFeatureFlagSource(InMemoryKeyValueStore()),
    );
  });

  tearDown(() => flags.dispose());

  test('starts from the live snapshot and reflects overrides', () async {
    await flags.load();
    final cubit = FeatureFlagInspectorCubit(flags);
    expect(cubit.state.flags.length, FinoraFlags.all.length);
    expect(cubit.state.supportsOverrides, isTrue);
    expect(cubit.state.hasOverrides, isFalse);

    await cubit.setBool(FinoraFlags.spendingForecast, value: true);
    final forecast = cubit.state.flags.singleWhere(
      (f) => f.flag == FinoraFlags.spendingForecast,
    );
    expect(forecast.value, isTrue);
    expect(forecast.origin, FlagValueOrigin.override);
    expect(flags.isEnabled(FinoraFlags.spendingForecast), isTrue);

    await cubit.clearAll();
    expect(cubit.state.hasOverrides, isFalse);
    await cubit.close();
  });

  test('setFromText parses by the flag type and rejects garbage', () async {
    await flags.load();
    final cubit = FeatureFlagInspectorCubit(flags);
    expect(
      await cubit.setFromText(FinoraFlags.transactionsPageSize, '40'),
      isTrue,
    );
    expect(flags.valueOf(FinoraFlags.transactionsPageSize), 40);
    expect(
      await cubit.setFromText(FinoraFlags.transactionsPageSize, 'x'),
      isFalse,
    );
    expect(flags.valueOf(FinoraFlags.transactionsPageSize), 40);
    expect(
      await cubit.setFromText(FinoraFlags.biometricUnlock, 'false'),
      isTrue,
    );
    expect(flags.isEnabled(FinoraFlags.biometricUnlock), isFalse);
    await cubit.close();
  });
}
