/// Shared test support: app pumping, golden configuration, fakes and fixture
/// loading. Depends on nothing feature-specific so every package can use it.
library;

export 'src/fakes/fake_logger.dart';
export 'src/fakes/mutable_clock.dart';
export 'src/fixtures/fixture_loader.dart';
export 'src/goldens/golden_config.dart';
export 'src/pump_app.dart';
