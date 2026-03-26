import 'package:flutter/material.dart';

/// Modern dropdown field with accent colors and clear button.
class ModernDropdown<T> extends StatelessWidget {
  const ModernDropdown({
    required this.value,
    required this.label,
    required this.items,
    required this.onChanged,
    this.prefixIcon,
    this.helperText,
    this.validator,
    this.enabled = true,
    this.readOnly = false,
    this.accentColor,
    this.allowClear = true,
    this.suffixIcon,
    super.key,
  });

  final T? value;
  final String label;
  final List<DropdownMenuItem<T>> items;
  final void Function(T?) onChanged;
  final IconData? prefixIcon;
  final String? helperText;
  final String? Function(T?)? validator;
  final bool enabled;
  final bool readOnly;
  final Color? accentColor;
  final bool allowClear;
  final Widget? suffixIcon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Sanitize: empty string or value not in items -> null
    T? effectiveValue =
        (value is String && (value as String).isEmpty) ? null : value;
    if (effectiveValue != null &&
        items.isNotEmpty &&
        !items.any((item) => item.value == effectiveValue)) {
      effectiveValue = null;
    }

    final borderColor = accentColor?.withValues(alpha: 0.4) ??
        theme.colorScheme.outline.withValues(alpha: 0.3);
    final iconColor = accentColor?.withValues(alpha: 0.6);
    final labelColor =
        accentColor?.withValues(alpha: 0.75) ?? Colors.grey[700];

    return DropdownButtonFormField<T>(
      value: effectiveValue,
      items: items,
      onChanged: enabled && !readOnly ? onChanged : null,
      icon: enabled && !readOnly
          ? Icon(Icons.arrow_drop_down,
              size: 20, color: iconColor ?? Colors.grey.shade500)
          : const SizedBox.shrink(),
      isExpanded: true,
      isDense: false,
      selectedItemBuilder: items.isNotEmpty
          ? (context) => items.map((item) {
                return Align(
                  alignment: Alignment.centerLeft,
                  child: _wrapDropdownChild(item.child, theme),
                );
              }).toList()
          : null,
      style: theme.textTheme.bodyLarge?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.15,
        color: Colors.grey[700],
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(
          color: labelColor,
          fontSize: 13,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.3,
        ),
        floatingLabelStyle: TextStyle(
          color: accentColor ?? Colors.grey[700],
          fontSize: 14,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.4,
        ),
        helperText: helperText,
        prefixIcon: prefixIcon != null
            ? Padding(
                padding: const EdgeInsets.only(left: 10, right: 6),
                child: Icon(prefixIcon, size: 16, color: iconColor),
              )
            : null,
        prefixIconConstraints:
            const BoxConstraints(minWidth: 0, minHeight: 0),
        suffixIcon: suffixIcon != null
            ? Padding(
                padding: const EdgeInsets.only(right: 28),
                child: suffixIcon,
              )
            : (allowClear &&
                    effectiveValue != null &&
                    enabled &&
                    !readOnly
                ? Padding(
                    padding: const EdgeInsets.only(right: 28),
                    child: IconButton(
                      icon: Icon(Icons.close_rounded,
                          size: 16, color: Colors.grey.shade500),
                      tooltip: 'Cancella selezione',
                      constraints:
                          const BoxConstraints(minWidth: 24, minHeight: 24),
                      padding: EdgeInsets.zero,
                      splashRadius: 14,
                      onPressed: () => onChanged(null),
                    ),
                  )
                : null),
        suffixIconConstraints:
            const BoxConstraints(minWidth: 0, minHeight: 0),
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
            color: accentColor ?? theme.colorScheme.primary,
            width: 2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: theme.colorScheme.error),
        ),
        contentPadding: const EdgeInsets.fromLTRB(10, 12, 12, 12),
      ),
      validator: validator,
      dropdownColor: theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(8),
    );
  }

  static Widget _wrapDropdownChild(Widget child, ThemeData theme) {
    if (child is Text) {
      return Text(
        child.data ?? '',
        style: child.style ??
            theme.textTheme.bodyLarge?.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: Colors.grey[700],
            ),
        softWrap: true,
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
      );
    }
    if (child is Row) {
      return Row(
        mainAxisSize: child.mainAxisSize,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: child.children
            .map((c) => c is Expanded
                ? Expanded(child: _wrapDropdownChild(c.child, theme))
                : (c is Flexible
                    ? Flexible(
                        child: _wrapDropdownChild(c.child, theme))
                    : _wrapDropdownChild(c, theme)))
            .toList(),
      );
    }
    return child;
  }
}
