import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_scroll_behavior.dart';
import '../theme/app_radius.dart';
import '../theme/app_shadows.dart';
import 'app_field.dart';

/// One box per digit. A single transparent text field lies on top of the boxes,
/// so pasting, deleting, and code autofill work as usual.
class AppOtpField extends StatefulWidget {
  const AppOtpField({
    super.key,
    required this.controller,
    required this.label,
    this.length = 6,
    this.errorText,
    this.isEnabled = true,
    this.onCompleted,
  });

  final TextEditingController controller;
  final String label;
  final int length;
  final String? errorText;
  final bool isEnabled;

  /// Called once every box is filled.
  final VoidCallback? onCompleted;

  @override
  State<AppOtpField> createState() => _AppOtpFieldState();
}

class _AppOtpFieldState extends State<AppOtpField> {
  final _focusNode = FocusNode();

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    if (value.length == widget.length) {
      widget.onCompleted?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppField(
      label: widget.label,
      isRequired: true,
      errorText: widget.errorText,
      child: Stack(
        children: [
          ExcludeSemantics(
            child: ListenableBuilder(
              listenable: Listenable.merge([widget.controller, _focusNode]),
              builder: (context, _) => Row(
                spacing: 8,
                children: [for (var index = 0; index < widget.length; index++) Expanded(child: _box(context, index))],
              ),
            ),
          ),
          Positioned.fill(
            child: Semantics(
              label: widget.label,
              child: AppScrollOnlyIfNeeded(
                child: TextField(
                  controller: widget.controller,
                  focusNode: _focusNode,
                  enabled: widget.isEnabled,
                  autofocus: true,
                  expands: true,
                  maxLines: null,
                  showCursor: false,
                  style: const TextStyle(color: Color(0x00000000), fontSize: 1),
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.oneTimeCode],
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(widget.length),
                  ],
                  // Typing always continues after the last digit.
                  onTap: () =>
                      widget.controller.selection = TextSelection.collapsed(offset: widget.controller.text.length),
                  onChanged: _onChanged,
                  decoration: const InputDecoration(
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _box(BuildContext context, int index) {
    final code = widget.controller.text;
    final hasError = widget.errorText != null;
    final isActive = _focusNode.hasFocus && index == code.length.clamp(0, widget.length - 1);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      height: 56,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: AppRadius.mdAll,
        border: Border.all(
          color: hasError
              ? AppColors.destructive
              : isActive
              ? AppColors.primary
              : AppColors.border.withValues(alpha: 0),
        ),
        boxShadow: isActive ? AppShadows.focus(hasError: hasError) : null,
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(index < code.length ? code[index] : '', style: Theme.of(context).textTheme.titleLarge),
      ),
    );
  }
}
