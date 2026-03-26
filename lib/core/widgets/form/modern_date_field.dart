import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Modern date field with inline calendar popup.
class ModernDateField extends StatefulWidget {
  const ModernDateField({
    required this.label,
    required this.onChanged,
    this.value,
    this.prefixIcon,
    this.accentColor,
    this.firstDate,
    this.lastDate,
    this.allowClear = true,
    this.enabled = true,
    this.readOnly = false,
    this.isRequired = false,
    this.validator,
    super.key,
  });

  final String label;
  final DateTime? value;
  final void Function(DateTime?) onChanged;
  final IconData? prefixIcon;
  final Color? accentColor;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final bool allowClear;
  final bool enabled;
  final bool readOnly;
  final bool isRequired;
  final String? Function(DateTime?)? validator;

  @override
  State<ModernDateField> createState() => _ModernDateFieldState();
}

class _ModernDateFieldState extends State<ModernDateField> {
  final _layerLink = LayerLink();
  final _focusNode = FocusNode();
  late final TextEditingController _controller;
  OverlayEntry? _overlayEntry;
  bool _isOpen = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: _format(widget.value));
  }

  @override
  void didUpdateWidget(ModernDateField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _controller.text = _format(widget.value);
      });
    }
  }

  @override
  void dispose() {
    _overlayEntry?.remove();
    _overlayEntry?.dispose();
    _overlayEntry = null;
    _isOpen = false;
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  String _format(DateTime? d) {
    if (d == null) return '';
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
  }

  DateTime? _parse(String text) {
    final clean = text.replaceAll('-', '/');
    final parts = clean.split('/');
    if (parts.length != 3) return null;
    final day = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final year = int.tryParse(parts[2]);
    if (day == null || month == null || year == null) return null;
    if (day < 1 || day > 31 || month < 1 || month > 12 || year < 1900) {
      return null;
    }
    try {
      final d = DateTime(year, month, day);
      final first = widget.firstDate ?? DateTime(1900);
      final last = widget.lastDate ?? DateTime(2100);
      if (d.isBefore(first) || d.isAfter(last)) return null;
      return d;
    } catch (_) {
      return null;
    }
  }

  void _toggleOverlay() {
    if (widget.readOnly) return;
    if (_isOpen) {
      _closeOverlay();
    } else {
      _openOverlay();
    }
  }

  void _openOverlay() {
    if (_isOpen) return;
    setState(() => _isOpen = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_isOpen) return;
      _overlayEntry = _buildOverlay();
      Overlay.of(context).insert(_overlayEntry!);
    });
  }

  void _closeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry?.dispose();
    _overlayEntry = null;
    if (_isOpen && mounted) setState(() => _isOpen = false);
  }

  OverlayEntry _buildOverlay() {
    double fieldWidth = 300;
    final ro = context.findRenderObject();
    if (ro is RenderBox && ro.hasSize) {
      fieldWidth = ro.size.width;
    }
    final popupWidth = fieldWidth < 300 ? 300.0 : fieldWidth;
    final accent =
        widget.accentColor ?? Theme.of(context).colorScheme.primary;
    final first = widget.firstDate ?? DateTime(1900);
    final last = widget.lastDate ?? DateTime(2100);
    var initial = widget.value ?? DateTime.now();
    if (initial.isBefore(first)) initial = first;
    if (initial.isAfter(last)) initial = last;

    return OverlayEntry(
      builder: (context) {
        return Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _closeOverlay,
              ),
            ),
            CompositedTransformFollower(
              link: _layerLink,
              showWhenUnlinked: false,
              targetAnchor: Alignment.bottomLeft,
              followerAnchor: Alignment.topLeft,
              offset: const Offset(0, 4),
              child: Material(
                elevation: 8,
                shadowColor: accent.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: popupWidth,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border:
                        Border.all(color: accent.withValues(alpha: 0.3)),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        height: 320,
                        child: _InlineDatePicker(
                          initialDate: initial,
                          firstDate: first,
                          lastDate: last,
                          accent: accent,
                          onDateSelected: (date) {
                            widget.onChanged(date);
                            _controller.text = _format(date);
                            _closeOverlay();
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = widget.accentColor;
    final borderColor = accent?.withValues(alpha: 0.4) ??
        theme.colorScheme.outline.withValues(alpha: 0.3);
    final iconColor = accent?.withValues(alpha: 0.6);
    final labelColor = accent?.withValues(alpha: 0.75) ?? Colors.grey[700];

    return CompositedTransformTarget(
      link: _layerLink,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          boxShadow: _isOpen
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
          controller: _controller,
          focusNode: _focusNode,
          enabled: widget.enabled,
          readOnly: true,
          mouseCursor: widget.readOnly
              ? SystemMouseCursors.basic
              : SystemMouseCursors.click,
          onTap: widget.enabled && !widget.readOnly ? _toggleOverlay : null,
          keyboardType: TextInputType.number,
          inputFormatters: [_DateInputFormatter()],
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
            hintText: 'gg/mm/aaaa',
            hintStyle: TextStyle(
              color: accent?.withValues(alpha: 0.35) ?? Colors.grey[500],
              fontSize: 13,
              fontWeight: FontWeight.w400,
              letterSpacing: 0.2,
            ),
            prefixIcon: widget.prefixIcon != null
                ? Padding(
                    padding: const EdgeInsets.only(left: 10, right: 6),
                    child: Icon(widget.prefixIcon, size: 16,
                        color: iconColor),
                  )
                : null,
            prefixIconConstraints:
                const BoxConstraints(minWidth: 0, minHeight: 0),
            suffixIcon: widget.readOnly
                ? null
                : (widget.value != null && widget.enabled
                    ? IconButton(
                        icon: Icon(Icons.close_rounded,
                            size: 16, color: Colors.grey.shade500),
                        tooltip: 'Cancella data',
                        onPressed: () {
                          widget.onChanged(null);
                          _controller.text = '';
                          _closeOverlay();
                        },
                      )
                    : IconButton(
                        icon: Icon(
                          _isOpen
                              ? Icons.calendar_month
                              : Icons.calendar_month_outlined,
                          size: 18,
                          color: _isOpen ? accent : iconColor,
                        ),
                        tooltip: 'Apri calendario',
                        onPressed:
                            widget.enabled ? _toggleOverlay : null,
                      )),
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
              borderSide:
                  BorderSide(color: theme.colorScheme.error, width: 2),
            ),
            contentPadding: const EdgeInsets.fromLTRB(10, 12, 12, 12),
          ),
          validator: widget.validator != null
              ? (_) => widget.validator!(widget.value)
              : widget.isRequired
                  ? (_) =>
                      widget.value == null ? 'Campo obbligatorio' : null
                  : null,
          onChanged: (text) {
            if (text.length == 10) {
              final parsed = _parse(text);
              if (parsed != null) widget.onChanged(parsed);
            } else if (text.isEmpty) {
              widget.onChanged(null);
            }
          },
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────
// Inline calendar picker
// ─────────────────────────────────────────────────────────────────────

class _InlineDatePicker extends StatefulWidget {
  const _InlineDatePicker({
    required this.initialDate,
    required this.firstDate,
    required this.lastDate,
    required this.accent,
    required this.onDateSelected,
  });

  final DateTime initialDate;
  final DateTime firstDate;
  final DateTime lastDate;
  final Color accent;
  final void Function(DateTime) onDateSelected;

  @override
  State<_InlineDatePicker> createState() => _InlineDatePickerState();
}

class _InlineDatePickerState extends State<_InlineDatePicker> {
  late DateTime _viewMonth;
  late DateTime _selectedDate;
  bool _showYearPicker = false;

  static const _weekDays = ['Lu', 'Ma', 'Me', 'Gi', 'Ve', 'Sa', 'Do'];
  static const _months = [
    'Gennaio', 'Febbraio', 'Marzo', 'Aprile', 'Maggio', 'Giugno',
    'Luglio', 'Agosto', 'Settembre', 'Ottobre', 'Novembre', 'Dicembre',
  ];

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.initialDate;
    _viewMonth = DateTime(_selectedDate.year, _selectedDate.month);
  }

  void _prevMonth() => setState(() {
        _viewMonth = DateTime(_viewMonth.year, _viewMonth.month - 1);
      });
  void _nextMonth() => setState(() {
        _viewMonth = DateTime(_viewMonth.year, _viewMonth.month + 1);
      });
  void _prevYear() => setState(() {
        _viewMonth = DateTime(_viewMonth.year - 1, _viewMonth.month);
      });
  void _nextYear() => setState(() {
        _viewMonth = DateTime(_viewMonth.year + 1, _viewMonth.month);
      });

  @override
  Widget build(BuildContext context) {
    final accent = widget.accent;
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left_rounded, size: 18),
                onPressed: _prevYear,
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints:
                    const BoxConstraints(minWidth: 28, minHeight: 28),
                color: Colors.grey.shade600,
              ),
              GestureDetector(
                onTap: () =>
                    setState(() => _showYearPicker = !_showYearPicker),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 2),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '${_viewMonth.year}',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: accent,
                    ),
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right_rounded, size: 18),
                onPressed: _nextYear,
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints:
                    const BoxConstraints(minWidth: 28, minHeight: 28),
                color: Colors.grey.shade600,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left_rounded, size: 20),
                onPressed: _prevMonth,
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints:
                    const BoxConstraints(minWidth: 32, minHeight: 32),
                color: Colors.grey.shade600,
              ),
              Text(
                _months[_viewMonth.month - 1],
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade800,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right_rounded, size: 20),
                onPressed: _nextMonth,
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints:
                    const BoxConstraints(minWidth: 32, minHeight: 32),
                color: Colors.grey.shade600,
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (_showYearPicker)
            _buildYearGrid(accent)
          else
            _buildDayGrid(accent),
        ],
      ),
    );
  }

  Widget _buildYearGrid(Color accent) {
    final currentYear = _viewMonth.year;
    final startYear = currentYear - 5;
    return Expanded(
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          childAspectRatio: 2,
          crossAxisSpacing: 4,
          mainAxisSpacing: 4,
        ),
        itemCount: 12,
        itemBuilder: (context, index) {
          final year = startYear + index;
          final isCurrent = year == currentYear;
          final isNow = year == DateTime.now().year;
          return GestureDetector(
            onTap: () {
              setState(() {
                _viewMonth = DateTime(year, _viewMonth.month);
                _showYearPicker = false;
              });
            },
            child: Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isCurrent
                    ? accent
                    : isNow
                        ? accent.withValues(alpha: 0.1)
                        : null,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '$year',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: isCurrent || isNow
                      ? FontWeight.w700
                      : FontWeight.w400,
                  color: isCurrent
                      ? Colors.white
                      : isNow
                          ? accent
                          : Colors.grey.shade700,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDayGrid(Color accent) {
    final daysInMonth =
        DateTime(_viewMonth.year, _viewMonth.month + 1, 0).day;
    final firstWeekday =
        DateTime(_viewMonth.year, _viewMonth.month, 1).weekday;
    final today = DateTime.now();

    return Expanded(
      child: Column(
        children: [
          Row(
            children: _weekDays
                .map((d) => Expanded(
                      child: Center(
                        child: Text(d,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey.shade500,
                            )),
                      ),
                    ))
                .toList(),
          ),
          const SizedBox(height: 4),
          Expanded(
            child: GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                childAspectRatio: 1.2,
              ),
              itemCount: 42,
              itemBuilder: (context, index) {
                final dayOffset = index - (firstWeekday - 1);
                if (dayOffset < 1 || dayOffset > daysInMonth) {
                  return const SizedBox.shrink();
                }
                final date = DateTime(
                    _viewMonth.year, _viewMonth.month, dayOffset);
                final isSelected = date.year == _selectedDate.year &&
                    date.month == _selectedDate.month &&
                    date.day == _selectedDate.day;
                final isToday = date.year == today.year &&
                    date.month == today.month &&
                    date.day == today.day;
                final isDisabled = date.isBefore(widget.firstDate) ||
                    date.isAfter(widget.lastDate);

                return GestureDetector(
                  onTap: isDisabled
                      ? null
                      : () {
                          setState(() => _selectedDate = date);
                          widget.onDateSelected(date);
                        },
                  child: Container(
                    margin: const EdgeInsets.all(1),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? accent
                          : isToday
                              ? accent.withValues(alpha: 0.1)
                              : null,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '$dayOffset',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: isSelected || isToday
                            ? FontWeight.w700
                            : FontWeight.w400,
                        color: isDisabled
                            ? Colors.grey.shade300
                            : isSelected
                                ? Colors.white
                                : isToday
                                    ? accent
                                    : Colors.grey.shade700,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────
// Date input formatter (dd/mm/yyyy)
// ─────────────────────────────────────────────────────────────────────

class _DateInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    final buf = StringBuffer();

    for (var i = 0; i < digits.length && i < 8; i++) {
      final c = digits[i];
      final ci = int.parse(c);

      if (i == 0) {
        if (ci > 3) continue;
        buf.write(c);
      } else if (i == 1) {
        final d1 = int.parse(digits[0]);
        if (d1 == 3 && ci > 1) continue;
        if (d1 == 0 && ci == 0) continue;
        buf.write(c);
        buf.write('/');
      } else if (i == 2) {
        if (ci > 1) continue;
        buf.write(c);
      } else if (i == 3) {
        final m1 = int.parse(digits[2]);
        if (m1 == 1 && ci > 2) continue;
        if (m1 == 0 && ci == 0) continue;
        buf.write(c);
        buf.write('/');
      } else {
        buf.write(c);
      }
    }

    final formatted = buf.toString();
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
