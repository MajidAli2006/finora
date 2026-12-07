import 'package:finora_design_system/finora_design_system.dart';
import 'package:finora_widgetbook/src/use_cases/support.dart';
import 'package:flutter/material.dart';
import 'package:widgetbook/widgetbook.dart';

final atomUseCases = <WidgetbookNode>[
  WidgetbookComponent(
    name: 'FinoraButton',
    useCases: [
      WidgetbookUseCase(
        name: 'Playground',
        builder: (context) {
          final variant = context.knobs.object.dropdown(
            label: 'Variant',
            options: FinoraButtonVariant.values,
            labelBuilder: (v) => v.name,
          );
          final loading = context.knobs.boolean(label: 'Loading');
          final enabled = context.knobs.boolean(
            label: 'Enabled',
            initialValue: true,
          );
          final withIcon = context.knobs.boolean(label: 'Icon');
          return onPage(
            FinoraButton(
              label: context.knobs.string(
                label: 'Label',
                initialValue: 'Continue',
              ),
              variant: variant,
              loading: loading,
              icon: withIcon ? Icons.arrow_forward_rounded : null,
              onPressed: enabled ? () {} : null,
            ),
          );
        },
      ),
      WidgetbookUseCase(
        name: 'All variants',
        builder: (context) => onPage(
          Column(
            mainAxisSize: MainAxisSize.min,
            spacing: FinoraSpacing.md,
            children: [
              for (final variant in FinoraButtonVariant.values)
                FinoraButton(
                  label: variant.name,
                  variant: variant,
                  onPressed: () {},
                ),
              const FinoraButton.primary(label: 'Disabled', onPressed: null),
              FinoraButton.primary(
                label: 'Small',
                size: FinoraButtonSize.small,
                onPressed: () {},
              ),
            ],
          ),
        ),
      ),
    ],
  ),
  WidgetbookComponent(
    name: 'FinoraTextField',
    useCases: [
      WidgetbookUseCase(
        name: 'States',
        builder: (context) {
          final error = context.knobs.stringOrNull(label: 'Error text');
          return onPage(
            width: 360,
            Column(
              mainAxisSize: MainAxisSize.min,
              spacing: FinoraSpacing.lg,
              children: [
                FinoraTextField(
                  label: 'Email',
                  hint: 'you@example.com',
                  helper: 'We never share your email',
                  errorText: error,
                  prefixIcon: Icons.mail_outline_rounded,
                  keyboardType: TextInputType.emailAddress,
                ),
                const FinoraTextField(
                  label: 'Password',
                  obscure: true,
                  prefixIcon: Icons.lock_outline_rounded,
                ),
              ],
            ),
          );
        },
      ),
    ],
  ),
  WidgetbookComponent(
    name: 'FinoraCard',
    useCases: [
      WidgetbookUseCase(
        name: 'Styles',
        builder: (context) => onPage(
          width: 320,
          Column(
            mainAxisSize: MainAxisSize.min,
            spacing: FinoraSpacing.md,
            children: [
              for (final style in FinoraCardStyle.values)
                FinoraCard(
                  style: style,
                  onTap: context.knobs.boolean(label: 'Tappable')
                      ? () {}
                      : null,
                  child: Text(
                    style.name,
                    style: TextStyle(
                      color: style == FinoraCardStyle.brand
                          ? Colors.white
                          : null,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    ],
  ),
  WidgetbookComponent(
    name: 'FinoraBadge',
    useCases: [
      WidgetbookUseCase(
        name: 'Tones',
        builder: (context) => onPage(
          Wrap(
            spacing: FinoraSpacing.sm,
            runSpacing: FinoraSpacing.sm,
            children: [
              for (final tone in FinoraBadgeTone.values)
                FinoraBadge(label: tone.name, tone: tone),
              const FinoraBadge(
                label: 'With icon',
                icon: Icons.bolt_rounded,
                tone: FinoraBadgeTone.accent,
              ),
            ],
          ),
        ),
      ),
    ],
  ),
  WidgetbookComponent(
    name: 'FinoraAvatar',
    useCases: [
      WidgetbookUseCase(
        name: 'Initials and icons',
        builder: (context) => onPage(
          Wrap(
            spacing: FinoraSpacing.md,
            children: [
              for (var i = 0; i < 6; i++)
                FinoraAvatar(initials: 'A${i + 1}', seed: i),
              const FinoraAvatar(icon: Icons.shopping_bag_outlined, seed: 2),
            ],
          ),
        ),
      ),
    ],
  ),
  WidgetbookComponent(
    name: 'Skeleton',
    useCases: [
      WidgetbookUseCase(
        name: 'Loading list',
        builder: (context) => onPage(
          width: 360,
          SkeletonGroup(
            child: Column(
              spacing: FinoraSpacing.lg,
              children: [
                for (var i = 0; i < 4; i++)
                  const Row(
                    spacing: FinoraSpacing.md,
                    children: [
                      FinoraSkeleton.circle(size: 44),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: FinoraSpacing.sm,
                          children: [
                            FinoraSkeleton(width: 160),
                            FinoraSkeleton(width: 100, height: 12),
                          ],
                        ),
                      ),
                      FinoraSkeleton(width: 64),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    ],
  ),
  WidgetbookComponent(
    name: 'FinoraProgressRing',
    useCases: [
      WidgetbookUseCase(
        name: 'Progress',
        builder: (context) {
          final progress = context.knobs.double.slider(
            label: 'Progress',
            initialValue: 0.64,
            max: 1,
          );
          return onPage(
            FinoraProgressRing(
              progress: progress,
              size: 96,
              strokeWidth: 10,
              child: Text('${(progress * 100).round()}%'),
            ),
          );
        },
      ),
    ],
  ),
];
