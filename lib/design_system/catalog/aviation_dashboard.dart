import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../components/agent_controls.dart';
import '../components/agent_customer.dart';
import '../components/agent_feedback.dart';
import '../components/aviation_motion.dart';
import '../foundation/agent_palette.dart';
import '../foundation/agent_typography.dart';

/// Sample dashboard composition using the fields in ALMA's existing contracts.
class AviationDashboard extends StatelessWidget {
  const AviationDashboard({
    super.key,
    required this.tr,
    required this.onInquiry,
    required this.onOpenInquiries,
    required this.onOpenCalls,
  });
  final String Function(String) tr;
  final ValueChanged<int> onInquiry;
  final VoidCallback onOpenInquiries;
  final VoidCallback onOpenCalls;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _DashboardHero(tr: tr, onOpenInquiries: onOpenInquiries),
        const SizedBox(height: 20),
        LayoutBuilder(
          builder: (context, box) => Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              for (final (label, value, asset, caption) in [
                ('openInquiries', 42, aircraftAsset, 'activeRequests'),
                ('wonDeals', 128, luggageAsset, 'closedSuccessfully'),
                ('sentMessages', 326, headsetAsset, 'customerReplies'),
                ('replyRate', 94, '', 'receivedMessages'),
              ])
                SizedBox(
                  width: (box.maxWidth - 48) / 4,
                  child: _MetricCard(
                    label: tr(label),
                    value: value,
                    asset: asset,
                    caption: tr(caption),
                    percent: label == 'replyRate',
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 7,
              child: _InquiryQueue(
                tr: tr,
                onInquiry: onInquiry,
                onViewAll: onOpenInquiries,
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              flex: 4,
              child: Column(
                children: [
                  _MessageActivity(tr: tr),
                  const SizedBox(height: 16),
                  _ShiftCard(tr: tr, onOpenCalls: onOpenCalls),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _DashboardHero extends StatelessWidget {
  const _DashboardHero({required this.tr, required this.onOpenInquiries});
  final String Function(String) tr;
  final VoidCallback onOpenInquiries;

  @override
  Widget build(BuildContext context) {
    final p = context.agentPalette;
    final type = Theme.of(context).textTheme;
    return Container(
      key: const ValueKey('aviation-hero'),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(
          begin: AlignmentDirectional.centerStart,
          end: AlignmentDirectional.centerEnd,
          colors: [p.heroStart, p.heroEnd],
        ),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(28, 20, 20, 20),
        child: Row(
          children: [
            Expanded(
              flex: 6,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tr('welcome'),
                    style: type.labelLarge!.copyWith(color: p.selectionText),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    tr('takeoffTitle'),
                    style: type.headlineMedium!.copyWith(
                      fontWeight: FontWeight.w700,
                      height: 1.32,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    tr('takeoffBody'),
                    style: type.bodyMedium!.copyWith(color: p.textSecondary),
                  ),
                  const SizedBox(height: 18),
                  AgentButton(
                    label: tr('openInquiries'),
                    onPressed: onOpenInquiries,
                    icon: Icons.flight_takeoff_rounded,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              flex: 4,
              child: SizedBox(
                height: 190,
                child: TakeoffAircraft(replayLabel: tr('replayFlight')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricCard extends StatefulWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    required this.asset,
    required this.caption,
    this.percent = false,
  });
  final String label;
  final int value;
  final String asset;
  final String caption;
  final bool percent;
  @override
  State<_MetricCard> createState() => _MetricCardState();
}

class _MetricCardState extends State<_MetricCard> {
  bool hovered = false;
  @override
  Widget build(BuildContext context) {
    final p = context.agentPalette;
    final type = Theme.of(context).textTheme;
    return MouseRegion(
      onEnter: (_) => setState(() => hovered = true),
      onExit: (_) => setState(() => hovered = false),
      child: AnimatedContainer(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 160),
        transform: Matrix4.translationValues(0, hovered ? -3 : 0, 0),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: hovered ? p.primary.withValues(alpha: .4) : p.border,
          ),
          boxShadow: [
            if (hovered)
              BoxShadow(
                color: p.primary.withValues(alpha: .08),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.label,
                        style: type.bodySmall!.copyWith(color: p.textSecondary),
                      ),
                      const SizedBox(height: 10),
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: widget.value.toDouble()),
                        duration: MediaQuery.disableAnimationsOf(context)
                            ? Duration.zero
                            : const Duration(milliseconds: 900),
                        builder: (context, value, _) => Text(
                          '${value.round()}${widget.percent ? '%' : ''}',
                          style: AgentTypography.numeric(
                            type.headlineMedium!,
                          ).copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ),
                if (widget.asset.isNotEmpty)
                  Image.asset(
                    widget.asset,
                    width: 54,
                    height: 54,
                    cacheWidth: 180,
                    excludeFromSemantics: true,
                  )
                else
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [p.selection, p.surfaceMuted],
                      ),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Icon(
                      Icons.percent_rounded,
                      color: p.primary,
                      size: 26,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              widget.caption,
              style: type.bodySmall!.copyWith(color: p.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

class _InquiryQueue extends StatelessWidget {
  const _InquiryQueue({
    required this.tr,
    required this.onInquiry,
    required this.onViewAll,
  });
  final String Function(String) tr;
  final ValueChanged<int> onInquiry;
  final VoidCallback onViewAll;
  @override
  Widget build(BuildContext context) {
    final p = context.agentPalette;
    final type = Theme.of(context).textTheme;
    return AgentPanel(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(tr('recentInquiries'), style: type.titleMedium),
              ),
              AgentButton(
                label: tr('viewAll'),
                onPressed: onViewAll,
                variant: AgentButtonVariant.quiet,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            tr('recentBody'),
            style: type.bodySmall!.copyWith(color: p.textSecondary),
          ),
          const SizedBox(height: 16),
          for (var index = 0; index < 3; index++) ...[
            if (index > 0) const Divider(height: 1),
            InkWell(
              key: ValueKey('dashboard-inquiry-$index'),
              onTap: () => onInquiry(index),
              borderRadius: BorderRadius.circular(10),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Row(
                  children: [
                    AgentAvatar(
                      initials: Directionality.of(context) == TextDirection.rtl
                          ? ['ن', 'ع', 'س'][index]
                          : ['NA', 'OH', 'SM'][index],
                      size: 38,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tr(['dubai', 'cairo', 'hotel'][index]),
                            style: type.titleSmall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            tr(['nadia', 'omar', 'sara'][index]),
                            style: type.bodySmall!.copyWith(
                              color: p.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    AgentStatusBadge(
                      label: tr(index == 1 ? 'won' : 'open'),
                      tone: index == 1 ? AgentTone.positive : AgentTone.info,
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      Directionality.of(context) == TextDirection.rtl
                          ? Icons.chevron_left_rounded
                          : Icons.chevron_right_rounded,
                      color: p.textSecondary,
                      size: 20,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _MessageActivity extends StatelessWidget {
  const _MessageActivity({required this.tr});
  final String Function(String) tr;
  @override
  Widget build(BuildContext context) {
    final p = context.agentPalette;
    final type = Theme.of(context).textTheme;
    final reduced = MediaQuery.disableAnimationsOf(context);
    return AgentPanel(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(tr('messageActivity'), style: type.titleSmall),
              ),
              Text(
                tr('sevenDays'),
                style: type.bodySmall!.copyWith(color: p.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: reduced
                ? Duration.zero
                : const Duration(milliseconds: 1100),
            curve: Curves.easeOutCubic,
            builder: (context, progress, _) => SizedBox(
              width: double.infinity,
              height: 82,
              child: CustomPaint(
                size: const Size(double.infinity, 82),
                painter: _ActivityBars(
                  progress,
                  p.primary,
                  p.border,
                  Directionality.of(context) == TextDirection.rtl,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final day in [
                'thu',
                'fri',
                'sat',
                'sun',
                'mon',
                'tue',
                'wed',
              ])
                Text(
                  tr(day),
                  style: type.bodySmall!.copyWith(color: p.textSecondary),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActivityBars extends CustomPainter {
  _ActivityBars(this.progress, this.color, this.line, this.rtl);
  final double progress;
  final Color color;
  final Color line;
  final bool rtl;
  @override
  void paint(Canvas canvas, Size size) {
    final values = [.38, .65, .47, .83, .58, .92, .73];
    final step = size.width / values.length;
    for (var i = 0; i < 3; i++) {
      final y = size.height / 3 * i;
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        Paint()
          ..color = line
          ..strokeWidth = .6,
      );
    }
    for (var i = 0; i < values.length; i++) {
      final height = (size.height - 5) * values[i] * progress;
      final rect = Rect.fromLTWH(
        step * (rtl ? values.length - 1 - i : i) + step * .24,
        size.height - height,
        step * .52,
        math.max(1, height),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(5)),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [color.withValues(alpha: .52), color],
          ).createShader(rect),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ActivityBars old) =>
      old.progress != progress ||
      old.color != color ||
      old.line != line ||
      old.rtl != rtl;
}

class _ShiftCard extends StatefulWidget {
  const _ShiftCard({required this.tr, required this.onOpenCalls});
  final String Function(String) tr;
  final VoidCallback onOpenCalls;
  @override
  State<_ShiftCard> createState() => _ShiftCardState();
}

class _ShiftCardState extends State<_ShiftCard> {
  bool checkedIn = true;
  @override
  Widget build(BuildContext context) {
    final p = context.agentPalette;
    final type = Theme.of(context).textTheme;
    return AgentPanel(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.circle,
                      size: 7,
                      color: checkedIn ? p.positive : p.textSecondary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      widget.tr(checkedIn ? 'onShift' : 'offShift'),
                      style: type.bodySmall,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '06:24',
                  style: AgentTypography.numeric(
                    type.titleLarge!,
                  ).copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 10),
                AgentButton(
                  key: const ValueKey('sample-shift-toggle'),
                  label: widget.tr(checkedIn ? 'checkOut' : 'checkIn'),
                  onPressed: () => setState(() => checkedIn = !checkedIn),
                  variant: AgentButtonVariant.secondary,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            children: [
              Image.asset(
                headsetAsset,
                width: 64,
                height: 64,
                cacheWidth: 180,
                excludeFromSemantics: true,
              ),
              IconButton(
                tooltip: widget.tr('callWorkspace'),
                onPressed: widget.onOpenCalls,
                icon: Icon(Icons.call_outlined, color: p.primary, size: 18),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
