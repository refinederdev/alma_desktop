import 'package:alma_desktop/core/widgets/deal_dialog.dart';
import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:media_kit/media_kit.dart' as mk;
import '../core/widgets/message_image.dart';
import '../core/services/message_media_service.dart';
import '../core/errors/app_messages.dart';
import '../features/global/presentation/controllers/global_controller.dart';
import '../features/main/presentation/controllers/chat_controller.dart';
import '../features/main/domain/entities/deal.dart';
import '../features/main/domain/entities/deal_message.dart';
import 'desk_shared.dart';
import 'travel_deals.dart';
import 'travel_calls.dart';
import 'desk_reply_field.dart';

class TravelInquiries extends StatelessWidget {
  const TravelInquiries({super.key});
  @override
  Widget build(BuildContext context) => GetBuilder<ChatController>(
    autoRemove: false,
    builder: (c) => Padding(
      padding: const EdgeInsets.all(20),
      child: LayoutBuilder(
        builder: (context, box) => Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 290,
              child: AgentPanel(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            deskText(
                              context,
                              'Customer inquiries',
                              'استفسارات العملاء',
                            ),
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                        ),
                        IconButton(
                          tooltip: 'refresh'.tr,
                          onPressed: c.isRefreshing ? null : c.refreshAll,
                          icon: const Icon(Icons.refresh),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    AgentTextField(
                      label: 'search'.tr,
                      hint: deskText(
                        context,
                        'Name, phone or inquiry',
                        'الاسم أو الهاتف أو الاستفسار',
                      ),
                      icon: Icons.search,
                      onChanged: c.onSearchChanged,
                    ),
                    const SizedBox(height: 12),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          FilterChip(
                            label: Text(
                              deskText(context, 'All open', 'كل المفتوحة'),
                            ),
                            selected: !c.attentionOnly,
                            onSelected: (_) => c.setAttentionOnly(false),
                          ),
                          FilterChip(
                            label: Text(
                              '${deskText(context, 'Unread', 'غير مقروءة')} (${c.attentionDealCount})',
                            ),
                            selected: c.attentionOnly,
                            onSelected: (_) => c.setAttentionOnly(true),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: c.isLoadingDeals
                          ? const DeskLoading()
                          : c.dealsErrorMessage != null &&
                                c.filteredDeals.isEmpty
                          ? DeskEmpty(
                              title: 'error'.tr,
                              message: c.dealsErrorMessage!,
                              action: 'retry'.tr,
                              onAction: c.refreshAll,
                            )
                          : c.filteredDeals.isEmpty
                          ? DeskEmpty(
                              title: c.attentionOnly
                                  ? deskText(
                                      context,
                                      'All caught up',
                                      'لا توجد طلبات غير مقروءة',
                                    )
                                  : deskText(
                                      context,
                                      'No inquiries found',
                                      'لا توجد استفسارات',
                                    ),
                              message: c.attentionOnly
                                  ? deskText(
                                      context,
                                      'New and unread inquiries will appear here.',
                                      'ستظهر الطلبات الجديدة وغير المقروءة هنا.',
                                    )
                                  : deskText(
                                      context,
                                      'Try another search or refresh to check for new inquiries.',
                                      'جرّب بحثاً آخر أو حدّث لعرض الاستفسارات الجديدة.',
                                    ),
                            )
                          : ListView.builder(
                              itemCount:
                                  c.filteredDeals.length +
                                  (c.hasMoreDeals ? 1 : 0),
                              itemBuilder: (context, index) {
                                if (index == c.filteredDeals.length) {
                                  return AgentButton(
                                    label: deskText(
                                      context,
                                      'Load more',
                                      'تحميل المزيد',
                                    ),
                                    busy: c.isLoadingMoreDeals,
                                    busyLabel: 'loading'.tr,
                                    onPressed: c.loadMoreDeals,
                                    variant: AgentButtonVariant.quiet,
                                  );
                                }
                                final deal = c.filteredDeals[index];
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: AgentInquiryRow(
                                    name:
                                        deal.contactName ??
                                        deal.contactPhone ??
                                        '#${deal.id}',
                                    initials: deskInitials(
                                      deal.contactName ?? '?',
                                    ),
                                    title: deal.title ?? '#${deal.id}',
                                    preview:
                                        deal.lastMessage?.messageBody ?? '',
                                    time: deskTime(
                                      deal.lastMessage == null
                                          ? deal.updatedAt
                                          : DateTime.fromMillisecondsSinceEpoch(
                                              deal
                                                      .lastMessage!
                                                      .messageTimestamp *
                                                  1000,
                                            ),
                                    ),
                                    highlighted:
                                        c.isNewDeal(deal.id) ||
                                        c.hasUnreadForDeal(deal.id),
                                    statusLabel: c.isNewDeal(deal.id)
                                        ? deskText(
                                            context,
                                            'New inquiry',
                                            'طلب جديد',
                                          )
                                        : c.hasUnreadForDeal(deal.id)
                                        ? '${c.unreadCountForDeal(deal.id)} ${deskText(context, 'unread', 'غير مقروءة')}'
                                        : deal.status.tr,
                                    tone:
                                        c.isNewDeal(deal.id) ||
                                            c.hasUnreadForDeal(deal.id)
                                        ? AgentTone.info
                                        : AgentTone.neutral,
                                    selected: c.selectedDeal?.id == deal.id,
                                    onPressed: () => c.selectDeal(deal),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: AgentPanel(
                padding: EdgeInsets.zero,
                child: c.selectedDeal == null
                    ? DeskEmpty(
                        title: deskText(
                          context,
                          'Choose an inquiry',
                          'اختر استفساراً',
                        ),
                        message: deskText(
                          context,
                          'Open a customer conversation to get started.',
                          'افتح محادثة عميل للبدء.',
                        ),
                      )
                    : _Conversation(c: c, compact: box.maxWidth < 1200),
              ),
            ),
            if (c.selectedDeal != null && box.maxWidth >= 1200) ...[
              const SizedBox(width: 16),
              SizedBox(
                width: 245,
                child: AgentPanel(
                  child: SingleChildScrollView(
                    child: _CustomerDetails(deal: c.selectedDeal!),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}

class _Conversation extends StatelessWidget {
  const _Conversation({required this.c, required this.compact});
  final ChatController c;
  final bool compact;
  @override
  Widget build(BuildContext context) {
    final deal = c.selectedDeal!;
    final sending = c.isSendingMessage || c.isUpdatingMessage;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              AgentAvatar(initials: deskInitials(deal.contactName ?? '?')),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      deal.contactName ?? deal.contactPhone ?? '#${deal.id}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      c.isReverbConnected
                          ? deskText(
                              context,
                              'Realtime connected',
                              'متصل مباشرة',
                            )
                          : deskText(
                              context,
                              'Reconnecting · refresh for updates',
                              'إعادة الاتصال · حدّث للمتابعة',
                            ),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: deskText(context, 'Call customer', 'الاتصال بالعميل'),
                onPressed: deal.contactPhone == null
                    ? null
                    : () => DealDialog.show(
                        deal.id,
                        TravelDialer(
                          initialPhone: deal.contactPhone,
                          initialSessionId: deal.crmSessionId,
                          dealId: deal.id,
                          contactName: deal.contactName,
                        ),
                      ),
                icon: const Icon(Icons.call_outlined),
              ),
              if (compact)
                IconButton(
                  tooltip: deskText(
                    context,
                    'Customer details',
                    'تفاصيل العميل',
                  ),
                  onPressed: () => DealDialog.show(
                    deal.id,
                    DeskDialog(
                      title: deskText(
                        context,
                        'Customer details',
                        'تفاصيل العميل',
                      ),
                      child: _CustomerDetails(deal: deal),
                    ),
                  ),
                  icon: const Icon(Icons.person_outline),
                ),
              PopupMenuButton<String>(
                tooltip: deskText(
                  context,
                  'Inquiry actions',
                  'إجراءات الاستفسار',
                ),
                onSelected: (action) {
                  if (action == 'edit') {
                    DealDialog.show(deal.id, TravelDealEditor(deal: deal));
                  }
                  if (action == 'transfer') {
                    DealDialog.show(
                      deal.id,
                      TravelDealEditor(deal: deal, transfer: true),
                    );
                  }
                  if (action == 'history') {
                    c.showContactDealHistory
                        ? c.hideContactDealHistoryPanel()
                        : c.enableFullCustomerHistoryFromMenu();
                  }
                  if (action == 'refresh') {
                    c.loadMessagesForSelectedDeal(refresh: true);
                  }
                },
                itemBuilder: (_) => [
                  PopupMenuItem(value: 'edit', child: Text('edit_deal'.tr)),
                  PopupMenuItem(value: 'transfer', child: Text('transfer'.tr)),
                  PopupMenuItem(
                    value: 'history',
                    child: Text(
                      c.showContactDealHistory
                          ? deskText(
                              context,
                              'Current inquiry only',
                              'الاستفسار الحالي فقط',
                            )
                          : deskText(
                              context,
                              'Full customer history',
                              'سجل العميل الكامل',
                            ),
                    ),
                  ),
                  PopupMenuItem(value: 'refresh', child: Text('refresh'.tr)),
                ],
              ),
            ],
          ),
        ),
        const Divider(),
        if (c.showContactDealHistory)
          Padding(
            padding: const EdgeInsets.all(12),
            child: AgentStatusBadge(
              label: deskText(
                context,
                'Full customer history',
                'سجل العميل الكامل',
              ),
              tone: AgentTone.info,
            ),
          ),
        Expanded(
          child: c.isLoadingMessages
              ? const DeskLoading()
              : c.messagesErrorMessage != null
              ? DeskEmpty(
                  title: 'error'.tr,
                  message: c.messagesErrorMessage!,
                  action: 'retry'.tr,
                  onAction: () => c.loadMessagesForSelectedDeal(refresh: true),
                )
              : c.messages.isEmpty
              ? DeskEmpty(
                  title: deskText(
                    context,
                    'Start the conversation',
                    'ابدأ المحادثة',
                  ),
                  message: deskText(
                    context,
                    'Send a reply to help this customer plan their next journey.',
                    'أرسل رداً لمساعدة العميل في رحلته القادمة.',
                  ),
                )
              : ListView.builder(
                  controller: c.messagesScrollController,
                  padding: const EdgeInsets.all(20),
                  itemCount: c.messages.length + 1,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return c.hasOlderMessages
                          ? Center(
                              child: AgentButton(
                                label: deskText(
                                  context,
                                  'Earlier messages',
                                  'الرسائل السابقة',
                                ),
                                onPressed: c.loadOlderMessages,
                                busy: c.isLoadingOlderMessages,
                                busyLabel: 'loading'.tr,
                                variant: AgentButtonVariant.quiet,
                              ),
                            )
                          : const SizedBox.shrink();
                    }
                    final message = c.messages[index - 1];
                    return _LiveMessage(
                      key: ValueKey(message.messageId),
                      message: message,
                      controller: c,
                    );
                  },
                ),
        ),
        const Divider(),
        if (!deal.isOpen)
          Padding(
            padding: const EdgeInsets.all(16),
            child: AgentNotice(
              title: deal.status.tr,
              message: 'deal_closed_cannot_send'.tr,
              tone: AgentTone.warning,
            ),
          )
        else
          CallbackShortcuts(
            bindings: {
              const SingleActivator(LogicalKeyboardKey.enter, meta: true):
                  c.sendCurrentMessage,
              const SingleActivator(LogicalKeyboardKey.enter, control: true):
                  c.sendCurrentMessage,
            },
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (c.editingMessage != null)
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            deskText(
                              context,
                              'Editing message',
                              'تعديل الرسالة',
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: sending ? null : c.cancelEditingMessage,
                          child: Text('cancel'.tr),
                        ),
                      ],
                    ),
                  if (c.selectedAttachments.isNotEmpty)
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (var i = 0; i < c.selectedAttachments.length; i++)
                          InputChip(
                            avatar:
                                c.isImageAttachment(c.selectedAttachments[i])
                                ? Image.file(
                                    c.selectedAttachments[i],
                                    width: 28,
                                    height: 28,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) => const Icon(
                                      Icons.image_outlined,
                                      size: 20,
                                    ),
                                  )
                                : const Icon(Icons.attach_file, size: 16),
                            label: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 180),
                              child: Text(
                                c.selectedAttachments[i].uri.pathSegments.last,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            onDeleted: sending
                                ? null
                                : () => c.removeAttachmentAt(i),
                          ),
                      ],
                    ),
                  DeskReplyField(
                    label: deskText(context, 'Your reply', 'ردك'),
                    controller: c.messageController,
                    enabled: !sending,
                    onSend: c.sendCurrentMessage,
                    onPaste: c.pasteFromClipboard,
                    helper: deskText(
                      context,
                      'Enter to send · Shift+Enter for a new line',
                      'Enter للإرسال · Shift+Enter لسطر جديد',
                    ),
                    hint: deskText(context, 'Write a message…', 'اكتب رسالة…'),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          PopupMenuButton<String>(
                            tooltip: deskText(
                              context,
                              'Add attachment',
                              'إضافة مرفق',
                            ),
                            icon: const Icon(Icons.attach_file),
                            enabled: !sending,
                            onSelected: (value) {
                              switch (value) {
                                case 'image':
                                  c.pickImageAttachment();
                                case 'video':
                                  c.pickVideoAttachment();
                                case 'audio':
                                  c.pickAudioAttachment();
                                case 'document':
                                  c.pickDocumentAttachment();
                                case 'paste':
                                  c.pickImageFromClipboard();
                                case 'location':
                                  _showLocations(c, context);
                              }
                            },
                            itemBuilder: (_) => [
                              for (final item in [
                                ('image', deskText(context, 'Images', 'صور')),
                                ('video', deskText(context, 'Video', 'فيديو')),
                                ('audio', deskText(context, 'Audio', 'صوت')),
                                (
                                  'document',
                                  deskText(context, 'Document', 'مستند'),
                                ),
                                (
                                  'paste',
                                  deskText(context, 'Paste image', 'لصق صورة'),
                                ),
                                (
                                  'location',
                                  deskText(
                                    context,
                                    'Office location',
                                    'موقع المكتب',
                                  ),
                                ),
                              ])
                                PopupMenuItem(
                                  value: item.$1,
                                  child: Text(item.$2),
                                ),
                            ],
                          ),
                          IconButton(
                            tooltip: deskText(context, 'Emoji', 'رموز تعبيرية'),
                            onPressed: sending ? null : c.toggleEmojiPicker,
                            icon: const Icon(Icons.emoji_emotions_outlined),
                          ),
                        ],
                      ),
                      ValueListenableBuilder<TextEditingValue>(
                        valueListenable: c.messageController,
                        builder: (context, value, _) => AgentButton(
                          label: c.editingMessage == null
                              ? 'send'.tr
                              : 'save'.tr,
                          icon: Icons.send_outlined,
                          onPressed:
                              value.text.trim().isEmpty &&
                                  c.selectedAttachments.isEmpty
                              ? null
                              : c.sendCurrentMessage,
                          busy: sending,
                          busyLabel: 'loading'.tr,
                        ),
                      ),
                    ],
                  ),
                  if (c.showEmojiPicker)
                    SizedBox(
                      height: 240,
                      child: EmojiPicker(
                        onEmojiSelected: (_, emoji) => c.addEmoji(emoji.emoji),
                      ),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _CustomerDetails extends StatelessWidget {
  const _CustomerDetails({required this.deal});
  final Deal deal;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      AgentAvatar(initials: deskInitials(deal.contactName ?? '?'), size: 52),
      const SizedBox(height: 18),
      Text(
        deal.contactName ?? deal.contactPhone ?? '#${deal.id}',
        style: Theme.of(context).textTheme.titleMedium,
      ),
      const SizedBox(height: 12),
      AgentStatusBadge(
        label: deal.status.tr,
        tone: deal.isWon ? AgentTone.positive : AgentTone.info,
      ),
      const SizedBox(height: 24),
      for (final item in [
        ('phone'.tr, deal.contactPhone ?? '—'),
        ('title'.tr, deal.title ?? '—'),
        (deskText(context, 'Owner', 'المسؤول'), deal.user?.fullName ?? '—'),
        (
          deskText(context, 'Total paid', 'إجمالي المدفوع'),
          '${deal.totalPaid}',
        ),
        (
          deskText(context, 'Pending payments', 'الدفعات المعلقة'),
          '${deal.pendingPaymentsCount}',
        ),
        ('notes'.tr, deal.notes ?? '—'),
      ])
        Padding(
          padding: const EdgeInsets.only(bottom: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.$1,
                style: Theme.of(context).textTheme.bodySmall!.copyWith(
                  color: context.agentPalette.textSecondary,
                ),
              ),
              const SizedBox(height: 6),
              SelectableText(
                item.$2,
                textDirection: item.$1 == 'phone'.tr ? TextDirection.ltr : null,
              ),
            ],
          ),
        ),
      AgentButton(
        label: 'edit_deal'.tr,
        variant: AgentButtonVariant.secondary,
        onPressed: () => DealDialog.show(deal.id, TravelDealEditor(deal: deal)),
      ),
    ],
  );
}

