import 'package:flutter/material.dart';

/// Makes a column-based page scrollable while still filling the screen when
/// its content is shorter than the viewport. Spacers keep working because the
/// child is laid out with a minimum height equal to the available height.
class FillScrollView extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const FillScrollView({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
  });

  @override
  Widget build(BuildContext context) {
    final resolvedPadding = padding.resolve(Directionality.of(context));
    return LayoutBuilder(
      builder: (context, constraints) {
        final availableHeight =
            constraints.maxHeight - resolvedPadding.vertical;
        return SingleChildScrollView(
          padding: resolvedPadding,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: availableHeight > 0 ? availableHeight : 0,
            ),
            child: IntrinsicHeight(child: child),
          ),
        );
      },
    );
  }
}
