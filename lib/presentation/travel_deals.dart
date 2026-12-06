import 'package:alma_desktop/core/widgets/deal_dialog.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../core/errors/app_messages.dart';
import '../features/main/domain/entities/agent.dart';
import '../features/main/domain/entities/deal.dart';
import '../features/main/domain/usecases/get_agents_use_case.dart';
import '../features/main/domain/usecases/update_deal_use_case.dart';
import '../features/main/domain/usecases/assign_deal_use_case.dart';
import '../features/main/presentation/controllers/crm_kanban_controller.dart';
import '../features/main/presentation/controllers/chat_controller.dart';
import 'desk_shared.dart';
import 'travel_workspace.dart';

class TravelDeals extends StatefulWidget {
  const TravelDeals({super.key});
  @override
  State<TravelDeals> createState() => _TravelDealsState();
}

class _TravelDealsState extends State<TravelDeals> {
  CrmDealStatus status = CrmDealStatus.open;
  String search = '';
  @override
  Widget build(BuildContext context) => GetBuilder<CrmKanbanController>(
    autoRemove: false,
    builder: (c) {
      final deals = c
          .getDealsByStatus(status)
          .where(
            (deal) => '${deal.title} ${deal.contactName} ${deal.contactPhone}'
                .toLowerCase()
                .contains(search.toLowerCase()),
          )
          .toList();
      return DeskPage(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  deskText(
                    context,
                    'Keep every opportunity moving',
                    'تابع كل فرصة حتى النجاح',
                  ),
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
              const SizedBox(width: 16),
              AgentButton(
                label: 'refresh'.tr,
                variant: AgentButtonVariant.secondary,
                icon: Icons.refresh,
                onPressed: c.refreshBoard,
                busy: c.isRefreshing,
                busyLabel: 'loading'.tr,
              ),
            ],
          ),
          const SizedBox(height: 24),
          Wrap(
            spacing: 24,
            runSpacing: 20,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SegmentedButton<CrmDealStatus>(
                segments: [
                  for (final state in CrmDealStatus.values)
                    ButtonSegment(value: state, label: Text(state.apiValue.tr)),
                ],
                selected: {status},
                onSelectionChanged: (value) =>
                    setState(() => status = value.first),
              ),
              SizedBox(
                width: 300,
                child: AgentTextField(
                  label: 'search'.tr,
                  icon: Icons.search,
                  onChanged: (value) => setState(() => search = value),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          if (c.errorMessage != null) ...[
            AgentNotice(
              title: 'error'.tr,
              message: c.errorMessage!,
              tone: AgentTone.warning,
              actionLabel: 'retry'.tr,
              onAction: c.refreshBoard,
            ),
            const SizedBox(height: 20),
          ],
          AgentPanel(
            padding: EdgeInsets.zero,
            child: c.isLoading
                ? const SizedBox(height: 320, child: DeskLoading())
                : deals.isEmpty
                ? DeskEmpty(
                    title: deskText(context, 'No deals found', 'لا توجد صفقات'),
                    message: deskText(
                      context,
                      'Try another status or search to find a customer.',
                      'جرّب حالة أو بحثاً آخر للعثور على عميل.',
                    ),
                  )
                : Column(
                    children: [
                      for (final deal in deals)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 16,
                          ),
                          child: Row(
                            children: [
                              AgentAvatar(
                                initials: deskInitials(deal.contactName ?? '?'),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                flex: 3,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      deal.title ??
                                          deal.contactName ??
                                          '#${deal.id}',
                                      style: Theme.of(
                                        context,
                                      ).textTheme.titleSmall,
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      '${deal.contactName ?? ''}  ${deal.contactPhone ?? ''}',
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 20),
                              Expanded(
                                flex: 2,
                                child: Text(deal.user?.fullName ?? '—'),
                              ),
                              const SizedBox(width: 20),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      deskText(context, 'Paid', 'المدفوع'),
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodySmall,
                                    ),
                                    Text('${deal.totalPaid}'),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 20),
                              AgentStatusBadge(
                                label: deal.status.tr,
                                tone: deal.isWon
                                    ? AgentTone.positive
                                    : deal.isLost
                                    ? AgentTone.warning
                                    : AgentTone.info,
                              ),
                              const SizedBox(width: 12),
                              IconButton(
                                tooltip: deskText(
                                  context,
                                  'Open conversation',
                                  'فتح المحادثة',
                                ),
                                onPressed: () => openDeskInquiry(deal),
                                icon: const Icon(Icons.forum_outlined),
                              ),
                              PopupMenuButton<String>(
                                enabled: !c.isDealUpdating(deal.id),
                                tooltip: deskText(
                                  context,
                                  'Deal actions',
                                  'إجراءات الصفقة',
                                ),
                                onSelected: (value) {
                                  if (value == 'edit') {
                                    DealDialog.show(
                                      deal.id,
                                      TravelDealEditor(deal: deal),
                                      barrierDismissible: false,
                                    );
                                  } else if (value == 'transfer') {
                                    DealDialog.show(
                                      deal.id,
                                      TravelDealEditor(
                                        deal: deal,
                                        transfer: true,
                                      ),
                                      barrierDismissible: false,
                                    );
                                  } else {
                                    c.moveDealToStatus(
                                      deal,
                                      CrmDealStatus.values.firstWhere(
                                        (e) => e.apiValue == value,
                                      ),
                                    );
                                  }
                                },
                                itemBuilder: (_) => [
                                  PopupMenuItem(
                                    value: 'edit',
                                    child: Text('edit_deal'.tr),
                                  ),
                                  PopupMenuItem(
                                    value: 'transfer',
                                    child: Text('transfer'.tr),
                                  ),
                                  for (final target
                                      in CrmDealStatus.values.where(
                                        (e) => e != status,
                                      ))
                                    PopupMenuItem(
                                      value: target.apiValue,
                                      child: Text(
                                        '${deskText(context, 'Mark as', 'تغيير إلى')} ${target.apiValue.tr}',
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      if (c.hasMoreDeals(status))
                        Padding(
                          padding: const EdgeInsets.all(20),
                          child: AgentButton(
                            label: deskText(
                              context,
                              'Load more deals',
                              'تحميل المزيد من الصفقات',
                            ),
                            onPressed: () => c.loadMoreDealsByStatus(status),
                            variant: AgentButtonVariant.secondary,
                            busy: c.isLoadingMoreDeals(status),
                            busyLabel: 'loading'.tr,
                          ),
                        ),
                    ],
                  ),
          ),
        ],
      );
    },
  );
}

class TravelDealEditor extends StatefulWidget {
  const TravelDealEditor({
    super.key,
    required this.deal,
    this.transfer = false,
  });
  final Deal deal;
  final bool transfer;
  @override
  State<TravelDealEditor> createState() => _TravelDealEditorState();
}

class _TravelDealEditorState extends State<TravelDealEditor> {
  late final title = TextEditingController(text: widget.deal.title ?? '');
  late final name = TextEditingController(text: widget.deal.contactName ?? '');
  late final notes = TextEditingController(text: widget.deal.notes ?? '');
  late String status = widget.deal.status;
  List<Agent> agents = [];
  int? selectedAgent;
  bool loading = false, busy = false;
  String? error;
  @override
  void initState() {
    super.initState();
    if (widget.transfer) loadAgents();
  }

  Future<void> loadAgents() async {
    setState(() {
      loading = true;
      error = null;
    });
    final result = await Get.find<GetAgentsUseCase>()(const GetAgentsParams());
    if (!mounted) return;
    result.fold((f) => error = f.message, (value) => agents = value);
    setState(() => loading = false);
  }

  Future<void> save() async {
    if (busy || (widget.transfer && selectedAgent == null)) return;
    setState(() {
      busy = true;
      error = null;
    });
    final result = widget.transfer
        ? await Get.find<AssignDealUseCase>()(
            AssignDealParams(dealId: widget.deal.id, userId: selectedAgent!),
          )
        : await Get.find<UpdateDealUseCase>()(
            UpdateDealParams(
              dealId: widget.deal.id,
              contactName: name.text.trim(),
              title: title.text.trim(),
              notes: notes.text.trim(),
              status: status,
            ),
          );
    if (!mounted) return;
    await result.fold<Future<void>>(
      (f) async {
        setState(() {
          error = f.message;
          busy = false;
        });
      },
      (deal) async {
        if (Get.isRegistered<CrmKanbanController>()) {
          Get.find<CrmKanbanController>().refreshBoard();
        }
        if (Get.isRegistered<ChatController>()) {
          final chat = Get.find<ChatController>();
          if (chat.selectedDeal?.id == deal.id) await chat.selectDeal(deal);
          chat.refreshAll();
        }
        if (mounted) Get.back();
        AppMessages.showSnackBar(message: 'deal_updated_successfully'.tr);
      },
    );
  }

  @override
  void dispose() {
    title.dispose();
    name.dispose();
    notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !busy,
    child: DeskDialog(
      title: widget.transfer ? 'transfer'.tr : 'edit_deal'.tr,
      actions: [
        AgentButton(
          label: 'cancel'.tr,
          variant: AgentButtonVariant.quiet,
          onPressed: busy ? null : () => Get.back(),
        ),
        AgentButton(
          label: widget.transfer ? 'transfer'.tr : 'save'.tr,
          busy: busy,
          busyLabel: 'loading'.tr,
          onPressed: widget.transfer && selectedAgent == null ? null : save,
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (error != null) ...[
            AgentNotice(
              title: 'error'.tr,
              message: error!,
              tone: AgentTone.danger,
            ),
            const SizedBox(height: 20),
          ],
          if (widget.transfer) ...[
            Text(
              deskText(
                context,
                'Choose the agent who will follow up with this customer.',
                'اختر الموظف المسؤول عن متابعة هذا العميل.',
              ),
            ),
            const SizedBox(height: 20),
            if (loading)
              const SizedBox(height: 160, child: DeskLoading())
            else if (agents.isEmpty)
              DeskEmpty(
                title: deskText(
                  context,
                  'No agents available',
                  'لا يوجد موظفون متاحون',
                ),
                message: deskText(
                  context,
                  'Refresh to try again.',
                  'حدّث للمحاولة مرة أخرى.',
                ),
                action: 'retry'.tr,
                onAction: loadAgents,
              )
            else
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 320),
                child: RadioGroup<int>(
                  groupValue: selectedAgent,
                  onChanged: (value) {
                    if (!busy) setState(() => selectedAgent = value);
                  },
                  child: ListView(
                    shrinkWrap: true,
                    children: [
                      for (final agent in agents)
                        RadioListTile<int>(
                          value: agent.id,
                          enabled: agent.isActive && !busy,
                          title: Text(agent.fullName),
                          subtitle: Text(
                            agent.isActive ? agent.email : 'inactive'.tr,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
          ] else ...[
            DeskFormField(
              label: 'contact_name'.tr,
              controller: name,
              enabled: !busy,
            ),
            const SizedBox(height: 20),
            DeskFormField(label: 'title'.tr, controller: title, enabled: !busy),
            const SizedBox(height: 20),
            DropdownButtonFormField<String>(
              initialValue: status,
              decoration: InputDecoration(labelText: 'deal_status'.tr),
              items: [
                for (final state in ['open', 'won', 'lost'])
                  DropdownMenuItem(value: state, child: Text(state.tr)),
              ],
              onChanged: busy
                  ? null
                  : (value) => setState(() => status = value!),
            ),
            const SizedBox(height: 20),
            DeskFormField(
              label: 'notes'.tr,
              controller: notes,
              maxLines: 3,
              enabled: !busy,
            ),
          ],
        ],
      ),
    ),
  );
}
