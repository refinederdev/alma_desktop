import 'package:flutter/material.dart';

import '../foundation/agent_palette.dart';
import '../foundation/agent_tokens.g.dart';
import 'agent_controls.dart';

enum AgentTone { neutral, positive, warning, danger, info }

extension AgentToneStyle on AgentTone {
  (Color, Color, IconData) resolve(AgentPalette p) => switch (this) {
    AgentTone.neutral => (
      p.textSecondary,
      p.surfaceMuted,
      Icons.circle_outlined,
    ),
    AgentTone.positive => (
      p.positive,
      p.positiveBackground,
      Icons.check_circle_outline,
    ),
    AgentTone.warning => (
      p.warning,
      p.warningBackground,
      Icons.schedule_outlined,
    ),
    AgentTone.danger => (p.danger, p.dangerBackground, Icons.error_outline),
    AgentTone.info => (p.info, p.infoBackground, Icons.info_outline),
  };
}

class AgentStatusBadge extends StatelessWidget {
  const AgentStatusBadge({
    super.key,
    required this.label,
    this.tone = AgentTone.neutral,
  });

  final String label;
  final AgentTone tone;

  @override
  Widget build(BuildContext context) {
    final (foreground, background, icon) = tone.resolve(context.agentPalette);
    return Semantics(
      label: label,
      child: ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(AgentRadius.badge),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AgentSpace.sm,
              vertical: AgentSpace.xs,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 14, color: foreground),
                const SizedBox(width: AgentSpace.xs),
                Flexible(
                  child: Text(
                    label,
                    style: Theme.of(
                      context,
                    ).textTheme.labelSmall!.copyWith(color: foreground),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AgentNotice extends StatelessWidget {
  const AgentNotice({
    super.key,
    required this.title,
    required this.message,
    this.tone = AgentTone.info,
    this.actionLabel,
    this.onAction,
  }) : assert((actionLabel == null) == (onAction == null));

  final String title;
  final String message;
  final AgentTone tone;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final (foreground, background, icon) = tone.resolve(context.agentPalette);
    return Semantics(
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(AgentRadius.control),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AgentSpace.lg),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: foreground, size: 20),
              const SizedBox(width: AgentSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(
                        context,
                      ).textTheme.titleSmall!.copyWith(color: foreground),
                    ),
                    const SizedBox(height: AgentSpace.xs),
                    Text(
                      message,
                      style: Theme.of(
                        context,
                      ).textTheme.bodyMedium!.copyWith(color: foreground),
                    ),
                    if (onAction != null) ...[
                      const SizedBox(height: AgentSpace.sm),
                      AgentButton(
                        label: actionLabel!,
                        onPressed: onAction,
                        variant: AgentButtonVariant.secondary,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AgentPanel extends StatelessWidget {
  const AgentPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AgentSpace.xl),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: context.agentPalette.surface,
      border: Border.all(color: context.agentPalette.border),
      borderRadius: BorderRadius.circular(AgentRadius.panel),
    ),
    child: Padding(padding: padding, child: child),
  );
}
