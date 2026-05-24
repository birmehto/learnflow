import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/design_tokens.dart';
import '../../../shared/widgets/app_text_field.dart';

class AiConfigField extends StatefulWidget {
  const AiConfigField({
    required this.label,
    required this.hint,
    required this.icon,
    required this.textController,
    required this.onChanged,
    required this.onSave,
    super.key,
    this.obscure = false,
    this.trailing,
  });

  final String label;
  final String hint;
  final IconData icon;
  final TextEditingController textController;
  final bool obscure;
  final Widget? trailing;
  final Function(String) onChanged;
  final Function(String) onSave;

  @override
  State<AiConfigField> createState() => _AiConfigFieldState();
}

class _AiConfigFieldState extends State<AiConfigField> {
  late bool _isObscured;

  @override
  void initState() {
    super.initState();
    _isObscured = widget.obscure;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(left: 4.w, bottom: AppSpacing.xs.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                widget.label,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: cs.onSurface.withValues(alpha: 0.8),
                ),
              ),
              if (widget.trailing != null) widget.trailing!,
            ],
          ),
        ),
        AppTextField(
          controller: widget.textController,
          obscureText: _isObscured,
          onChanged: widget.onChanged,
          hintText: widget.hint,
          prefixIcon: Icon(widget.icon, size: 20.r, color: cs.primary),
          suffixIcon: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.obscure)
                IconButton(
                  icon: Icon(
                    _isObscured
                        ? Icons.visibility_rounded
                        : Icons.visibility_off_rounded,
                    size: 20.r,
                    color: theme.hintColor,
                  ),
                  onPressed: () => setState(() => _isObscured = !_isObscured),
                ),
              IconButton(
                icon: Icon(
                  Icons.check_circle_rounded,
                  color: cs.primary,
                  size: 20.r,
                ),
                onPressed: () => widget.onSave(widget.textController.text),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
