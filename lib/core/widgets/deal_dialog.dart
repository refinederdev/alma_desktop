import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Associates an open customer dialog with the deal whose data it displays.
class DealDialog {
  static final _open = <Route<dynamic>, int>{};

  static Future<T?> show<T>(
    int dealId,
    Widget child, {
    bool barrierDismissible = true,
  }) async {
    Route<dynamic>? route;
    try {
      return await Get.dialog<T>(
        Builder(
          builder: (context) {
            route = ModalRoute.of(context);
            if (route != null) _open[route!] = dealId;
            return child;
          },
        ),
        barrierDismissible: barrierDismissible,
      );
    } finally {
      _open.remove(route);
    }
  }

  static void dismiss(int? dealId) {
    for (final entry in _open.entries.toList()) {
      if ((dealId == null || entry.value == dealId) && entry.key.isActive) {
        entry.key.navigator?.removeRoute(entry.key);
      }
    }
  }
}
