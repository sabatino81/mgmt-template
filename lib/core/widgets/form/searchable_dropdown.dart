import 'package:flutter/material.dart';
import 'package:mgmt_template/core/theme/app_colors.dart';

/// Item for the searchable dropdown.
class DropdownItem<T> {
  const DropdownItem({
    required this.value,
    required this.label,
    this.subtitle,
    this.icon,
    this.group,
  });

  final T value;
  final String label;
  final String? subtitle;
  final IconData? icon;
  final String? group;
}

/// Searchable dropdown with optional "create new" button.
class SearchableDropdownWithCreate<T> extends StatefulWidget {
  const SearchableDropdownWithCreate({
    super.key,
    this.value,
    required this.label,
    this.prefixIcon,
    required this.items,
    this.onChanged,
    this.onCreateNew,
    this.createNewLabel = 'Crea nuovo',
    this.hint,
    this.emptyLabel,
    this.isLoading = false,
    this.errorText,
    this.enabled = true,
    this.readOnly = false,
    this.validator,
    this.accentColor,
  });

  final T? value;
  final String label;
  final IconData? prefixIcon;
  final List<DropdownItem<T>> items;
  final ValueChanged<T?>? onChanged;
  final VoidCallback? onCreateNew;
  final String createNewLabel;
  final String? hint;
  final String? emptyLabel;
  final bool isLoading;
  final String? errorText;
  final bool enabled;
  final bool readOnly;
  final String? Function(T?)? validator;
  final Color? accentColor;

  @override
  State<SearchableDropdownWithCreate<T>> createState() =>
      _SearchableDropdownWithCreateState<T>();
}

