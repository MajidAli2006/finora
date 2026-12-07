/// Spending insights: category breakdown, daily pattern, merchants and a
/// month-end forecast, all derived from the transactions feature's data.
library;

export 'l10n/generated/spending_insights_localizations.dart';
export 'src/domain/entities/spending_period.dart';
export 'src/domain/entities/spending_summary.dart';
export 'src/domain/services/spending_analyzer.dart';
export 'src/domain/services/spending_forecaster.dart';
export 'src/presentation/bloc/spending_insights_cubit.dart';
export 'src/presentation/bloc/spending_insights_state.dart';
export 'src/presentation/navigation/spending_insights_navigation.dart';
export 'src/presentation/pages/spending_insights_page.dart';
export 'src/presentation/widgets/spending_formatting.dart';