class _LiveMessage extends StatelessWidget {
  const _LiveMessage({
    super.key,
    required this.message,
    required this.controller,
  });
  final DealMessage message;
  final ChatController controller;
  @override
  Widget build(BuildContext context) {
    final p = context.agentPalette;
    final url = message.mediaUrl == null
        ? null
        : MessageMediaService.resolve(message.mediaUrl!).toString();
    final isImage =
        (message.mediaType?.startsWith('image') ?? false) ||
        message.messageType == 'imageMessage';
    final isAudio =
        (message.mediaType?.startsWith('audio') ?? false) ||
        message.messageType == 'audioMessage';
    return Align(
      alignment: message.fromMe
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 520),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: message.fromMe ? p.selection : p.surfaceMuted,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (message.sourceDeal != null)
              Text(
                '#${message.sourceDeal!.id}',
                style: Theme.of(context).textTheme.labelSmall,
              ),
            if (url != null && url.isNotEmpty) ...[
              if (isImage)
                InkWell(
                  onTap: () => _openMedia(url),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: MessageImage(
                      url: url,
                      width: 280,
                      height: 180,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => TextButton.icon(
                        onPressed: () => _openMedia(url),
                        icon: const Icon(Icons.image_outlined),
                        label: Text(
                          deskText(context, 'Open image', 'فتح الصورة'),
                        ),
                      ),
                    ),
                  ),
                )
              else if (isAudio)
                _AudioMessage(key: ValueKey(url), url: url)
              else
                TextButton.icon(
                  onPressed: () => _openMedia(url),
                  icon: const Icon(Icons.open_in_new),
                  label: Text(
                    deskText(context, 'Open attachment', 'فتح المرفق'),
                  ),
                ),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: () async {
                  try {
                    final saved = await MessageMediaService.download(
                      url,
                      GlobalController.to.token,
                    );
                    if (saved != null) {
                      AppMessages.showSnackBar(
                        message: 'download_succeeded'.trParams({'path': saved}),
                      );
                    }
                  } catch (_) {
                    if (!context.mounted) return;
                    AppMessages.showSnackBar(
                      type: ErrorType.error,
                      message: deskText(
                        context,
                        'Could not download the attachment. Try again.',
                        'تعذّر تنزيل المرفق. حاول مرة أخرى.',
                      ),
                    );
                  }
                },
                icon: const Icon(Icons.download_outlined, size: 16),
                label: Text('download'.tr),
              ),
            ],
            if (message.messageBody?.isNotEmpty == true)
              SelectableText(message.messageBody!)
            else if (url == null)
              Text(message.messageTypeDisplay),
            const SizedBox(height: 8),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  deskTime(message.createdAt),
                  style: Theme.of(context).textTheme.labelSmall,
                ),
                if (message.editedAt != null) ...[
                  const SizedBox(width: 6),
                  Text(
                    deskText(context, 'Edited', 'معدّلة'),
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ],
                if (message.fromMe) ...[
                  const SizedBox(width: 6),
                  Tooltip(
                    message: message.status == 0
                        ? deskText(context, 'Failed to send', 'تعذّر الإرسال')
                        : message.status == null || message.status == 1
                        ? deskText(context, 'Pending', 'قيد الإرسال')
                        : message.status == 3
                        ? deskText(context, 'Delivered', 'تم التسليم')
                        : message.status != null && message.status! >= 4
                        ? deskText(context, 'Read', 'مقروءة')
                        : deskText(context, 'Sent', 'مرسلة'),
                    child: Icon(
                      message.status == 0
                          ? Icons.error_outline
                          : message.status == null || message.status == 1
                          ? Icons.schedule
                          : message.status! >= 3
                          ? Icons.done_all
                          : Icons.done,
                      size: 15,
                      color: message.status == 0
                          ? p.danger
                          : message.status != null && message.status! >= 4
                          ? p.primary
                          : p.textSecondary,
                    ),
                  ),
                ],
                if (message.messageBody?.isNotEmpty == true ||
                    controller.canEditMessage(message) ||
                    controller.canDeleteMessage(message))
                  PopupMenuButton<String>(
                    tooltip: deskText(
                      context,
                      'Message actions',
                      'إجراءات الرسالة',
                    ),
                    iconSize: 16,
                    onSelected: (value) async {
                      if (value == 'copy') {
                        await Clipboard.setData(
                          ClipboardData(text: message.messageBody ?? ''),
                        );
                      } else if (value == 'edit') {
                        controller.startEditingMessage(message);
                      } else {
                        final confirmed = await DealDialog.show<bool>(
                          message.dealId,
                          DeskDialog(
                            title: deskText(
                              context,
                              'Delete message?',
                              'حذف الرسالة؟',
                            ),
                            actions: [
                              AgentButton(
                                label: 'cancel'.tr,
                                variant: AgentButtonVariant.quiet,
                                onPressed: () => Get.back(result: false),
                              ),
                              AgentButton(
                                label: 'delete'.tr,
                                variant: AgentButtonVariant.danger,
                                onPressed: () => Get.back(result: true),
                              ),
                            ],
                            child: Text(
                              deskText(
                                context,
                                'This removes the message from this conversation.',
                                'سيتم حذف الرسالة من هذه المحادثة.',
                              ),
                            ),
                          ),
                        );
                        if (confirmed == true) {
                          await controller.deleteMessage(message);
                        }
                      }
                    },
                    itemBuilder: (_) => [
                      if (message.messageBody?.isNotEmpty == true)
                        PopupMenuItem(
                          value: 'copy',
                          child: Text(
                            deskText(context, 'Copy text', 'نسخ النص'),
                          ),
                        ),
                      if (controller.canEditMessage(message))
                        PopupMenuItem(value: 'edit', child: Text('edit'.tr)),
                      if (controller.canDeleteMessage(message))
                        PopupMenuItem(
                          value: 'delete',
                          child: Text('delete'.tr),
                        ),
                    ],
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> _openMedia(String url) async {
  final uri = Uri.tryParse(url);
  if (uri != null && (uri.scheme == 'https' || uri.scheme == 'http')) {
    if (MessageMediaService.isPrivateAttachment(uri)) {
      try {
        await MessageMediaService.download(url, GlobalController.to.token);
      } catch (_) {
        AppMessages.showSnackBar(
          type: ErrorType.error,
          message: 'attachment_open_failed'.tr,
        );
      }
      return;
    }
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}

class _AudioMessage extends StatefulWidget {
  const _AudioMessage({super.key, required this.url});
  final String url;
  @override
  State<_AudioMessage> createState() => _AudioMessageState();
}

class _AudioMessageState extends State<_AudioMessage> {
  final player = mk.Player();
  File? cached;
  bool loading = false;
  String? error;
  Future<void> release() async {
    await player.dispose();
    if (cached != null && await cached!.parent.exists()) {
      await cached!.parent.delete(recursive: true);
    }
  }

  @override
  void dispose() {
    unawaited(release());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<bool>(
    stream: player.stream.playing,
    builder: (context, snapshot) => TextButton.icon(
      icon: Icon(
        loading
            ? Icons.hourglass_empty
            : snapshot.data == true
            ? Icons.pause
            : Icons.play_arrow,
      ),
      label: Text(error ?? deskText(context, 'Voice message', 'رسالة صوتية')),
      onPressed: loading
          ? null
          : () async {
              if (snapshot.data == true) {
                await player.pause();
                return;
              }
              setState(() {
                loading = true;
                error = null;
              });
              try {
                var source = widget.url;
                if (MessageMediaService.headers(
                  Uri.parse(source),
                  GlobalController.to.token,
                ).isNotEmpty) {
                  final file =
                      cached ??
                      await MessageMediaService.localPlayback(
                        source,
                        GlobalController.to.token,
                      );
                  if (!mounted) {
                    await file.parent.delete(recursive: true);
                    return;
                  }
                  cached = file;
                  source = file.uri.toString();
                }
                if (mounted) await player.open(mk.Media(source), play: true);
              } catch (_) {
                if (mounted) {
                  setState(
                    () => error = deskText(
                      context,
                      'Could not play. Try again.',
                      'تعذّر التشغيل. حاول مجدداً.',
                    ),
                  );
                }
              } finally {
                if (mounted) setState(() => loading = false);
              }
            },
    ),
  );
}

Future<void> _showLocations(ChatController c, BuildContext context) async {
  c.loadCompanyLocations();
  await Get.dialog(
    GetBuilder<ChatController>(
      autoRemove: false,
      builder: (c) => DeskDialog(
        title: deskText(context, 'Send office location', 'إرسال موقع المكتب'),
        child: c.isLoadingCompanyLocations
            ? const SizedBox(height: 180, child: DeskLoading())
            : c.companyLocationsErrorMessage != null
            ? AgentNotice(
                title: 'error'.tr,
                message: c.companyLocationsErrorMessage!,
                tone: AgentTone.danger,
                actionLabel: 'retry'.tr,
                onAction: () => c.loadCompanyLocations(force: true),
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final office in c.companyLocations.where(
                    (e) => e.isActive,
                  ))
                    ListTile(
                      leading: const Icon(Icons.location_on_outlined),
                      title: Text(office.name),
                      subtitle: Text(office.address ?? ''),
                      onTap: () {
                        Get.back();
                        c.sendLocationMessage(office.id);
                      },
                    ),
                  if (c.companyLocations.isEmpty)
                    Text(
                      deskText(
                        context,
                        'No office locations available.',
                        'لا توجد مواقع مكاتب متاحة.',
                      ),
                    ),
                ],
              ),
      ),
    ),
  );
}
