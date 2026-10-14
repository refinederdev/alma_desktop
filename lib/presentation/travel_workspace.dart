import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../features/global/presentation/controllers/global_controller.dart';
import '../features/main/presentation/controllers/main_controller.dart';
import '../features/main/presentation/controllers/chat_controller.dart';
import '../features/main/domain/entities/deal.dart';
import 'desk_shared.dart';

Future<void> openDeskInquiry(Deal deal) async {
  Get.find<MainController>().changeView(2);
  await Get.find<ChatController>().selectDeal(deal);
}

class TravelWorkspace extends StatelessWidget {
  const TravelWorkspace({super.key});
  @override
  Widget build(BuildContext context) => GetBuilder<MainController>(
    builder: (c) {
      final p = context.agentPalette;
      final type = Theme.of(context).textTheme;
      final titles = [
        deskText(context, 'Dashboard', 'لوحة العمل'),
        deskText(context, 'Deals', 'الصفقات'),
        deskText(context, 'Inquiries', 'الاستفسارات'),
        deskText(context, 'Calls', 'المكالمات'),
        deskText(context, 'My account', 'حسابي'),
        deskText(context, 'App updates', 'تحديثات التطبيق'),
        deskText(context, 'Notifications', 'الإشعارات'),
      ];
      const icons = [
        Icons.space_dashboard_outlined,
        Icons.work_outline,
        Icons.forum_outlined,
        Icons.call_outlined,
        Icons.person_outline,
        Icons.system_update_alt,
        Icons.notifications_outlined,
      ];
      Widget nav(int index) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          child: ListTile(
            selected: c.selectedIndex == index,
            selectedTileColor: p.primary,
            selectedColor: p.onPrimary,
            textColor: p.shellMuted,
            iconColor: p.shellMuted,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            leading: Icon(icons[index], size: 19),
            title: Text(
              titles[index],
              style: type.labelLarge!.copyWith(
                color: c.selectedIndex == index ? p.onPrimary : p.shellMuted,
              ),
            ),
            onTap: () => c.changeView(index),
          ),
        ),
      );
      return Scaffold(
        body: Row(
          children: [
            Container(
              width: 200,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [p.shellStart, p.shellEnd],
                ),
              ),
              child: SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Image.asset(
                            'assets/images/alma-full-logo.png',
                            width: 152,
                            height: 44,
                            fit: BoxFit.contain,
                            semanticLabel: 'Alma',
                          ),
                          const SizedBox(height: 8),
                          Text(
                            deskText(context, 'Travel desk', 'مكتب السفر'),
                            style: type.bodySmall!.copyWith(
                              color: p.shellMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ListView(
                        children: [
                          nav(0),
                          nav(2),
                          nav(1),
                          nav(3),
                          nav(6),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(24, 28, 24, 12),
                            child: Text(
                              deskText(context, 'Your workspace', 'مساحة عملك'),
                              style: type.bodySmall!.copyWith(
                                color: p.shellMuted,
                              ),
                            ),
                          ),
                          nav(4),
                          nav(5),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: GetBuilder<GlobalController>(
                        builder: (global) => Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              global.user?.fullName ?? '',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: type.labelLarge!.copyWith(
                                color: p.shellText,
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextButton.icon(
                              onPressed: c.logout,
                              style: TextButton.styleFrom(
                                foregroundColor: p.shellMuted,
                              ),
                              icon: const Icon(Icons.logout, size: 16),
                              label: Text('logout'.tr),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 16,
                    ),
                    decoration: BoxDecoration(
                      color: p.surface,
                      border: Border(bottom: BorderSide(color: p.border)),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                titles[c.selectedIndex],
                                style: type.titleMedium,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                deskDate(DateTime.now()),
                                style: type.bodySmall!.copyWith(
                                  color: p.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        AgentStatusBadge(
                          label: deskText(
                            context,
                            'Live CRM',
                            'النظام المباشر',
                          ),
                          tone: AgentTone.positive,
                        ),
                        const SizedBox(width: 16),
                        TextButton(
                          onPressed: () => GlobalController.to.changeLocale(
                            Locale(
                              GlobalController.to.currentLocale.languageCode ==
                                      'ar'
                                  ? 'en'
                                  : 'ar',
                            ),
                          ),
                          child: Text(deskText(context, 'العربية', 'English')),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          tooltip: deskText(
                            context,
                            'Switch appearance',
                            'تغيير المظهر',
                          ),
                          onPressed: () => GlobalController.to.setThemeMode(
                            Theme.of(context).brightness == Brightness.dark
                                ? ThemeMode.light
                                : ThemeMode.dark,
                          ),
                          icon: Icon(
                            Theme.of(context).brightness == Brightness.dark
                                ? Icons.light_mode_outlined
                                : Icons.dark_mode_outlined,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: FlightTransition(
                      pageKey: c.selectedIndex,
                      child: c.views[c.selectedIndex],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
}
