import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../features/calls/presentation/controllers/call_controller.dart';
import '../features/calls/presentation/controllers/calls_history_controller.dart';
import 'desk_shared.dart';

class TravelCalls extends StatefulWidget {
  const TravelCalls({super.key});
  @override
  State<TravelCalls> createState() => _TravelCallsState();
}

class _TravelCallsState extends State<TravelCalls> {
  @override
  void initState() {
    super.initState();
    initialize();
  }

  Future<void> initialize() async {
    final calls = Get.find<CallController>();
    await calls.initialize();
    if (!mounted) return;
    final history = Get.find<CallsHistoryController>();
    if (history.selectedSessionId == null && calls.sessions.isNotEmpty) {
      await history.changeSession(calls.sessions.first.id);
    } else {
      await history.load(refresh: true);
    }
  }

  @override
  Widget build(BuildContext context) => GetBuilder<CallController>(
    autoRemove: false,
    builder: (cc) => GetBuilder<CallsHistoryController>(
      autoRemove: false,
      builder: (c) => DeskPage(
        children: [
          AgentPanel(
            child: Row(
              children: [
                Image.asset(
                  headsetAsset,
                  width: 85,
                  height: 85,
                  cacheWidth: 420,
                  excludeFromSemantics: true,
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        deskText(
                          context,
                          'Make the conversation personal',
                          'اجعل التواصل أكثر قرباً',
                        ),
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        deskText(
                          context,
                          'Call customers through your agency’s WhatsApp line.',
                          'اتصل بعملائك عبر خط واتساب الخاص بوكالتك.',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 24),
                AgentButton(
                  label: 'new_call'.tr,
                  icon: Icons.add_call,
                  onPressed: cc.hasActiveCall
                      ? null
                      : () => Get.dialog(
                          TravelDialer(initialSessionId: c.selectedSessionId),
                          barrierDismissible: false,
                        ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          if (cc.lastError != null) ...[
            AgentNotice(
              title: 'error'.tr,
              message: cc.lastError!,
              tone: AgentTone.warning,
              actionLabel: 'retry'.tr,
              onAction: initialize,
            ),
            const SizedBox(height: 20),
          ],
          if (cc.sessions.isEmpty)
            DeskEmpty(
              title: deskText(
                context,
                'No calling lines available',
                'لا توجد خطوط اتصال متاحة',
              ),
              message: deskText(
                context,
                'Ask your agency administrator to connect a WhatsApp calling line.',
                'اطلب من مسؤول الوكالة ربط خط مكالمات واتساب.',
              ),
              action: 'refresh'.tr,
              onAction: initialize,
            )
          else ...[
            Wrap(
              spacing: 16,
              runSpacing: 16,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SizedBox(
                  width: 290,
                  child: DropdownButtonFormField<int>(
                    key: ValueKey(c.selectedSessionId),
                    initialValue:
                        cc.sessions.any((e) => e.id == c.selectedSessionId)
                        ? c.selectedSessionId
                        : null,
                    isExpanded: true,
                    decoration: InputDecoration(labelText: 'session'.tr),
                    items: [
                      for (final line in cc.sessions)
                        DropdownMenuItem(
                          value: line.id,
                          child: Text(
                            line.sessionName ??
                                line.phoneNumber ??
                                '#${line.id}',
                          ),
                        ),
                    ],
                    onChanged: (id) {
                      if (id != null) c.changeSession(id);
                    },
                  ),
                ),
                SizedBox(
                  width: 200,
                  child: DropdownButtonFormField<String>(
                    initialValue: c.filterDirection ?? 'all',
                    decoration: InputDecoration(
                      labelText: deskText(context, 'Direction', 'الاتجاه'),
                    ),
                    items: [
                      DropdownMenuItem(value: 'all', child: Text('all'.tr)),
                      DropdownMenuItem(
                        value: 'inbound',
                        child: Text(deskText(context, 'Incoming', 'واردة')),
                      ),
                      DropdownMenuItem(
                        value: 'outbound',
                        child: Text(deskText(context, 'Outgoing', 'صادرة')),
                      ),
                    ],
                    onChanged: (v) => c.changeDirection(v == 'all' ? null : v),
                  ),
                ),
                SizedBox(
                  width: 200,
                  child: DropdownButtonFormField<String>(
                    initialValue: c.filterStatus ?? 'all',
                    decoration: InputDecoration(labelText: 'status'.tr),
                    items: [
                      for (final status in [
                        'all',
                        'completed',
                        'missed',
                        'rejected',
                        'in_progress',
                      ])
                        DropdownMenuItem(
                          value: status,
                          child: Text(
                            status == 'all'
                                ? 'all_statuses'.tr
                                : 'call_status_$status'.tr,
                          ),
                        ),
                    ],
                    onChanged: (v) => c.changeStatus(v == 'all' ? null : v),
                  ),
                ),
                AgentButton(
                  label: 'refresh'.tr,
                  variant: AgentButtonVariant.secondary,
                  icon: Icons.refresh,
                  onPressed: () => c.load(refresh: true),
                  busy: c.isRefreshing,
                  busyLabel: 'loading'.tr,
                ),
                if (c.selectedSessionId != null &&
                    cc.isCallingEnabledFor(c.selectedSessionId) == false)
                  AgentButton(
                    label: deskText(
                      context,
                      'Enable calling',
                      'تفعيل المكالمات',
                    ),
                    onPressed: () => cc.enableCalling(c.selectedSessionId!),
                    busyLabel: 'loading'.tr,
                    busy: cc.callingSettingsInFlight.contains(
                      c.selectedSessionId,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            if (c.errorMessage != null) ...[
              AgentNotice(
                title: 'error'.tr,
                message: c.errorMessage!,
                tone: AgentTone.danger,
                actionLabel: 'retry'.tr,
                onAction: () => c.load(refresh: true),
              ),
              const SizedBox(height: 20),
            ],
            DeskSection(
              title: deskText(context, 'Call history', 'سجل المكالمات'),
              child: c.isLoading
                  ? const SizedBox(height: 240, child: DeskLoading())
                  : c.calls.isEmpty
                  ? DeskEmpty(
                      title: deskText(
                        context,
                        'No calls yet',
                        'لا توجد مكالمات بعد',
                      ),
                      message: deskText(
                        context,
                        'Calls on this line will appear here.',
                        'ستظهر مكالمات هذا الخط هنا.',
                      ),
                    )
                  : Column(
                      children: [
                        for (final call in c.calls)
                          ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 10,
                            ),
                            leading: Icon(
                              call.isInbound
                                  ? Icons.call_received
                                  : Icons.call_made,
                              color: context.agentPalette.primary,
                            ),
                            title: Text(
                              call.contactName ?? call.displayPhone ?? '—',
                            ),
                            subtitle: Text(
                              '${deskDate(call.createdAt)}  ${deskTime(call.createdAt)}  ${call.duration ?? '—'}',
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                AgentStatusBadge(
                                  label: 'call_status_${call.status}'.tr,
                                  tone: call.status == 'completed'
                                      ? AgentTone.positive
                                      : AgentTone.neutral,
                                ),
                                const SizedBox(width: 12),
                                IconButton(
                                  tooltip: deskText(
                                    context,
                                    'Call back',
                                    'إعادة الاتصال',
                                  ),
                                  onPressed: cc.hasActiveCall
                                      ? null
                                      : () => Get.dialog(
                                          TravelDialer(
                                            initialPhone: call.displayPhone,
                                            initialSessionId: call.sessionId,
                                            contactName: call.contactName,
                                            dealId: call.dealId,
                                          ),
                                          barrierDismissible: false,
                                        ),
                                  icon: const Icon(Icons.call_outlined),
                                ),
                              ],
                            ),
                          ),
                        if (c.hasMore)
                          AgentButton(
                            label: deskText(
                              context,
                              'Load more calls',
                              'تحميل المزيد من المكالمات',
                            ),
                            onPressed: c.loadMore,
                            busy: c.isLoadingMore,
                            busyLabel: 'loading'.tr,
                            variant: AgentButtonVariant.secondary,
                          ),
                      ],
                    ),
            ),
          ],
        ],
      ),
    ),
  );
}

class TravelDialer extends StatefulWidget {
  const TravelDialer({
    super.key,
    this.initialPhone,
    this.initialSessionId,
    this.contactName,
    this.dealId,
  });
  final String? initialPhone, contactName;
  final int? initialSessionId, dealId;
  @override
  State<TravelDialer> createState() => _TravelDialerState();
}

class _TravelDialerState extends State<TravelDialer> {
  final form = GlobalKey<FormState>();
  late final phone = TextEditingController(text: widget.initialPhone ?? '');
  int? sessionId;
  @override
  void initState() {
    super.initState();
    final c = Get.find<CallController>();
    sessionId = c.sessions.any((e) => e.id == widget.initialSessionId)
        ? widget.initialSessionId
        : c.sessions.firstOrNull?.id;
    c.initialize();
  }

  @override
  void dispose() {
    phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => GetBuilder<CallController>(
    autoRemove: false,
    builder: (c) => DeskDialog(
      title: 'new_call'.tr,
      actions: [
        AgentButton(
          label: 'cancel'.tr,
          variant: AgentButtonVariant.quiet,
          onPressed: () => Get.back(),
        ),
        AgentButton(
          label: deskText(context, 'Start call', 'بدء المكالمة'),
          icon: Icons.call,
          onPressed: c.hasActiveCall || c.sessions.isEmpty
              ? null
              : () {
                  if (!form.currentState!.validate()) return;
                  final number = phone.text.trim();
                  final line = sessionId!;
                  Get.back();
                  c.startOutboundCall(
                    sessionId: line,
                    toPhone: number,
                    contactName: widget.contactName,
                    dealId: widget.dealId,
                  );
                },
        ),
      ],
      child: Form(
        key: form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (c.sessions.isEmpty)
              DeskEmpty(
                title: deskText(
                  context,
                  'No calling line available',
                  'لا يوجد خط اتصال متاح',
                ),
                message: deskText(
                  context,
                  'Connect a WhatsApp calling line to make calls.',
                  'اربط خط مكالمات واتساب لإجراء المكالمات.',
                ),
                action: 'retry'.tr,
                onAction: c.initialize,
              )
            else
              DropdownButtonFormField<int>(
                initialValue: sessionId,
                isExpanded: true,
                decoration: InputDecoration(labelText: 'session'.tr),
                validator: (v) => v == null ? 'select_session'.tr : null,
                items: [
                  for (final s in c.sessions)
                    DropdownMenuItem(
                      value: s.id,
                      child: Text(s.sessionName ?? s.phoneNumber ?? '#${s.id}'),
                    ),
                ],
                onChanged: (v) => setState(() => sessionId = v),
              ),
            const SizedBox(height: 24),
            DeskFormField(
              label: deskText(context, 'Customer phone', 'هاتف العميل'),
              controller: phone,
              direction: TextDirection.ltr,
              hint: '+249…',
              validator: (v) =>
                  RegExp(r'^\+?\d[\d\s-]{5,18}$').hasMatch(v ?? '')
                  ? null
                  : 'phone_invalid'.tr,
            ),
            const SizedBox(height: 16),
            Text(
              deskText(
                context,
                'The customer must allow WhatsApp calls. Alma will guide you if permission is needed.',
                'يجب أن يسمح العميل بمكالمات واتساب. ستوجّهك ألما إذا احتجت إلى الإذن.',
              ),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    ),
  );
}

class TravelCallOverlay extends StatelessWidget {
  const TravelCallOverlay({super.key});
  @override
  Widget build(BuildContext context) => GetBuilder<CallController>(
    autoRemove: false,
    builder: (c) {
      final incoming = c.phase == CallUiPhase.ringingIncoming;
      final phase = switch (c.phase) {
        CallUiPhase.idle => deskText(context, 'Ready', 'جاهز'),
        CallUiPhase.ringingIncoming => deskText(
          context,
          'Incoming call',
          'مكالمة واردة',
        ),
        CallUiPhase.outgoingDialing => deskText(
          context,
          'Starting call',
          'بدء المكالمة',
        ),
        CallUiPhase.outgoingConnecting => deskText(
          context,
          'Connecting',
          'جار الاتصال',
        ),
        CallUiPhase.outgoingRinging => deskText(context, 'Ringing', 'يرن'),
        CallUiPhase.inProgress => deskText(
          context,
          'In call',
          'أثناء المكالمة',
        ),
        CallUiPhase.ended => deskText(context, 'Call ended', 'انتهت المكالمة'),
      };
      return PopScope(
        canPop: false,
        child: DeskDialog(
          title: phase,
          actions: incoming
              ? [
                  AgentButton(
                    label: deskText(context, 'Decline', 'رفض'),
                    variant: AgentButtonVariant.danger,
                    onPressed: c.isProcessing ? null : c.rejectIncomingCall,
                  ),
                  AgentButton(
                    label: deskText(context, 'Accept', 'قبول'),
                    icon: Icons.call,
                    onPressed: c.acceptIncomingCall,
                    busy: c.isProcessing,
                    busyLabel: 'loading'.tr,
                  ),
                ]
              : [
                  if (c.phase == CallUiPhase.inProgress)
                    AgentButton(
                      label: c.isMicMuted
                          ? deskText(context, 'Unmute', 'تشغيل الميكروفون')
                          : deskText(context, 'Mute', 'كتم الميكروفون'),
                      icon: c.isMicMuted ? Icons.mic_off : Icons.mic,
                      variant: AgentButtonVariant.secondary,
                      onPressed: c.toggleMute,
                    ),
                  AgentButton(
                    label: deskText(context, 'End call', 'إنهاء المكالمة'),
                    variant: AgentButtonVariant.danger,
                    icon: Icons.call_end,
                    onPressed: c.hangUp,
                    busy: c.isProcessing,
                    busyLabel: 'loading'.tr,
                  ),
                ],
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                headsetAsset,
                width: 100,
                height: 100,
                cacheWidth: 420,
                excludeFromSemantics: true,
              ),
              const SizedBox(height: 20),
              Text(
                c.currentCall?.contactName ??
                    c.currentCall?.displayPhone ??
                    '—',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                c.currentCall?.displayPhone ?? '',
                textDirection: TextDirection.ltr,
              ),
              const SizedBox(height: 8),
              Text(c.currentSession?.sessionName ?? ''),
              const SizedBox(height: 20),
              if (c.phase == CallUiPhase.inProgress)
                Text(
                  c.formattedDuration,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              if (c.lastError != null) ...[
                const SizedBox(height: 16),
                AgentNotice(
                  title: 'error'.tr,
                  message: c.lastError!,
                  tone: AgentTone.danger,
                ),
              ],
            ],
          ),
        ),
      );
    },
  );
}
