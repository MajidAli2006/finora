/// Savings goals: targets, contributions, pacing and suggestions.
library;

export 'l10n/generated/savings_goals_localizations.dart';
export 'src/di/savings_goals_module.dart';
export 'src/domain/entities/goal_icon.dart';
export 'src/domain/entities/new_savings_goal.dart';
export 'src/domain/entities/savings_goal.dart';
export 'src/domain/repositories/savings_goal_repository.dart';
export 'src/domain/services/contribution_planner.dart';
export 'src/domain/services/savings_goal_validator.dart';
export 'src/presentation/bloc/savings_goals_cubit.dart';
export 'src/presentation/bloc/savings_goals_state.dart';
export 'src/presentation/navigation/savings_goals_navigation.dart';
export 'src/presentation/pages/savings_goal_detail_page.dart';
export 'src/presentation/pages/savings_goals_page.dart';
export 'src/presentation/sheets/contribute_sheet.dart';
export 'src/presentation/sheets/goal_form_sheet.dart';
export 'src/presentation/widgets/goal_card.dart';
export 'src/presentation/widgets/goal_formatting.dart';
export 'src/presentation/widgets/goal_icon_presentation.dart';
export 'src/presentation/widgets/pace_badge.dart';
