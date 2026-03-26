import 'package:flutter/material.dart';

/// A single row in a [FrozenTable]. The [frozenCell] stays pinned at the left
/// while [cells] scroll horizontally.
class FrozenRow {
  const FrozenRow({
    required this.frozenCell,
    required this.cells,
    this.decoration,
    this.height = 32,
  });

  final Widget frozenCell;
  final List<Widget> cells;
  final Decoration? decoration;
  final double height;

  /// Create a [FrozenRow] by splitting a [TableRow] at the first column.
  factory FrozenRow.fromTableRow(TableRow row, {double height = 32}) {
    return FrozenRow(
      frozenCell: row.children[0],
      cells: row.children.sublist(1),
      decoration: row.decoration,
      height: height,
    );
  }
}

/// Table with a frozen first column and horizontally scrollable data columns.
/// Each row's first cell stays pinned; the remaining cells scroll.
///
/// [topOverlay] is rendered above all rows inside the scrollable area,
/// spanning the full data width. The frozen-column side shows [topOverlayFrozen]
/// (or empty space) at the same height so everything lines up.
class FrozenTable extends StatefulWidget {
  const FrozenTable({
    super.key,
    required this.rows,
    this.frozenColumnWidth = 200,
    this.dataColumnWidth = 90,
    this.topOverlay,
    this.topOverlayFrozen,
    this.topOverlayHeight = 28,
  });

  final List<FrozenRow> rows;
  final double frozenColumnWidth;
  final double dataColumnWidth;
  final Widget? topOverlay;
  final Widget? topOverlayFrozen;
  final double topOverlayHeight;

  @override
  State<FrozenTable> createState() => _FrozenTableState();
}

class _FrozenTableState extends State<FrozenTable> {
  final _scrollCtrl = ScrollController();

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.rows.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final dataCount = widget.rows.first.cells.length;
    final dataWidth = dataCount * widget.dataColumnWidth;

    final hasOverlay = widget.topOverlay != null;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ─── Frozen first column ───
        Container(
          width: widget.frozenColumnWidth,
          decoration: BoxDecoration(
            border: Border(
              right: BorderSide(
                color:
                    theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
              ),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (hasOverlay)
                SizedBox(
                  height: widget.topOverlayHeight,
                  child: widget.topOverlayFrozen,
                ),
              for (final row in widget.rows)
                Container(
                  height: row.height,
                  decoration: row.decoration,
                  alignment: Alignment.centerLeft,
                  child: row.frozenCell,
                ),
            ],
          ),
        ),
        // ─── Scrollable data columns ───
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Scrollbar(
              controller: _scrollCtrl,
              thumbVisibility: true,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: SingleChildScrollView(
                  controller: _scrollCtrl,
                  scrollDirection: Axis.horizontal,
                  child: SizedBox(
                    width: dataWidth,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (hasOverlay)
                          SizedBox(
                            height: widget.topOverlayHeight,
                            child: widget.topOverlay,
                          ),
                        for (final row in widget.rows)
                          Container(
                            height: row.height,
                            decoration: row.decoration,
                            child: Row(
                              children: [
                                for (final cell in row.cells)
                                  SizedBox(
                                    width: widget.dataColumnWidth,
                                    child: cell,
                                  ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
