import 'package:flutter/material.dart';

import '../theme/design_tokens.dart';

enum SnackType { success, error, info }

class SnackbarService {
  static final GlobalKey<ScaffoldMessengerState> messengerKey =
      GlobalKey<ScaffoldMessengerState>();

  static void show(
    String message, {
    SnackType type = SnackType.info,
    Duration duration = const Duration(seconds: 2),
  }) {
    final messenger = messengerKey.currentState;
    if (messenger == null) return;

    messenger.clearSnackBars();

    messenger.showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: Colors.white)),
        backgroundColor: _getColor(type),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.lgBorderRadius),
        margin: const EdgeInsets.all(AppSpacing.md),
        duration: duration,
      ),
    );
  }

  static Color _getColor(SnackType type) {
    switch (type) {
      case SnackType.success:
        return AppColors.success;
      case SnackType.error:
        return AppColors.error;
      case SnackType.info:
        return AppColors.primary;
    }
  }
}
