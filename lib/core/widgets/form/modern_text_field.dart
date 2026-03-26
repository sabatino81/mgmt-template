import 'package:flutter/material.dart';

/// Modern styled text field with focus shadow, accent colors, and readOnly support.
class ModernTextField extends StatefulWidget {
  const ModernTextField({
    required this.controller,
    required this.label,
    this.hint,
    this.prefixIcon,
    this.suffixIcon,
    this.keyboardType,
    this.validator,
    this.maxLines = 1,
    this.maxLength,
    this.enabled = true,
    this.readOnly = false,
    this.onChanged,
    this.onTap,
    this.accentColor,
    this.expands = false,
    this.textAlignVertical,
    this.textCapitalization = TextCapitalization.none,
    super.key,
  });

  final TextEditingController controller;
  final String label;
  final String? hint;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final int? maxLines;
  final int? maxLength;
  final bool enabled;
  final bool expands;
  final bool readOnly;
  final void Function(String)? onChanged;
  final VoidCallback? onTap;
  final Color? accentColor;
  final TextAlignVertical? textAlignVertical;
  final TextCapitalization textCapitalization;

  @override
  State<ModernTextField> createState() => _ModernTextFieldState();
}

class _ModernTextFieldState extends State<ModernTextField> {
  bool _isFocused = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = widget.accentColor;
    final borderColor = accent?.withValues(alpha: 0.4) ??
        theme.colorScheme.outline.withValues(alpha: 0.3);
    final iconColor = accent?.withValues(alpha: 0.6);
    final labelColor = accent?.withValues(alpha: 0.75) ?? Colors.grey[700];

    return Focus(
      onFocusChange: (focused) => setState(() => _isFocused = focused),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          boxShadow: _isFocused
              ? [
                  BoxShadow(
                    color: (accent ?? theme.colorScheme.primary)
                        .withValues(alpha: 0.15),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: TextFormField(
          controller: widget.controller,
          keyboardType: widget.keyboardType,
          textCapitalization: widget.textCapitalization,
          maxLines: widget.expands ? null : widget.maxLines,
          maxLength: widget.maxLength,
          expands: widget.expands,
          textAlignVertical: widget.textAlignVertical ??
              (widget.expands ? TextAlignVertical.top : null),
          enabled: widget.enabled,
          readOnly: widget.readOnly,
          onChanged: widget.onChanged,
          onTap: widget.onTap,
          style: theme.textTheme.bodyLarge?.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            letterSpacing: 0.15,
            color: Colors.grey[700],
          ),
          decoration: InputDecoration(
            labelText: widget.label,
            labelStyle: TextStyle(
              color: labelColor,
              fontSize: 13,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.3,
            ),
            floatingLabelStyle: TextStyle(
              color: accent ?? Colors.grey[700],
              fontSize: 14,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.4,
            ),
            hintText: widget.hint,
            hintStyle: TextStyle(
              color: accent?.withValues(alpha: 0.35) ?? Colors.grey[500],
              fontSize: 13,
              fontWeight: FontWeight.w400,
              letterSpacing: 0.2,
            ),
            prefixIcon: widget.prefixIcon != null
                ? Padding(
                    padding: const EdgeInsets.only(left: 10, right: 6),
                    child:
                        Icon(widget.prefixIcon, size: 16, color: iconColor),
                  )
                : null,
            prefixIconConstraints:
                const BoxConstraints(minWidth: 0, minHeight: 0),
            suffixIcon: widget.suffixIcon,
            suffixIconConstraints:
                const BoxConstraints(minWidth: 40, minHeight: 0),
            isDense: true,
            filled: true,
            fillColor: theme.colorScheme.surface,
            floatingLabelBehavior: FloatingLabelBehavior.auto,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: borderColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: borderColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: accent ?? theme.colorScheme.primary,
                width: 2,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: theme.colorScheme.error),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: theme.colorScheme.error,
                width: 2,
              ),
            ),
            contentPadding: const EdgeInsets.fromLTRB(10, 12, 12, 12),
          ),
          validator: widget.validator,
        ),
      ),
    );
  }
}
