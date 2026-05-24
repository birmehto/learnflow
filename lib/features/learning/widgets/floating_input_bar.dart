import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../shared/widgets/custom_text_field.dart';
import '../controllers/learning_controller.dart';

class FloatingInputBar extends StatelessWidget {
  const FloatingInputBar({required this.textController, super.key});
  final TextEditingController textController;

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<LearningController>();
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Container(
        height: 64.h,
        padding: EdgeInsets.symmetric(horizontal: 12.w),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(32.r),
          border: Border.all(color: colorScheme.outlineVariant),
        ),
        child: Row(
          children: [
            Expanded(
              child: CustomTextField(
                controller: textController,
                hintText: 'Define a new topic...',
                onSubmitted: (value) {
                  if (value.isNotEmpty) {
                    controller.generatePlan(value);
                    textController.clear();
                    FocusScope.of(context).unfocus();
                  }
                },
              ),
            ),
            SizedBox(width: 5.w),
            Obx(
              () => IconButton.filled(
                onPressed: controller.isLoading.value
                    ? null
                    : () {
                        if (textController.text.isNotEmpty) {
                          controller.generatePlan(textController.text);
                          textController.clear();
                          FocusScope.of(context).unfocus();
                        }
                      },
                icon: controller.isLoading.value
                    ? SizedBox(
                        width: 20.r,
                        height: 20.r,
                        child: const CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Icon(Icons.send_rounded, size: 24.r),
              ),
            ),
          ],
        ),
      ),
    ).animate().slideY(
      begin: 1,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOutBack,
    );
  }
}
