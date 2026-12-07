import 'dart:async';

import 'package:finora_authentication/l10n/generated/authentication_localizations.dart';
import 'package:finora_authentication/src/presentation/bloc/sign_in_cubit.dart';
import 'package:finora_authentication/src/presentation/navigation/auth_navigation.dart';
import 'package:finora_authentication/src/presentation/widgets/auth_failure_messages.dart';
import 'package:finora_authentication/src/presentation/widgets/auth_scaffold.dart';
import 'package:finora_design_system/finora_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

final class SignInPage extends StatelessWidget {
  const SignInPage({
    required this.createCubit,
    required this.navigation,
    super.key,
  });

  final SignInCubit Function(BuildContext context) createCubit;
  final AuthNavigation navigation;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: createCubit,
    child: _SignInForm(navigation: navigation),
  );
}

class _SignInForm extends StatefulWidget {
  const _SignInForm({required this.navigation});

  final AuthNavigation navigation;

  @override
  State<_SignInForm> createState() => _SignInFormState();
}

class _SignInFormState extends State<_SignInForm> {
  final _passwordFocus = FocusNode();

  @override
  void dispose() {
    _passwordFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AuthenticationLocalizations.of(context);
    final cubit = context.read<SignInCubit>();
    return BlocBuilder<SignInCubit, SignInState>(
      builder: (context, state) => AuthScaffold(
        title: l10n.signInTitle,
        subtitle: l10n.signInSubtitle,
        children: [
          FinoraTextField(
            key: const ValueKey('email'),
            label: l10n.email,
            prefixIcon: Icons.alternate_email_rounded,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.email],
            errorText: state.errors?.email?.authMessage(l10n),
            enabled: !state.isSubmitting,
            onChanged: cubit.emailChanged,
            onSubmitted: (_) => _passwordFocus.requestFocus(),
          ),
          FinoraTextField(
            key: const ValueKey('password'),
            label: l10n.password,
            prefixIcon: Icons.lock_outline_rounded,
            obscure: true,
            focusNode: _passwordFocus,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.password],
            errorText: state.errors?.password?.authMessage(l10n),
            enabled: !state.isSubmitting,
            onChanged: cubit.passwordChanged,
            onSubmitted: (_) => unawaited(cubit.submit()),
          ),
          FailureBanner(
            key: const ValueKey('failure'),
            message: state.failure?.authMessage(l10n),
          ),
          FinoraButton(
            key: const ValueKey('submit'),
            label: l10n.signIn,
            expand: true,
            loading: state.isSubmitting,
            onPressed: () => unawaited(cubit.submit()),
          ),
          Wrap(
            key: const ValueKey('switch'),
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(l10n.noAccountYet, style: context.textTheme.bodyMedium),
              TextButton(
                onPressed: state.isSubmitting
                    ? null
                    : widget.navigation.openRegister,
                child: Text(l10n.createAccount),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
