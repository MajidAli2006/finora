import 'dart:async';

import 'package:finora_authentication/l10n/generated/authentication_localizations.dart';
import 'package:finora_authentication/src/presentation/bloc/register_cubit.dart';
import 'package:finora_authentication/src/presentation/navigation/auth_navigation.dart';
import 'package:finora_authentication/src/presentation/widgets/auth_failure_messages.dart';
import 'package:finora_authentication/src/presentation/widgets/auth_scaffold.dart';
import 'package:finora_design_system/finora_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

final class RegisterPage extends StatelessWidget {
  const RegisterPage({
    required this.createCubit,
    required this.navigation,
    super.key,
  });

  final RegisterCubit Function(BuildContext context) createCubit;
  final AuthNavigation navigation;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: createCubit,
    child: _RegisterForm(navigation: navigation),
  );
}

/// The form owns the focus order: a keyboard's "next" action hands focus to
/// the following field explicitly, because the password fields' reveal
/// toggles sit in the default traversal order (so keyboard users can reach
/// them) and would otherwise take the focus and dismiss the keyboard.
class _RegisterForm extends StatefulWidget {
  const _RegisterForm({required this.navigation});

  final AuthNavigation navigation;

  @override
  State<_RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends State<_RegisterForm> {
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _confirmFocus = FocusNode();

  @override
  void dispose() {
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _confirmFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AuthenticationLocalizations.of(context);
    final cubit = context.read<RegisterCubit>();
    return BlocBuilder<RegisterCubit, RegisterState>(
      builder: (context, state) {
        final errors = state.errors;
        return AuthScaffold(
          title: l10n.registerTitle,
          subtitle: l10n.registerSubtitle,
          children: [
            FinoraTextField(
              key: const ValueKey('name'),
              label: l10n.displayName,
              prefixIcon: Icons.person_outline_rounded,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.name],
              errorText: errors?.displayName?.authMessage(l10n),
              enabled: !state.isSubmitting,
              onChanged: cubit.displayNameChanged,
              onSubmitted: (_) => _emailFocus.requestFocus(),
            ),
            FinoraTextField(
              key: const ValueKey('email'),
              label: l10n.email,
              prefixIcon: Icons.alternate_email_rounded,
              focusNode: _emailFocus,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              errorText: errors?.email?.authMessage(l10n),
              enabled: !state.isSubmitting,
              onChanged: cubit.emailChanged,
              onSubmitted: (_) => _passwordFocus.requestFocus(),
            ),
            FinoraTextField(
              key: const ValueKey('password'),
              label: l10n.password,
              helper: l10n.passwordRules,
              prefixIcon: Icons.lock_outline_rounded,
              obscure: true,
              focusNode: _passwordFocus,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.newPassword],
              errorText: errors?.password?.authMessage(l10n),
              enabled: !state.isSubmitting,
              onChanged: cubit.passwordChanged,
              onSubmitted: (_) => _confirmFocus.requestFocus(),
            ),
            FinoraTextField(
              key: const ValueKey('confirm'),
              label: l10n.confirmPassword,
              prefixIcon: Icons.lock_outline_rounded,
              obscure: true,
              focusNode: _confirmFocus,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.newPassword],
              errorText: errors?.confirmPassword?.authMessage(l10n),
              enabled: !state.isSubmitting,
              onChanged: cubit.confirmPasswordChanged,
              onSubmitted: (_) => unawaited(cubit.submit()),
            ),
            FailureBanner(
              key: const ValueKey('failure'),
              message: state.failure?.authMessage(l10n),
            ),
            FinoraButton(
              key: const ValueKey('submit'),
              label: l10n.createAccount,
              expand: true,
              loading: state.isSubmitting,
              onPressed: () => unawaited(cubit.submit()),
            ),
            Wrap(
              key: const ValueKey('switch'),
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  l10n.alreadyHaveAccount,
                  style: context.textTheme.bodyMedium,
                ),
                TextButton(
                  onPressed: state.isSubmitting
                      ? null
                      : widget.navigation.openSignIn,
                  child: Text(l10n.signIn),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
