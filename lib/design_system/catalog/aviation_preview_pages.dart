import 'package:flutter/material.dart';

import '../components/agent_controls.dart';
import '../components/agent_customer.dart';
import '../components/agent_feedback.dart';
import '../components/aviation_motion.dart';

class DealPreview extends StatelessWidget {
  const DealPreview({
    super.key,
    required this.tr,
    required this.arabic,
    required this.onInquiry,
  });
  final String Function(String) tr;
  final bool arabic;
  final ValueChanged<int> onInquiry;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(tr('deals'), style: Theme.of(context).textTheme.headlineMedium),
      const SizedBox(height: 8),
      Text(tr('dealsBody')),
      const SizedBox(height: 24),
      AgentPanel(
        child: Column(
          children: [
            for (var i = 0; i < 3; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: AgentInquiryRow(
                  name: tr(['nadia', 'omar', 'sara'][i]),
                  initials: arabic ? ['ن', 'ع', 'س'][i] : ['NA', 'OH', 'SM'][i],
                  title: tr(['dubai', 'cairo', 'hotel'][i]),
                  preview: tr(
                    ['nadiaPreview', 'omarPreview', 'saraPreview'][i],
                  ),
                  time: '10:4${i + 1}',
                  statusLabel: tr(i == 1 ? 'won' : 'open'),
                  tone: i == 1 ? AgentTone.positive : AgentTone.info,
                  onPressed: () => onInquiry(i),
                ),
              ),
          ],
        ),
      ),
    ],
  );
}

class CallPreview extends StatelessWidget {
  const CallPreview({super.key, required this.tr, required this.arabic});
  final String Function(String) tr;
  final bool arabic;

  void openCall(BuildContext context, int index) {
    var muted = false;
    showDialog<void>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, update) => Dialog(
          child: SizedBox(
            width: 400,
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AgentStatusBadge(label: tr('preview'), tone: AgentTone.info),
                  const SizedBox(height: 24),
                  Image.asset(
                    headsetAsset,
                    width: 140,
                    height: 140,
                    cacheWidth: 420,
                    excludeFromSemantics: true,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    tr(['nadia', 'omar', 'sara'][index]),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(tr('callPreviewBody'), textAlign: TextAlign.center),
                  const SizedBox(height: 24),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    alignment: WrapAlignment.center,
                    children: [
                      AgentButton(
                        label: tr(muted ? 'unmute' : 'mute'),
                        icon: muted
                            ? Icons.mic_off_outlined
                            : Icons.mic_none_outlined,
                        onPressed: () => update(() => muted = !muted),
                        variant: AgentButtonVariant.secondary,
                      ),
                      AgentButton(
                        label: tr('hangup'),
                        onPressed: () => Navigator.pop(context),
                        variant: AgentButtonVariant.danger,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(tr('calls'), style: Theme.of(context).textTheme.headlineMedium),
      const SizedBox(height: 8),
      Text(tr('callsBody')),
      const SizedBox(height: 24),
      AgentPanel(
        child: Column(
          children: [
            for (var i = 0; i < 3; i++)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Row(
                  children: [
                    AgentAvatar(
                      initials: arabic
                          ? ['ن', 'ع', 'س'][i]
                          : ['NA', 'OH', 'SM'][i],
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tr(['nadia', 'omar', 'sara'][i]),
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            tr('agency'),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    AgentStatusBadge(
                      label: tr(i == 0 ? 'missedCall' : 'completedCall'),
                      tone: i == 0 ? AgentTone.danger : AgentTone.positive,
                    ),
                    const SizedBox(width: 16),
                    AgentButton(
                      label: tr('previewCall'),
                      icon: Icons.call_outlined,
                      variant: AgentButtonVariant.secondary,
                      onPressed: () => openCall(context, i),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    ],
  );
}
