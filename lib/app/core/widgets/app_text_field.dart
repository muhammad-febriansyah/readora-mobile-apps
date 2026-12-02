import 'package:get/get.dart' show Trans;
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_scroll_behavior.dart';
import 'app_field.dart';

/// The text input of the web app, with its label and error.
///
/// Works inside a [Form] through [validator]. Show a message from the API with
/// [errorText], for example the `errors.email` of a 422 response.
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.label,
    this.hint,
    this.helperText,
    this.errorText,
    this.isRequired = false,
    this.isEnabled = true,
    this.isPassword = false,
    this.isFilled = false,
    this.maxLines = 1,
    this.maxLength,
    this.prefixIcon,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.autofillHints,
    this.validator,
    this.onChanged,
    this.onSubmitted,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? label;
  final String? hint;
  final String? helperText;
  final String? errorText;
  final bool isRequired;
  final bool isEnabled;

  /// Hides the text and adds the button that shows it.
  final bool isPassword;

  /// Borderless on a white card, as on the login page.
  final bool isFilled;

  /// More than one line turns the input into a text area.
  final int maxLines;
  final int? maxLength;
  final IconData? prefixIcon;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final Iterable<String>? autofillHints;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  final _fieldKey = GlobalKey<FormFieldState<String>>();
  late TextEditingController _controller;
  late FocusNode _focusNode;
  late final String _initialText;
  bool _isObscured = true;

  bool get _isMultiline => widget.maxLines > 1;

  @override
  void initState() {
    super.initState();
    _controller = (widget.controller ?? TextEditingController())..addListener(_syncValue);
    _focusNode = (widget.focusNode ?? FocusNode())..addListener(_rebuild);
    _initialText = _controller.text;
  }

  @override
  void didUpdateWidget(AppTextField oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.controller != oldWidget.controller) {
      _controller.removeListener(_syncValue);
      if (oldWidget.controller == null) {
        _controller.dispose();
      }
      _controller = (widget.controller ?? TextEditingController())..addListener(_syncValue);
      WidgetsBinding.instance.addPostFrameCallback((_) => _syncValue());
    }

    if (widget.focusNode != oldWidget.focusNode) {
      _focusNode.removeListener(_rebuild);
      if (oldWidget.focusNode == null) {
        _focusNode.dispose();
      }
      _focusNode = (widget.focusNode ?? FocusNode())..addListener(_rebuild);
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_syncValue);
    _focusNode.removeListener(_rebuild);

    if (widget.controller == null) {
      _controller.dispose();
    }
    if (widget.focusNode == null) {
      _focusNode.dispose();
    }

    super.dispose();
  }

  void _rebuild() => setState(() {});

  /// Keeps the form value equal to the text, also when code changes the controller.
  void _syncValue() {
    final field = _fieldKey.currentState;

    if (mounted && field != null && field.value != _controller.text) {
      field.didChange(_controller.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return FormField<String>(
      key: _fieldKey,
      initialValue: _initialText,
      enabled: widget.isEnabled,
      validator: widget.validator,
      forceErrorText: widget.errorText,
      onReset: () => _controller.text = _initialText,
      builder: (field) => AppField(
        label: widget.label,
        isRequired: widget.isRequired,
        helperText: widget.helperText,
        errorText: field.errorText,
        child: AppControlBox(
          isFocused: _focusNode.hasFocus,
          hasError: field.hasError,
          isEnabled: widget.isEnabled,
          isMultiline: _isMultiline,
          isFilled: widget.isFilled,
          child: Semantics(
            label: widget.label,
            child: AppScrollOnlyIfNeeded(
              child: TextField(
                controller: _controller,
                focusNode: _focusNode,
                enabled: widget.isEnabled,
                obscureText: widget.isPassword && _isObscured,
                autocorrect: !widget.isPassword,
                enableSuggestions: !widget.isPassword,
                minLines: _isMultiline ? widget.maxLines : null,
                maxLines: widget.maxLines,
                maxLength: widget.maxLength,
                keyboardType: widget.keyboardType ?? (_isMultiline ? TextInputType.multiline : null),
                textInputAction: widget.textInputAction,
                textCapitalization: widget.textCapitalization,
                autofillHints: widget.autofillHints,
                onChanged: widget.onChanged,
                onSubmitted: widget.onSubmitted,
                style: text.bodyMedium,
                decoration: InputDecoration(
                  hintText: widget.hint,
                  counterText: '',
                  filled: false,
                  isDense: true,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  disabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: _isMultiline ? 12 : 14),
                  prefixIcon: widget.prefixIcon == null
                      ? null
                      : Icon(widget.prefixIcon, size: 18, color: AppColors.mutedForeground),
                  prefixIconConstraints: const BoxConstraints(minWidth: 44, minHeight: 46),
                  suffixIcon: widget.isPassword ? _visibilityButton() : null,
                  suffixIconConstraints: const BoxConstraints(minWidth: 46, minHeight: 46),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _visibilityButton() {
    return IconButton(
      onPressed: () => setState(() => _isObscured = !_isObscured),
      tooltip: _isObscured ? 'Tampilkan kata sandi'.tr : 'Sembunyikan kata sandi'.tr,
      iconSize: 18,
      color: AppColors.mutedForeground,
      icon: Icon(_isObscured ? Iconsax.eye : Iconsax.eye_slash),
    );
  }
}

/// The search input of the catalog.
class AppSearchField extends StatelessWidget {
  const AppSearchField({super.key, required this.controller, required this.hint, this.onChanged, this.onSubmitted});

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      controller: controller,
      hint: hint,
      prefixIcon: Iconsax.search_normal,
      textInputAction: TextInputAction.search,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
    );
  }
}
