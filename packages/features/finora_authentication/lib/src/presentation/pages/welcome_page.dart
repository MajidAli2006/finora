import 'dart:async';
import 'dart:math' as math;

import 'package:finora_authentication/l10n/generated/authentication_localizations.dart';
import 'package:finora_authentication/src/domain/entities/credentials.dart';
import 'package:finora_authentication/src/presentation/bloc/sign_in_cubit.dart';
import 'package:finora_authentication/src/presentation/navigation/auth_navigation.dart';
import 'package:finora_authentication/src/presentation/widgets/auth_failure_messages.dart';
import 'package:finora_design_system/finora_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// First screen for signed-out users. In the demo flavour it also offers a
/// one-tap sign-in with the sample account.
final class WelcomePage extends StatelessWidget {
  const WelcomePage({
    required this.createSignInCubit,
    required this.navigation,
    super.key,
    this.demoCredentials,
  });

  final SignInCubit Function(BuildContext context) createSignInCubit;
  final AuthNavigation navigation;

  /// When set, a "try the demo" button signs in with these credentials.
  final Credentials? demoCredentials;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: createSignInCubit,
    child: _WelcomeView(
      navigation: navigation,
      demoCredentials: demoCredentials,
    ),
  );
}

class _WelcomeView extends StatelessWidget {
  const _WelcomeView({required this.navigation, required this.demoCredentials});

  final AuthNavigation navigation;
  final Credentials? demoCredentials;

  @override
  Widget build(BuildContext context) {
    final l10n = AuthenticationLocalizations.of(context);
    final colors = context.finoraColors;
    final demo = demoCredentials;
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const _AmbientBackdrop(),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: BlocConsumer<SignInCubit, SignInState>(
                  listenWhen: (previous, current) =>
                      previous.failure != current.failure &&
                      current.failure != null,
                  listener: (context, state) => FinoraFeedback.show(
                    context,
                    state.failure!.authMessage(l10n),
                    tone: FeedbackTone.error,
                  ),
                  // The brand block sits at the bottom of the free space;
                  // when large text makes the content taller than the
                  // viewport the whole page scrolls instead of clipping.
                  builder: (context, state) => LayoutBuilder(
                    builder: (context, constraints) => SingleChildScrollView(
                      padding: const EdgeInsets.all(FinoraSpacing.xl),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight:
                              constraints.maxHeight - FinoraSpacing.xl * 2,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            StaggeredColumn(
                              spacing: FinoraSpacing.lg,
                              children: [
                                const _BrandMark(key: ValueKey('mark')),
                                Text(
                                  l10n.appName,
                                  key: const ValueKey('name'),
                                  style: context.textTheme.displayMedium
                                      ?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: -1,
                                      ),
                                ),
                                Text(
                                  l10n.tagline,
                                  key: const ValueKey('tagline'),
                                  style: context.textTheme.headlineSmall
                                      ?.copyWith(color: colors.textSecondary),
                                ),
                                Text(
                                  l10n.welcomeBody,
                                  key: const ValueKey('body'),
                                  style: context.textTheme.bodyLarge?.copyWith(
                                    color: colors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: FinoraSpacing.xxl),
                            StaggeredColumn(
                              spacing: FinoraSpacing.md,
                              stagger: FinoraMotion.stagger * 2,
                              children: [
                                FinoraButton(
                                  key: const ValueKey('sign-in'),
                                  label: l10n.signIn,
                                  expand: true,
                                  onPressed: state.isSubmitting
                                      ? null
                                      : navigation.openSignIn,
                                ),
                                FinoraButton(
                                  key: const ValueKey('register'),
                                  label: l10n.createAccount,
                                  variant: FinoraButtonVariant.secondary,
                                  expand: true,
                                  onPressed: state.isSubmitting
                                      ? null
                                      : navigation.openRegister,
                                ),
                                if (demo != null)
                                  Column(
                                    key: const ValueKey('demo'),
                                    children: [
                                      FinoraButton(
                                        label: l10n.tryDemo,
                                        variant: FinoraButtonVariant.ghost,
                                        icon: Icons.play_circle_outline_rounded,
                                        expand: true,
                                        loading: state.isSubmitting,
                                        onPressed: () => unawaited(
                                          context
                                              .read<SignInCubit>()
                                              .signInWithDemo(demo),
                                        ),
                                      ),
                                      Text(
                                        l10n.demoHint,
                                        style: context.textTheme.bodySmall
                                            ?.copyWith(color: colors.textMuted),
                                        textAlign: TextAlign.center,
                                      ),
                                    ],
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BrandMark extends StatelessWidget {
  const _BrandMark({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.finoraColors;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Semantics(
        image: true,
        label: AuthenticationLocalizations.of(context).appName,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: colors.brandGradient,
            borderRadius: FinoraRadii.card,
            boxShadow: FinoraShadows.raised(colors.shadow),
          ),
          child: const SizedBox.square(
            dimension: 72,
            child: Icon(
              Icons.auto_graph_rounded,
              color: Colors.white,
              size: 40,
            ),
          ),
        ),
      ),
    );
  }
}

/// Two soft gradient blobs that drift slowly behind the content. Honour
/// reduced motion by holding still, and never run while unmounted.
class _AmbientBackdrop extends StatefulWidget {
  const _AmbientBackdrop();

  @override
  State<_AmbientBackdrop> createState() => _AmbientBackdropState();
}

class _AmbientBackdropState extends State<_AmbientBackdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 14),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MotionPreferences.reduceMotion(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      unawaited(_controller.repeat());
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.finoraColors;
    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => CustomPaint(
          painter: _BlobPainter(
            progress: _controller.value,
            primary: colors.accent.withValues(alpha: 0.18),
            secondary: colors.income.withValues(alpha: 0.14),
          ),
        ),
      ),
    );
  }
}

class _BlobPainter extends CustomPainter {
  const _BlobPainter({
    required this.progress,
    required this.primary,
    required this.secondary,
  });

  final double progress;
  final Color primary;
  final Color secondary;

  @override
  void paint(Canvas canvas, Size size) {
    final angle = progress * 2 * math.pi;
    final a = Offset(
      size.width * (0.8 + 0.08 * math.cos(angle)),
      size.height * (0.18 + 0.06 * math.sin(angle)),
    );
    final b = Offset(
      size.width * (0.15 + 0.07 * math.sin(angle * 0.8)),
      size.height * (0.72 + 0.05 * math.cos(angle * 0.8)),
    );
    canvas
      ..drawCircle(
        a,
        size.shortestSide * 0.45,
        Paint()
          ..color = primary
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 60),
      )
      ..drawCircle(
        b,
        size.shortestSide * 0.38,
        Paint()
          ..color = secondary
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 60),
      );
  }

  @override
  bool shouldRepaint(_BlobPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.primary != primary ||
      oldDelegate.secondary != secondary;
}
