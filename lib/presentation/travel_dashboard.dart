import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../features/global/presentation/controllers/global_controller.dart';
import '../features/main/presentation/controllers/dashboard_controller.dart';
import '../features/main/presentation/controllers/chat_controller.dart';
import '../features/main/presentation/controllers/main_controller.dart';
import 'desk_shared.dart';
import 'travel_workspace.dart';

class TravelDashboard extends StatelessWidget {
  const TravelDashboard({super.key});
  @override
  Widget build(BuildContext context) => GetBuilder<DashboardController>(
    autoRemove: false,
    builder: (c) {
      final p = context.agentPalette;
      final type = Theme.of(context).textTheme;
      if (c.isLoading) return const DeskLoading();
      return DeskPage(
        children: [
          if (c.errorMessage != null) ...[
            AgentNotice(
              title: deskText(
                context,
                'Some data could not load',
                'تعذّر تحميل بعض البيانات',
              ),
              message: c.errorMessage!,
              tone: AgentTone.warning,
              actionLabel: 'retry'.tr,
              onAction: () => c.loadDashboard(refresh: true),
            ),
            const SizedBox(height: 20),
          ],
          Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: LinearGradient(colors: [p.heroStart, p.heroEnd]),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${deskText(context, 'Welcome back,', 'مرحباً بعودتك،')} ${GlobalController.to.user?.firstName ?? ''}',
                        style: type.titleSmall!.copyWith(color: p.primary),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        deskText(
                          context,
                          'Let’s make journeys happen.',
                          'لنصنع رحلات مميزة.',
                        ),
                        style: type.headlineMedium,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        deskText(
                          context,
                          'One clear view of your customers and your day.',
                          'رؤية واضحة لعملائك ويوم عملك.',
                        ),
                        style: type.bodyLarge!.copyWith(color: p.textSecondary),
                      ),
                      const SizedBox(height: 24),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          AgentButton(
                            label: deskText(
                              context,
                              'Open inquiries',
                              'فتح الاستفسارات',
                            ),
                            icon: Icons.flight_takeoff,
                            onPressed: () =>
                                Get.find<MainController>().changeView(2),
                          ),
                          AgentButton(
                            label: 'refresh'.tr,
                            icon: Icons.refresh,
                            variant: AgentButtonVariant.quiet,
                            busy: c.isRefreshing,
                            busyLabel: 'loading'.tr,
                            onPressed: () => c.loadDashboard(refresh: true),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 24),
                Expanded(
                  flex: 2,
                  child: SizedBox(
                    height: 205,
                    child: TakeoffAircraft(
                      replayLabel: deskText(
                        context,
                        'Replay takeoff',
                        'إعادة الإقلاع',
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (context, box) {
              final items = [
                (
                  deskText(context, 'Open inquiries', 'الاستفسارات المفتوحة'),
                  c.dealsStats?.openCount.toDouble(),
                  aircraftAsset,
                  '',
                ),
                (
                  deskText(context, 'Won deals', 'الصفقات الناجحة'),
                  c.dealsStats?.wonCount.toDouble(),
                  luggageAsset,
                  '',
                ),
                (
                  deskText(context, 'Sent messages', 'الرسائل المرسلة'),
                  c.messageStats?.sent.toDouble(),
                  headsetAsset,
                  '',
                ),
                (
                  deskText(context, 'Reply rate', 'نسبة الرد'),
                  c.messageStats?.replyRate,
                  null,
                  '%',
                ),
              ];
              final width = (box.maxWidth - 48) / 4;
              return Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  for (final item in items)
                    SizedBox(
                      width: width,
                      child: AgentPanel(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.$1, style: type.bodySmall),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                Expanded(
                                  child: item.$2 == null
                                      ? Text('—', style: type.headlineMedium)
                                      : TweenAnimationBuilder<double>(
                                          key: ValueKey(
                                            '${item.$1}-${item.$2}',
                                          ),
                                          tween: Tween(begin: 0, end: item.$2!),
                                          duration:
                                              MediaQuery.disableAnimationsOf(
                                                context,
                                              )
                                              ? Duration.zero
                                              : const Duration(
                                                  milliseconds: 600,
                                                ),
                                          builder: (_, value, _) => Text(
                                            '${value.round()}${item.$4}',
                                            style: type.headlineMedium,
                                          ),
                                        ),
                                ),
                                if (item.$3 != null)
                                  Image.asset(
                                    item.$3!,
                                    width: 48,
                                    height: 48,
                                    cacheWidth: 180,
                                    excludeFromSemantics: true,
                                  )
                                else
                                  Icon(
                                    Icons.percent,
                                    color: p.primary,
                                    size: 36,
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 3,
                child: DeskSection(
                  title: deskText(
                    context,
                    'Recent inquiries',
                    'الاستفسارات الأخيرة',
                  ),
                  action: TextButton(
                    onPressed: () => Get.find<MainController>().changeView(2),
                    child: Text('view_all'.tr),
                  ),
                  child: GetBuilder<ChatController>(
                    autoRemove: false,
                    builder: (chat) {
                      if (chat.isLoadingDeals) {
                        return const SizedBox(
                          height: 240,
                          child: DeskLoading(),
                        );
                      }
                      if (chat.dealsErrorMessage != null) {
                        return AgentNotice(
                          title: 'error'.tr,
                          message: chat.dealsErrorMessage!,
                          tone: AgentTone.danger,
                          actionLabel: 'retry'.tr,
                          onAction: chat.refreshAll,
                        );
                      }
                      if (chat.allDeals.isEmpty) {
                        return DeskEmpty(
                          title: deskText(
                            context,
                            'You’re all caught up',
                            'أنت على اطلاع بكل شيء',
                          ),
                          message: deskText(
                            context,
                            'New customer inquiries will appear here.',
                            'ستظهر استفسارات العملاء الجديدة هنا.',
                          ),
                        );
                      }
                      return Column(
                        children: [
                          for (final deal in chat.allDeals.take(4))
                            ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 8,
                              ),
                              leading: AgentAvatar(
                                initials: deskInitials(
                                  deal.contactName ?? deal.contactPhone ?? '?',
                                ),
                              ),
                              title: Text(
                                deal.title ?? deal.contactName ?? '#${deal.id}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              subtitle: Text(
                                deal.contactName ?? deal.contactPhone ?? '',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () => openDeskInquiry(deal),
                            ),
                        ],
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DeskSection(
                      title: deskText(
                        context,
                        'Message activity',
                        'نشاط الرسائل',
                      ),
                      child: c.messageLineChart.isEmpty
                          ? DeskEmpty(
                              title: deskText(
                                context,
                                'No activity yet',
                                'لا يوجد نشاط بعد',
                              ),
                              message: deskText(
                                context,
                                'Message activity will appear as your team works.',
                                'سيظهر نشاط الرسائل مع عمل فريقك.',
                              ),
                            )
                          : SizedBox(
                              height: 170,
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  for (final point
                                      in c.messageLineChart.reversed
                                          .take(7)
                                          .toList()
                                          .reversed)
                                    Expanded(
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 5,
                                        ),
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.end,
                                          children: [
                                            Tooltip(
                                              message:
                                                  '${deskDate(point.date)}: ${point.sent} ${deskText(context, 'sent', 'مرسلة')}, ${point.received} ${deskText(context, 'received', 'واردة')}',
                                              child: Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.end,
                                                children: [
                                                  Flexible(
                                                    child: Container(
                                                      width: 16,
                                                      height:
                                                          120 *
                                                          point.sent /
                                                          math.max(
                                                            1,
                                                            c.messageLineChart
                                                                .map(
                                                                  (
                                                                    e,
                                                                  ) => math.max(
                                                                    e.sent,
                                                                    e.received,
                                                                  ),
                                                                )
                                                                .reduce(
                                                                  math.max,
                                                                ),
                                                          ),
                                                      decoration: BoxDecoration(
                                                        color: p.primary,
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              5,
                                                            ),
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 3),
                                                  Flexible(
                                                    child: Container(
                                                      width: 16,
                                                      height:
                                                          120 *
                                                          point.received /
                                                          math.max(
                                                            1,
                                                            c.messageLineChart
                                                                .map(
                                                                  (
                                                                    e,
                                                                  ) => math.max(
                                                                    e.sent,
                                                                    e.received,
                                                                  ),
                                                                )
                                                                .reduce(
                                                                  math.max,
                                                                ),
                                                          ),
                                                      decoration: BoxDecoration(
                                                        color: p.info,
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              5,
                                                            ),
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const SizedBox(height: 12),
                                            Text(
                                              '${point.date.day}/${point.date.month}',
                                              style: type.labelSmall,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                    ),
                    if (c.isAgent) ...[
                      const SizedBox(height: 20),
                      DeskSection(
                        title: deskText(context, 'Your shift', 'دوامك'),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (c.attendanceErrorMessage != null) ...[
                              AgentNotice(
                                title: 'error'.tr,
                                message: c.attendanceErrorMessage!,
                                tone: AgentTone.danger,
                                actionLabel: 'retry'.tr,
                                onAction: c.loadAttendanceStatus,
                              ),
                              const SizedBox(height: 16),
                            ],
                            AgentStatusBadge(
                              label: c.isClockedIn
                                  ? deskText(
                                      context,
                                      'On shift',
                                      'أثناء الدوام',
                                    )
                                  : deskText(
                                      context,
                                      'Off shift',
                                      'خارج الدوام',
                                    ),
                              tone: c.isClockedIn
                                  ? AgentTone.positive
                                  : AgentTone.neutral,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              c.attendanceStatus == null
                                  ? '—'
                                  : c.formattedSessionElapsed,
                              style: type.headlineSmall,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              '${deskText(context, 'Today', 'اليوم')}: ${c.todayTotal?.formattedTotalTime ?? '—'}',
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${deskText(context, 'This week', 'هذا الأسبوع')}: ${c.weekTotal?.formattedTotalTime ?? '—'}',
                            ),
                            const SizedBox(height: 16),
                            AgentButton(
                              label: c.isClockedIn
                                  ? 'check_out'.tr
                                  : 'check_in'.tr,
                              onPressed: c.attendanceStatus == null
                                  ? null
                                  : c.toggleClockStatus,
                              busy: c.isAttendanceActionLoading,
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
            ],
          ),
        ],
      );
    },
  );
}
