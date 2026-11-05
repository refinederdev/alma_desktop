import 'package:flutter/material.dart';

import '../foundation/agent_palette.dart';
import '../foundation/agent_tokens.g.dart';

enum AgentButtonVariant { primary, secondary, quiet, danger }

class AgentButton extends StatelessWidget {
  const AgentButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.variant = AgentButtonVariant.primary,
    this.busy = false,
    this.busyLabel,
  }) : assert(!busy || busyLabel != null);

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final AgentButtonVariant variant;
  final bool busy;
  final String? busyLabel;

  @override
  Widget build(BuildContext context) {
    final motionDisabled = MediaQuery.disableAnimationsOf(context);
    final motion = ButtonStyle(
      animationDuration: motionDisabled ? Duration.zero : AgentMotion.feedback,
    );
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (busy) ...[
          SizedBox.square(
            dimension: 16,
            child: motionDisabled
                ? Icon(
                    Icons.more_horiz,
                    size: 16,
                    color: context.agentPalette.disabledText,
                  )
                : CircularProgressIndicator(
                    strokeWidth: 2,
                    color: context.agentPalette.disabledText,
                  ),
          ),
          const SizedBox(width: AgentSpace.sm),
        ] else if (icon != null) ...[
          Icon(icon, size: 18),
          const SizedBox(width: AgentSpace.sm),
        ],
        Flexible(child: Text(busy ? busyLabel! : label)),
      ],
    );
    final callback = busy ? null : onPressed;
    return switch (variant) {
      AgentButtonVariant.primary => FilledButton(
        onPressed: callback,
        style: motion,
        child: content,
      ),
      AgentButtonVariant.secondary => OutlinedButton(
        onPressed: callback,
        style: motion,
        child: content,
      ),
      AgentButtonVariant.quiet => TextButton(
        onPressed: callback,
        style: motion,
        child: content,
      ),
      AgentButtonVariant.danger => FilledButton(
        onPressed: callback,
        style:
            FilledButton.styleFrom(
                  backgroundColor: context.agentPalette.danger,
                  foregroundColor: Theme.of(context).colorScheme.onError,
                )
                .merge(motion)
                .copyWith(
                  side: WidgetStateProperty.resolveWith(
                    (states) => BorderSide(
                      color: states.contains(WidgetState.focused)
                          ? Theme.of(context).colorScheme.onError
                          : Colors.transparent,
                      width: 2,
                    ),
                  ),
                ),
        child: content,
      ),
    };
  }
}

class AgentTextField extends StatelessWidget {
  const AgentTextField({
    super.key,
    required this.label,
    this.controller,
    this.hint,
    this.helper,
    this.error,
    this.icon,
    this.enabled = true,
    this.obscureText = false,
    this.onChanged,
    this.onSubmitted,
    this.focusNode,
    this.textDirection,
    this.maxLines = 1,
    this.onPaste,
  });

  final String label;
  final TextEditingController? controller;
  final String? hint;
  final String? helper;
  final String? error;
  final IconData? icon;
  final bool enabled;
  final bool obscureText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final FocusNode? focusNode;
  final TextDirection? textDirection;
  final int maxLines;
  final VoidCallback? onPaste;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      ExcludeSemantics(
        child: Text(label, style: Theme.of(context).textTheme.labelLarge),
      ),
      const SizedBox(height: AgentSpace.sm),
      Semantics(
        label: label,
        child: TextField(
          controller: controller,
          focusNode: focusNode,
          enabled: enabled,
          obscureText: obscureText,
          maxLines: maxLines,
          textDirection: textDirection,
          onChanged: onChanged,
          onSubmitted: onSubmitted,
          contextMenuBuilder: (context, state) {
            return AdaptiveTextSelectionToolbar.buttonItems(
              anchors: state.contextMenuAnchors,
              buttonItems: [
                for (final item in state.contextMenuButtonItems)
                  if (onPaste == null ||
                      item.type != ContextMenuButtonType.paste)
                    item,
                if (onPaste != null)
                  ContextMenuButtonItem(
                    type: ContextMenuButtonType.paste,
                    onPressed: () {
                      state.hideToolbar();
                      onPaste!();
                    },
                  ),
              ],
            );
          },
          style: Theme.of(context).textTheme.bodyMedium,
          decoration: InputDecoration(
            hintText: hint,
            helperText: helper,
            helperMaxLines: 3,
            errorText: error,
            errorMaxLines: 3,
            prefixIcon: icon == null ? null : Icon(icon, size: 20),
          ),
        ),
      ),
    ],
  );
}
