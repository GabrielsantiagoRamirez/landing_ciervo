import 'package:flutter/material.dart';

import '../../core/theme/app_breakpoints.dart';

/// Grilla responsive basada en [Wrap] con anchos calculados.
///
/// A diferencia de `GridView` con `childAspectRatio`, esta grilla NO impone
/// una altura fija a las celdas: cada tarjeta crece según su contenido, por lo
/// que el texto nunca se corta. El número de columnas se adapta al ancho
/// disponible (mobile / tablet / desktop) siguiendo un enfoque mobile-first.
class ResponsiveGrid extends StatelessWidget {
  const ResponsiveGrid({
    super.key,
    required this.children,
    this.mobileColumns = 1,
    this.tabletColumns = 2,
    this.desktopColumns = 3,
    this.largeDesktopColumns,
    this.spacing = 16,
    this.runSpacing = 16,
    this.stretch = true,
    this.minItemWidth,
  });

  final List<Widget> children;
  final int mobileColumns;
  final int tabletColumns;
  final int desktopColumns;

  /// Columnas en pantallas > 1600px. Si es null, usa [desktopColumns].
  final int? largeDesktopColumns;
  final double spacing;
  final double runSpacing;

  /// Si es `true`, todas las tarjetas de una misma fila comparten altura
  /// (útil en escritorio para una grilla equilibrada). En móvil la altura
  /// siempre es automática.
  final bool stretch;

  /// Si se define, el número de columnas se calcula también para que cada
  /// ítem no quede más estrecho que este ancho (evita cards aplastadas).
  final double? minItemWidth;

  int _columnsFor(BuildContext context, double maxWidth) {
    int columns;
    if (AppBreakpoints.isMobile(context)) {
      columns = mobileColumns;
    } else if (AppBreakpoints.isTablet(context)) {
      columns = tabletColumns;
    } else if (MediaQuery.sizeOf(context).width > AppBreakpoints.desktopMax) {
      columns = largeDesktopColumns ?? desktopColumns;
    } else {
      columns = desktopColumns;
    }

    final minW = minItemWidth;
    if (minW != null && minW > 0 && maxWidth.isFinite) {
      final byWidth = ((maxWidth + spacing) / (minW + spacing)).floor();
      if (byWidth > 0 && byWidth < columns) columns = byWidth;
    }

    return columns.clamp(1, children.isEmpty ? 1 : children.length);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth;
        var columns = _columnsFor(context, maxWidth);
        if (columns < 1) columns = 1;

        final totalSpacing = spacing * (columns - 1);
        final itemWidth = (maxWidth - totalSpacing) / columns;
        final safeWidth = itemWidth.isFinite && itemWidth > 0
            ? itemWidth
            : maxWidth;

        if (columns == 1 || !stretch) {
          return Wrap(
            spacing: spacing,
            runSpacing: runSpacing,
            children: [
              for (final child in children)
                SizedBox(
                  width: columns == 1 ? maxWidth : safeWidth,
                  child: child,
                ),
            ],
          );
        }

        final rows = <Widget>[];
        for (var i = 0; i < children.length; i += columns) {
          final end =
              (i + columns < children.length) ? i + columns : children.length;
          final rowChildren = children.sublist(i, end);
          rows.add(
            Padding(
              padding: EdgeInsets.only(
                bottom: i + columns < children.length ? runSpacing : 0,
              ),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var c = 0; c < columns; c++) ...[
                      Expanded(
                        child: c < rowChildren.length
                            ? rowChildren[c]
                            : const SizedBox.shrink(),
                      ),
                      if (c < columns - 1) SizedBox(width: spacing),
                    ],
                  ],
                ),
              ),
            ),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: rows,
        );
      },
    );
  }
}
