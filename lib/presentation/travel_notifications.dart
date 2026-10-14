import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/config/app_config.dart';
import '../core/usecases/usecase.dart';
import '../features/main/domain/entities/notification.dart' as crm;
import '../features/main/domain/usecases/get_notifications_use_case.dart';
import '../features/main/domain/usecases/mark_all_notifications_as_read_use_case.dart';
import '../features/main/domain/usecases/mark_notification_as_read_use_case.dart';
import '../features/main/domain/usecases/delete_notification_use_case.dart';
import '../features/main/domain/usecases/get_deal_by_id_use_case.dart';
import 'desk_shared.dart';
import 'travel_workspace.dart';

class TravelNotifications extends StatefulWidget {
  const TravelNotifications({super.key});
  @override
  State<TravelNotifications> createState() => _TravelNotificationsState();
}

class _TravelNotificationsState extends State<TravelNotifications> {
  List<crm.Notification> notices = [];
  bool loading = true, busy = false, hasMore = false;
  int page = 1;
  String? error;
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load({bool more = false}) async {
    if (busy) return;
    setState(() {
      busy = true;
      error = null;
    });
    final next = more ? page + 1 : 1;
    final result = await Get.find<GetNotificationsUseCase>()(
      GetNotificationsParams(page: next, perPage: 25),
    );
    if (!mounted) return;
    result.fold((f) => error = f.message, (value) {
      notices = more ? [...notices, ...value.data] : value.data;
      page = value.currentPage;
      hasMore = value.hasMorePages;
    });
    setState(() {
      busy = false;
      loading = false;
    });
  }

  Future<void> markAll() async {
    if (busy) return;
    setState(() => busy = true);
    final result = await Get.find<MarkAllNotificationsAsReadUseCase>()(
      NoParams(),
    );
    if (!mounted) return;
    result.fold((f) => error = f.message, (_) {});
    setState(() => busy = false);
    await load();
  }

  Future<void> openNotice(crm.Notification notice) async {
    await Get.find<MarkNotificationAsReadUseCase>()(
      MarkNotificationAsReadParams(notificationId: notice.id),
    );
    if (!mounted) return;
    final match = RegExp(r'deals?/(\d+)').firstMatch(notice.actionUrl);
    if (match != null) {
      final result = await Get.find<GetDealByIdUseCase>()(
        GetDealByIdParams(id: int.parse(match.group(1)!)),
      );
      if (!mounted) return;
      await result.fold<Future<void>>(
        (f) async => setState(() => error = f.message),
        openDeskInquiry,
      );
    } else if (notice.actionUrl.isNotEmpty) {
      final url = Uri.parse(AppConfig.baseURL).resolve(notice.actionUrl);
      if (url.scheme == 'https' || url.scheme == 'http') {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      }
    }
    if (mounted) await load();
  }

  @override
  Widget build(BuildContext context) => DeskPage(
    children: [
      Row(
        children: [
          Expanded(
            child: Text(
              deskText(context, 'Your latest updates', 'آخر مستجداتك'),
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
          AgentButton(
            label: deskText(context, 'Mark all as read', 'تحديد الكل كمقروء'),
            variant: AgentButtonVariant.secondary,
            onPressed: busy ? null : markAll,
          ),
          const SizedBox(width: 12),
          IconButton(
            tooltip: 'refresh'.tr,
            onPressed: busy ? null : load,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      const SizedBox(height: 24),
      if (error != null) ...[
        AgentNotice(
          title: 'error'.tr,
          message: error!,
          tone: AgentTone.warning,
        ),
        const SizedBox(height: 20),
      ],
      AgentPanel(
        child: loading
            ? const SizedBox(height: 300, child: DeskLoading())
            : notices.isEmpty
            ? DeskEmpty(
                title: deskText(context, 'You’re up to date', 'أنت على اطلاع'),
                message: deskText(
                  context,
                  'New updates will appear here.',
                  'ستظهر المستجدات هنا.',
                ),
              )
            : Column(
                children: [
                  for (final notice in notices)
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(vertical: 14),
                      leading: Icon(
                        notice.isRead
                            ? Icons.notifications_none
                            : Icons.notifications_active_outlined,
                        color: context.agentPalette.primary,
                      ),
                      title: Text(notice.title),
                      subtitle: Text('${notice.body}\n${notice.timeAgo}'),
                      isThreeLine: true,
                      onTap: () => openNotice(notice),
                      trailing: IconButton(
                        tooltip: 'delete'.tr,
                        onPressed: busy
                            ? null
                            : () async {
                                final result =
                                    await Get.find<DeleteNotificationUseCase>()(
                                      DeleteNotificationParams(
                                        notificationId: notice.id,
                                      ),
                                    );
                                if (!mounted) return;
                                result.fold(
                                  (f) => setState(() => error = f.message),
                                  (_) => load(),
                                );
                              },
                        icon: const Icon(Icons.close),
                      ),
                    ),
                  if (hasMore)
                    AgentButton(
                      label: deskText(context, 'Load more', 'تحميل المزيد'),
                      onPressed: () => load(more: true),
                      busy: busy,
                      busyLabel: 'loading'.tr,
                      variant: AgentButtonVariant.secondary,
                    ),
                ],
              ),
      ),
    ],
  );
}