class _SearchableDropdownWithCreateState<T>
    extends State<SearchableDropdownWithCreate<T>> {
  final _focusNode = FocusNode();
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  final _fieldKey = GlobalKey();
  final _layerLink = LayerLink();
  OverlayEntry? _barrierEntry;
  OverlayEntry? _overlayEntry;
  List<DropdownItem<T>> _filteredItems = [];
  bool _isOpen = false;

  @override
  void initState() {
    super.initState();
    _filteredItems = widget.items;
  }

  @override
  void didUpdateWidget(covariant SearchableDropdownWithCreate<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.items != widget.items) {
      _filteredItems = widget.items;
      _filterItems(_searchController.text);
    }
  }

  @override
  void deactivate() {
    _barrierEntry?.remove();
    _barrierEntry = null;
    _overlayEntry?.remove();
    _overlayEntry = null;
    _isOpen = false;
    super.deactivate();
  }

  @override
  void dispose() {
    _barrierEntry?.remove();
    _barrierEntry?.dispose();
    _barrierEntry = null;
    _overlayEntry?.remove();
    _overlayEntry?.dispose();
    _overlayEntry = null;
    _isOpen = false;
    _focusNode.dispose();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _filterItems(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredItems = widget.items;
      } else {
        _filteredItems = widget.items
            .where((item) =>
                item.label.toLowerCase().contains(query.toLowerCase()) ||
                (item.subtitle
                        ?.toLowerCase()
                        .contains(query.toLowerCase()) ??
                    false))
            .toList();
      }
    });
    if (_isOpen) _overlayEntry?.markNeedsBuild();
  }

  static const _kMaxDropdownHeight = 280.0;

  void _showOverlay() {
    if (_isOpen || widget.readOnly) return;

    final renderBox =
        _fieldKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null || !renderBox.hasSize) return;

    final fieldSize = renderBox.size;
    final fieldOffset = renderBox.localToGlobal(Offset.zero);
    final screenHeight = MediaQuery.of(context).size.height;

    final spaceBelow =
        screenHeight - fieldOffset.dy - fieldSize.height - 8;
    final spaceAbove = fieldOffset.dy - 8;
    final openBelow =
        spaceBelow >= _kMaxDropdownHeight || spaceBelow >= spaceAbove;
    final dropdownMaxH = (openBelow ? spaceBelow : spaceAbove)
        .clamp(120.0, _kMaxDropdownHeight);

    setState(() => _isOpen = true);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_isOpen) return;

      _barrierEntry = OverlayEntry(
        builder: (context) => GestureDetector(
          onTap: _removeOverlay,
          behavior: HitTestBehavior.translucent,
          child: const SizedBox.expand(),
        ),
      );

      final effectiveWidth =
          fieldSize.width < 250 ? 280.0 : fieldSize.width;
      const searchH = 50.0;
      const createH = 36.0;
      final hasCreate = widget.onCreateNew != null;
      final maxListH =
          dropdownMaxH - searchH - (hasCreate ? createH : 0);
      final estContentH = _filteredItems.length * 36.0;
      final listH = estContentH < maxListH
          ? estContentH.clamp(40.0, maxListH)
          : maxListH;

      _overlayEntry = OverlayEntry(
        builder: (context) => CompositedTransformFollower(
          link: _layerLink,
          showWhenUnlinked: false,
          targetAnchor:
              openBelow ? Alignment.bottomLeft : Alignment.topLeft,
          followerAnchor:
              openBelow ? Alignment.topLeft : Alignment.bottomLeft,
          offset: Offset(0, openBelow ? 4 : -4),
          child: UnconstrainedBox(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: effectiveWidth,
              child: Material(
                elevation: 8,
                shadowColor: Colors.black26,
                borderRadius: BorderRadius.circular(8),
                clipBehavior: Clip.antiAlias,
                color: Colors.white,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(6),
                      child: TextField(
                        controller: _searchController,
                        autofocus: true,
                        style: const TextStyle(fontSize: 13),
                        decoration: InputDecoration(
                          hintText: 'Cerca...',
                          hintStyle: const TextStyle(fontSize: 13),
                          prefixIcon:
                              const Icon(Icons.search, size: 16),
                          prefixIconConstraints:
                              const BoxConstraints(minWidth: 32),
                          suffixIcon: IconButton(
                            icon: Icon(Icons.close,
                                size: 14,
                                color: Colors.grey.shade500),
                            onPressed: _removeOverlay,
                            splashRadius: 14,
                            tooltip: 'Chiudi',
                          ),
                          suffixIconConstraints:
                              const BoxConstraints(minWidth: 28),
                          isDense: true,
                          contentPadding:
                              const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 6),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(
                                color: Colors.grey.shade300),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(
                                color: Colors.grey.shade300),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: _accent),
                          ),
                        ),
                        onChanged: _filterItems,
                      ),
                    ),
                    const Divider(height: 1),
                    SizedBox(
                      height: listH,
                      child: _filteredItems.isEmpty
                          ? Center(
                              child: Text('Nessun risultato',
                                  style: TextStyle(
                                      color: Colors.grey.shade600)),
                            )
                          : Scrollbar(
                              controller: _scrollController,
                              thumbVisibility: true,
                              child: ListView.builder(
                                controller: _scrollController,
                                padding: const EdgeInsets.symmetric(
                                    vertical: 2),
                                itemCount: _filteredItems.length,
                                itemBuilder: (context, index) {
                                  final item = _filteredItems[index];
                                  final isSelected =
                                      item.value == widget.value;
                                  final showGroupHeader =
                                      item.group != null &&
                                          (index == 0 ||
                                              _filteredItems[index - 1]
                                                      .group !=
                                                  item.group);

                                  return Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      if (showGroupHeader) ...[
                                        if (index > 0)
                                          Divider(
                                              height: 1,
                                              color: Colors
                                                  .grey.shade200),
                                        Padding(
                                          padding:
                                              const EdgeInsets
                                                  .fromLTRB(
                                                  10, 6, 10, 2),
                                          child: Text(
                                            item.group!,
                                            style: TextStyle(
                                              fontSize: 10,
                                              fontWeight:
                                                  FontWeight.w700,
                                              color: Colors
                                                  .grey.shade500,
                                              letterSpacing: 0.5,
                                            ),
                                          ),
                                        ),
                                      ],
                                      InkWell(
                                        onTap: () {
                                          widget.onChanged
                                              ?.call(item.value);
                                          _removeOverlay();
                                        },
                                        child: Container(
                                          padding: const EdgeInsets
                                              .symmetric(
                                              horizontal: 10,
                                              vertical: 6),
                                          color: isSelected
                                              ? _accent.withValues(
                                                  alpha: 0.08)
                                              : null,
                                          child: Row(
                                            children: [
                                              if (isSelected)
                                                Icon(Icons.check,
                                                    color: _accent,
                                                    size: 14)
                                              else
                                                const SizedBox(
                                                    width: 14),
                                              const SizedBox(
                                                  width: 6),
                                              if (item.icon !=
                                                  null) ...[
                                                Icon(item.icon,
                                                    size: 14,
                                                    color: Colors
                                                        .grey
                                                        .shade600),
                                                const SizedBox(
                                                    width: 6),
                                              ],
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment
                                                          .start,
                                                  mainAxisSize:
                                                      MainAxisSize
                                                          .min,
                                                  children: [
                                                    Text(
                                                      item.label,
                                                      overflow:
                                                          TextOverflow
                                                              .ellipsis,
                                                      maxLines: 1,
                                                      style:
                                                          TextStyle(
                                                        fontSize: 13,
                                                        fontWeight: isSelected
                                                            ? FontWeight
                                                                .w600
                                                            : FontWeight
                                                                .normal,
                                                      ),
                                                    ),
                                                    if (item.subtitle !=
                                                        null)
                                                      Text(
                                                        item.subtitle!,
                                                        style:
                                                            TextStyle(
                                                          fontSize:
                                                              11,
                                                          color: Colors
                                                              .grey
                                                              .shade600,
                                                        ),
                                                      ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              ),
                            ),
                    ),
                    if (hasCreate) ...[
                      const Divider(height: 1),
                      InkWell(
                        onTap: () {
                          _removeOverlay();
                          widget.onCreateNew?.call();
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 7),
                          child: Row(
                            children: [
                              Icon(Icons.add_circle_outline,
                                  color: _accent, size: 15),
                              const SizedBox(width: 6),
                              Text(
                                widget.createNewLabel,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: _accent,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      );

      final overlay = Overlay.of(context);
      overlay.insert(_barrierEntry!);
      overlay.insert(_overlayEntry!);
    });
  }

  void _removeOverlay() {
    _barrierEntry?.remove();
    _barrierEntry?.dispose();
    _barrierEntry = null;
    _overlayEntry?.remove();
    _overlayEntry?.dispose();
    _overlayEntry = null;
    if (mounted) {
      _searchController.clear();
      _filteredItems = widget.items;
      setState(() => _isOpen = false);
    }
  }

  String? _getSelectedLabel() {
    if (widget.value == null) return null;
    return widget.items
        .where((i) => i.value == widget.value)
        .firstOrNull
        ?.label;
  }

  Color get _accent => widget.accentColor ?? AppColors.primary;

  @override
  Widget build(BuildContext context) {
    final selectedLabel = _getSelectedLabel();
    final hasAccent = widget.accentColor != null;
    final borderColor =
        hasAccent ? _accent.withValues(alpha: 0.4) : Colors.grey.shade300;
    final iconColor = hasAccent ? _accent.withValues(alpha: 0.6) : null;
    final labelColor =
        hasAccent ? _accent.withValues(alpha: 0.75) : Colors.grey[700];

    return FormField<T>(
      initialValue: widget.value,
      validator: widget.validator,
      builder: (formFieldState) {
        final effectiveErrorText =
            widget.errorText ?? formFieldState.errorText;

        return CompositedTransformTarget(
          link: _layerLink,
          child: GestureDetector(
            key: _fieldKey,
            onTap: widget.enabled && !widget.isLoading && !widget.readOnly
                ? _showOverlay
                : null,
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: widget.label,
                labelStyle: TextStyle(
                  color: labelColor,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.3,
                ),
                floatingLabelStyle: TextStyle(
                  color: hasAccent ? _accent : Colors.grey[700],
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  letterSpacing: 0.4,
                ),
                prefixIcon: widget.prefixIcon != null
                    ? Padding(
                        padding:
                            const EdgeInsets.only(left: 10, right: 6),
                        child: Icon(widget.prefixIcon,
                            size: 16, color: iconColor),
                      )
                    : null,
                prefixIconConstraints: widget.prefixIcon != null
                    ? const BoxConstraints(
                        minWidth: 0, minHeight: 0)
                    : null,
                suffixIcon: widget.isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: Padding(
                          padding: EdgeInsets.all(12),
                          child: CircularProgressIndicator(
                              strokeWidth: 2),
                        ),
                      )
                    : widget.readOnly
                        ? null
                        : (widget.value != null && widget.enabled
                            ? GestureDetector(
                                onTap: () =>
                                    widget.onChanged?.call(null),
                                child: Padding(
                                  padding: const EdgeInsets.only(
                                      right: 4),
                                  child: Icon(Icons.close_rounded,
                                      size: 16,
                                      color: Colors.grey.shade500),
                                ),
                              )
                            : Padding(
                                padding: const EdgeInsets.only(
                                    right: 4),
                                child: Icon(
                                  _isOpen
                                      ? Icons.arrow_drop_up
                                      : Icons.arrow_drop_down,
                                  size: 20,
                                  color: iconColor ??
                                      Colors.grey.shade500,
                                ),
                              )),
                suffixIconConstraints:
                    const BoxConstraints(minWidth: 0, minHeight: 0),
                isDense: true,
                filled: true,
                fillColor: widget.enabled
                    ? Theme.of(context).colorScheme.surface
                    : Colors.grey.shade100,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8)),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: borderColor),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: _accent, width: 2),
                ),
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Colors.red),
                ),
                focusedErrorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide:
                      const BorderSide(color: Colors.red, width: 2),
                ),
                errorText: effectiveErrorText,
                contentPadding:
                    const EdgeInsets.fromLTRB(10, 12, 12, 12),
              ),
              child: Text(
                selectedLabel ??
                    widget.emptyLabel ??
                    widget.hint ??
                    'Seleziona...',
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
                style: TextStyle(
                  color: selectedLabel != null
                      ? Colors.grey[700]
                      : Colors.grey.shade500,
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  letterSpacing: 0.15,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
