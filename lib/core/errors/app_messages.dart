import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../design_system/foundation/agent_palette.dart';

enum ErrorType { success, warning, info, error }

class AppMessages {
  static void showSnackBar({
    ErrorType type = ErrorType.success,
    String? title = 'success',
    String? message = '',
    int duration = 2,
    BuildContext? context,
    bool clearQueue = true,
  }) {
    final activeContext = context ?? Get.context;
    if (activeContext == null) return;
    final messenger = ScaffoldMessenger.maybeOf(activeContext);
    if (messenger == null) return;
    final theme = Theme.of(activeContext);
    final p =
        theme.extension<AgentPalette>() ??
        AgentPalette.forBrightness(theme.brightness);
    final (color, background, icon) = switch (type) {
      ErrorType.success => (
        p.positive,
        p.positiveBackground,
        Icons.check_circle_outline,
      ),
      ErrorType.warning => (
        p.warning,
        p.warningBackground,
        Icons.warning_amber_outlined,
      ),
      ErrorType.info => (p.info, p.infoBackground, Icons.info_outline),
      ErrorType.error => (p.danger, p.dangerBackground, Icons.error_outline),
    };
    if (clearQueue) messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        width: MediaQuery.sizeOf(activeContext).width >= 700 ? 560 : null,
        backgroundColor: background,
        closeIconColor: color,
        showCloseIcon: true,
        duration: Duration(seconds: duration.clamp(1, 12)),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: color),
        ),
        content: Semantics(
          liveRegion: true,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (title != null)
                      Text(
                        title.tr,
                        style: theme.textTheme.titleSmall!.copyWith(
                          color: color,
                        ),
                      ),
                    if (message?.isNotEmpty == true) ...[
                      const SizedBox(height: 4),
                      Text(
                        message!,
                        style: theme.textTheme.bodyMedium!.copyWith(
                          color: color,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
