import 'package:flutter/material.dart';
import '../design_system/components/agent_controls.dart';
import '../design_system/components/agent_feedback.dart';
import '../design_system/foundation/agent_palette.dart';

export '../design_system/components/agent_controls.dart';
export '../design_system/components/agent_customer.dart';
export '../design_system/components/agent_feedback.dart';
export '../design_system/components/aviation_motion.dart';
export '../design_system/foundation/agent_palette.dart';

String deskText(BuildContext context, String english, String arabic) =>
    Localizations.localeOf(context).languageCode == 'ar' ? arabic : english;

String deskInitials(String name) => name
    .trim()
    .split(RegExp(r'\s+'))
    .where((part) => part.isNotEmpty)
    .take(2)
    .map((part) => part.characters.first)
    .join()
    .toUpperCase();

String deskTime(DateTime? date) {
  final local = date?.toLocal();
  return local == null
      ? '—'
      : '${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
}

String deskDate(DateTime? date) =>
    date == null ? '—' : '${date.day}/${date.month}/${date.year}';

class DeskFormField extends StatelessWidget {
  const DeskFormField({
    super.key,
    required this.label,
    required this.controller,
    this.validator,
    this.obscure = false,
    this.suffix,
    this.maxLines = 1,
    this.enabled = true,
    this.onSubmitted,
    this.direction,
    this.hint,
  });
  final String label;
  final TextEditingController controller;
  final String? Function(String?)? validator;
  final bool obscure;
  final Widget? suffix;
  final int maxLines;
  final bool enabled;
  final ValueChanged<String>? onSubmitted;
  final TextDirection? direction;
  final String? hint;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      ExcludeSemantics(
        child: Text(label, style: Theme.of(context).textTheme.labelLarge),
      ),
      const SizedBox(height: 8),
      Semantics(
        label: label,
        child: TextFormField(
          controller: controller,
          validator: validator,
          enabled: enabled,
          obscureText: obscure,
          maxLines: maxLines,
          textDirection: direction,
          onFieldSubmitted: onSubmitted,
          decoration: InputDecoration(hintText: hint, suffixIcon: suffix),
        ),
      ),
    ],
  );
}

class DeskEmpty extends StatelessWidget {
  const DeskEmpty({
    super.key,
    required this.title,
    required this.message,
    this.icon = Icons.inbox_outlined,
    this.action,
    this.onAction,
  });
  final String title, message;
  final IconData icon;
  final String? action;
  final VoidCallback? onAction;
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 36, color: context.agentPalette.primary),
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium!.copyWith(
              color: context.agentPalette.textSecondary,
            ),
          ),
          if (onAction != null) ...[
            const SizedBox(height: 16),
            AgentButton(label: action!, onPressed: onAction),
          ],
        ],
      ),
    ),
  );
}

class DeskLoading extends StatelessWidget {
  const DeskLoading({super.key});
  @override
  Widget build(BuildContext context) => Center(
    child: Semantics(
      label: deskText(context, 'Loading', 'جار التحميل'),
      child: MediaQuery.disableAnimationsOf(context)
          ? const Icon(Icons.hourglass_empty)
          : const CircularProgressIndicator(strokeWidth: 2),
    ),
  );
}

class DeskPage extends StatelessWidget {
  const DeskPage({super.key, required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.all(24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    ),
  );
}

class DeskSection extends StatelessWidget {
  const DeskSection({
    super.key,
    required this.title,
    required this.child,
    this.action,
  });
  final String title;
  final Widget child;
  final Widget? action;
  @override
  Widget build(BuildContext context) => AgentPanel(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            ?action,
          ],
        ),
        const SizedBox(height: 20),
        child,
      ],
    ),
  );
}

class DeskDialog extends StatelessWidget {
  const DeskDialog({
    super.key,
    required this.title,
    required this.child,
    this.actions = const [],
  });
  final String title;
  final Widget child;
  final List<Widget> actions;
  @override
  Widget build(BuildContext context) => Dialog(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    backgroundColor: context.agentPalette.surface,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 520),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 24),
            child,
            if (actions.isNotEmpty) ...[
              const SizedBox(height: 24),
              Wrap(
                alignment: WrapAlignment.end,
                spacing: 12,
                runSpacing: 12,
                children: actions,
              ),
            ],
          ],
        ),
      ),
    ),
  );
}
