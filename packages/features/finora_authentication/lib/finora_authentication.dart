/// Authentication: welcome, sign-in and registration flows backed by the
/// session manager.
library;

export 'l10n/generated/authentication_localizations.dart';
export 'src/data/services/remote_session_renewer.dart';
export 'src/di/authentication_module.dart';
export 'src/domain/entities/auth_user.dart';
export 'src/domain/entities/credentials.dart';
export 'src/domain/repositories/auth_repository.dart';
export 'src/domain/services/auth_validators.dart';
export 'src/presentation/bloc/register_cubit.dart';
export 'src/presentation/bloc/sign_in_cubit.dart';
export 'src/presentation/navigation/auth_navigation.dart';
export 'src/presentation/pages/register_page.dart';
export 'src/presentation/pages/sign_in_page.dart';
export 'src/presentation/pages/welcome_page.dart';
export 'src/presentation/widgets/auth_failure_messages.dart';
export 'src/presentation/widgets/auth_scaffold.dart';
