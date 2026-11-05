import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../design_system/components/agent_controls.dart';

/// Desktop editing keeps native selection/copy/cut shortcuts while giving the
/// conversation explicit send, newline and rich clipboard behavior.
class DeskReplyField extends StatelessWidget {
  const DeskReplyField({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    required this.helper,
    required this.onSend,
    required this.onPaste,
    required this.enabled,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final String helper;
  final VoidCallback onSend;
  final VoidCallback onPaste;
  final bool enabled;

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    onKeyEvent: (_, event) {
      if (!enabled || event is KeyUpEvent) return KeyEventResult.ignored;
      final keyboard = HardwareKeyboard.instance;
      final enter =
          event.logicalKey == LogicalKeyboardKey.enter ||
          event.logicalKey == LogicalKeyboardKey.numpadEnter;
      final paste =
          event.logicalKey == LogicalKeyboardKey.keyV &&
          (keyboard.isControlPressed || keyboard.isMetaPressed);
      if (!enter && !paste) return KeyEventResult.ignored;
      final value = controller.value;
      if (value.composing.isValid && !value.composing.isCollapsed) {
        return KeyEventResult.ignored;
      }
      if (event is KeyRepeatEvent) return KeyEventResult.handled;
      if (paste) {
        onPaste();
      } else if (keyboard.isShiftPressed) {
        final selection = value.selection;
        final start = selection.isValid ? selection.start : value.text.length;
        final end = selection.isValid ? selection.end : value.text.length;
        controller.value = TextEditingValue(
          text: value.text.replaceRange(start, end, '\n'),
          selection: TextSelection.collapsed(offset: start + 1),
        );
      } else {
        onSend();
      }
      return KeyEventResult.handled;
    },
    child: AgentTextField(
      key: const ValueKey('live-message-composer'),
      label: label,
      hint: hint,
      helper: helper,
      controller: controller,
      enabled: enabled,
      maxLines: 3,
      onPaste: onPaste,
    ),
  );
}
