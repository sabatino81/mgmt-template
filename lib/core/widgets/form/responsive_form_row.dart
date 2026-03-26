import 'package:flutter/material.dart';

/// Responsive row that switches between Row (wide) and Column (narrow).
class ResponsiveFormRow extends StatelessWidget {
  const ResponsiveFormRow({
    required this.children,
    this.breakpoint = 800,
    super.key,
  });

  final List<Widget> children;
  final double breakpoint;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth > breakpoint) {
          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children
                  .asMap()
                  .entries
                  .map((entry) => Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                            left: entry.key == 0 ? 0 : 8,
                            right: entry.key == children.length - 1 ? 0 : 8,
                          ),
                          child: entry.value,
                        ),
                      ))
                  .toList(),
            ),
          );
        }
        return Column(
          children: children
              .where(
                  (child) => child is! SizedBox || (child).height != 0)
              .map((child) => Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: child,
                  ))
              .toList(),
        );
      },
    );
  }
}
