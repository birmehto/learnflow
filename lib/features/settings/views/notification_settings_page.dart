import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/services/notification_service.dart';
import '../controllers/settings_controller.dart';

class NotificationSettingsPage extends StatelessWidget {
  const NotificationSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SettingsController>();
    final notificationService = Get.find<NotificationService>();
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        scrolledUnderElevation: 0,
        backgroundColor: theme.scaffoldBackgroundColor,
        title: Text(
          'Notifications',
          style: GoogleFonts.outfit(
            fontSize: 20.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: ListView(
        padding: EdgeInsets.all(20.w),
        children: [
          _buildToggleCard(
            context,
            cs,
            controller.isReminderEnabled,
            (val) => controller.toggleReminder(val),
            'Daily Reminder',
            'Receive a gentle prompt to learn',
            Icons.notifications_active_rounded,
          ),
          Obx(
            () => AnimatedOpacity(
              opacity: controller.isReminderEnabled.value ? 1.0 : 0.4,
              duration: 300.ms,
              child: IgnorePointer(
                ignoring: !controller.isReminderEnabled.value,
                child: Padding(
                  padding: EdgeInsets.only(top: 12.h),
                  child: _buildTimeSelector(
                    context,
                    cs,
                    controller.dailyReminderHour,
                    controller.dailyReminderMinute,
                    (h, m) => controller.updateReminderTime(h, m),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(height: 24.h),
          _buildInfoCard(context, cs),
          SizedBox(height: 32.h),
          _buildTestButton(context, cs, notificationService),
        ],
      ),
    );
  }

  Widget _buildToggleCard(
    BuildContext context,
    ColorScheme cs,
    RxBool value,
    Function(bool) onChanged,
    String title,
    String subtitle,
    IconData icon,
  ) {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: _cardDecoration(context),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(10.r),
            decoration: BoxDecoration(
              color: cs.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(icon, color: cs.primary, size: 24.r),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.outfit(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: cs.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          ),
          Obx(
            () => Switch.adaptive(
              value: value.value,
              onChanged: onChanged,
              activeThumbColor: cs.primary,
            ),
          ),
        ],
      ),
    ).animate().fadeIn().slideY(begin: 0.05);
  }

  Widget _buildTimeSelector(
    BuildContext context,
    ColorScheme cs,
    RxInt hour,
    RxInt minute,
    Function(int, int) onTimePicked,
  ) {
    return InkWell(
      onTap: () async {
        final TimeOfDay? picked = await showTimePicker(
          context: context,
          initialTime: TimeOfDay(hour: hour.value, minute: minute.value),
        );
        if (picked != null) {
          onTimePicked(picked.hour, picked.minute);
        }
      },
      borderRadius: BorderRadius.circular(16.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
        decoration: _cardDecoration(
          context,
        ).copyWith(color: cs.surfaceContainerLow),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Schedule Time',
              style: GoogleFonts.outfit(
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
            Row(
              children: [
                Text(
                  '${hour.value.toString().padLeft(2, '0')}:${minute.value.toString().padLeft(2, '0')}',
                  style: GoogleFonts.outfit(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                    color: cs.primary,
                  ),
                ),
                SizedBox(width: 8.w),
                Icon(Icons.access_time_rounded, color: cs.primary, size: 20.r),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTestButton(
    BuildContext context,
    ColorScheme cs,
    NotificationService service,
  ) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: () {
          service.showTestNotification();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Test notification sent!'),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.r),
              ),
              margin: EdgeInsets.all(20.r),
            ),
          );
        },
        icon: Icon(Icons.send_rounded, size: 18.r),
        label: Text(
          'Test Notification',
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
        ),
        style: OutlinedButton.styleFrom(
          padding: EdgeInsets.symmetric(vertical: 14.h),
          side: BorderSide(color: cs.primary.withValues(alpha: 0.3)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14.r),
          ),
        ),
      ),
    ).animate().fadeIn(delay: 200.ms);
  }

  Widget _buildInfoCard(BuildContext context, ColorScheme cs) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: cs.secondary.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: cs.secondary.withValues(alpha: 0.1)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.lightbulb_outline_rounded,
            color: cs.secondary,
            size: 20.r,
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              'Consistently learning at the same time each day helps build a lasting habit.',
              style: TextStyle(
                fontSize: 12.sp,
                height: 1.4,
                color: cs.onSurface.withValues(alpha: 0.7),
              ),
            ),
          ),
        ],
      ),
    );
  }

  BoxDecoration _cardDecoration(BuildContext context) {
    return BoxDecoration(
      color: Theme.of(context).cardTheme.color,
      borderRadius: BorderRadius.circular(20.r),
      border: Border.all(color: Colors.grey.withValues(alpha: 0.08)),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.03),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }
}
