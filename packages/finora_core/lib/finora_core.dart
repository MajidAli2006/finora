/// Framework-free primitives shared by every Finora package.
///
/// This package deliberately depends on nothing from Flutter, Dio, Firebase
/// or storage libraries so that domain layers can import it freely.
library;

export 'src/cancellation/cancellation_token.dart';
export 'src/environment/app_environment.dart';
export 'src/environment/simulation_config.dart';
export 'src/identity/id_generator.dart';
export 'src/logging/log_level.dart';
export 'src/logging/logger.dart';
export 'src/money/currency.dart';
export 'src/money/money.dart';
export 'src/money/money_formatter.dart';
export 'src/pagination/page.dart';
export 'src/pagination/page_request.dart';
export 'src/redaction/sensitive_data_redactor.dart';
export 'src/result/failure.dart';
export 'src/result/result.dart';
export 'src/simulation/latency_simulator.dart';
export 'src/time/clock.dart';
export 'src/time/date_range.dart';
export 'src/time/month.dart';
export 'src/validation/input_validators.dart';
export 'src/validation/validation_error.dart';
