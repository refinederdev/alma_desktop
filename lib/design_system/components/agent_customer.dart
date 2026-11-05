import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../foundation/agent_palette.dart';
import '../foundation/agent_tokens.g.dart';
import '../foundation/agent_typography.dart';
import 'agent_feedback.dart';

class AgentAvatar extends StatelessWidget {
  const AgentAvatar({super.key, required this.initials, this.size = 36});
  final String initials;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: context.agentPalette.selection,
        borderRadius: BorderRadius.circular(AgentRadius.panel),
      ),
      child: Text(
        initials,
        style: Theme.of(context).textTheme.labelLarge!.copyWith(
          color: context.agentPalette.selectionText,
        ),
      ),
    ),
  );
}

class AgentInquiryRow extends StatefulWidget {
  const AgentInquiryRow({
    super.key,
    required this.name,
    required this.initials,
    required this.title,
    required this.preview,
    required this.time,
    required this.statusLabel,
    required this.onPressed,
    this.tone = AgentTone.neutral,
    this.selected = false,
    this.highlighted = false,
  });
  final String name;
  final String initials;
  final String title;
  final String preview;
  final String time;
  final String statusLabel;
  final VoidCallback onPressed;
  final AgentTone tone;
  final bool selected;
  final bool highlighted;

  @override
  State<AgentInquiryRow> createState() => _AgentInquiryRowState();
}

class _AgentInquiryRowState extends State<AgentInquiryRow> {
  bool focused = false;

  @override
  Widget build(BuildContext context) {
    final p = context.agentPalette;
    final type = Theme.of(context).textTheme;
    return Semantics(
      selected: widget.selected,
      button: true,
      child: Material(
        color: widget.selected
            ? p.selection
            : widget.highlighted
            ? p.infoBackground
            : p.surface,
        borderRadius: BorderRadius.circular(AgentRadius.control),
        child: InkWell(
          onTap: widget.onPressed,
          onFocusChange: (value) => setState(() => focused = value),
          borderRadius: BorderRadius.circular(AgentRadius.control),
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(
                color: focused ? p.focus : Colors.transparent,
                width: 2,
              ),
              borderRadius: BorderRadius.circular(AgentRadius.control),
            ),
            padding: const EdgeInsets.all(AgentSpace.md),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AgentAvatar(initials: widget.initials),
                const SizedBox(width: AgentSpace.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              widget.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: type.titleSmall?.copyWith(
                                fontWeight: widget.highlighted
                                    ? FontWeight.w700
                                    : FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: AgentSpace.sm),
                          Text(
                            widget.time,
                            style: AgentTypography.numeric(
                              type.bodySmall!,
                            ).copyWith(color: p.textSecondary),
                          ),
                        ],
                      ),
                      const SizedBox(height: AgentSpace.xs),
                      Text(
                        widget.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: type.bodyMedium,
                      ),
                      if (widget.preview.isNotEmpty) ...[
                        const SizedBox(height: AgentSpace.xs),
                        Text(
                          widget.preview,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: type.bodySmall!.copyWith(
                            color: p.textSecondary,
                          ),
                        ),
                      ],
                      const SizedBox(height: AgentSpace.sm),
                      AgentStatusBadge(
                        label: widget.statusLabel,
                        tone: widget.tone,
                      ),
                    ],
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

class AgentMessageBubble extends StatelessWidget {
  const AgentMessageBubble({
    super.key,
    required this.body,
    required this.timeLabel,
    this.outgoing = false,
  });
  final String body;
  final String timeLabel;
  final bool outgoing;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final p = context.agentPalette;
      final type = Theme.of(context).textTheme;
      return Align(
        alignment: outgoing
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.centerStart,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: math.min(AgentSize.messageMaximum, box.maxWidth * .86),
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: outgoing ? p.selection : p.surfaceMuted,
              borderRadius: BorderRadius.circular(AgentRadius.panel),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AgentSpace.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(body, style: type.bodyMedium),
                  const SizedBox(height: AgentSpace.sm),
                  Text(
                    timeLabel,
                    style: type.bodySmall!.copyWith(color: p.textSecondary),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}
