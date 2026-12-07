import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/localization/locale_keys.dart';
import 'home_data.dart';
import 'home_report_card.dart';

class HomeMapPreview extends StatefulWidget {
  const HomeMapPreview({super.key, required this.reports});

  final List<HomeReport> reports;

  static const _positions = [
    (x: 0.34, y: 0.30),
    (x: 0.73, y: 0.21),
    (x: 0.53, y: 0.68),
  ];

  @override
  State<HomeMapPreview> createState() => _HomeMapPreviewState();
}

class _HomeMapPreviewState extends State<HomeMapPreview> {
  var _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final reports = widget.reports;
    final selectedReport = reports.isEmpty
        ? null
        : reports[_selectedIndex.clamp(0, reports.length - 1)];

    return ClipRRect(
      key: const ValueKey('home-map-preview'),
      borderRadius: BorderRadius.circular(16),
      child: LayoutBuilder(
        builder: (context, constraints) => Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _HomeMapPainter(
                  isDark: theme.brightness == Brightness.dark,
                  mapLabelStyle: theme.textTheme.labelSmall!.copyWith(
                    fontSize: 8,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
            Positioned(
              top: 12,
              left: 12,
              child: _MapLegend(colorScheme: theme.colorScheme),
            ),
            for (var index = 0; index < reports.length; index++)
              Positioned(
                left:
                    constraints.maxWidth * HomeMapPreview._positions[index].x -
                    18,
                top:
                    constraints.maxHeight * HomeMapPreview._positions[index].y -
                    18,
                child: _MapMarker(
                  key: ValueKey('home-map-marker-$index'),
                  report: reports[index],
                  selected: index == _selectedIndex,
                  onTap: () => setState(() => _selectedIndex = index),
                ),
              ),
            if (selectedReport case final report?)
              Positioned(
                left: 12,
                right: 12,
                bottom: 12,
                child: _MapReportCard(report: report),
              ),
          ],
        ),
      ),
    );
  }
}

class _MapLegend extends StatelessWidget {
  const _MapLegend({required this.colorScheme});

  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: colorScheme.surface,
      borderRadius: BorderRadius.circular(18),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _LegendItem(
              label: LocaleKeys.homeLost.tr,
              color: const Color(0xFF171717),
            ),
            const SizedBox(width: 10),
            _LegendItem(
              label: LocaleKeys.homeFound.tr,
              color: const Color(0xFFFFC400),
              outlined: true,
            ),
          ],
        ),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({
    required this.label,
    required this.color,
    this.outlined = false,
  });

  final String label;
  final Color color;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: outlined
                ? Border.all(color: Colors.black, width: 0.8)
                : null,
          ),
        ),
        const SizedBox(width: 4),
        Text(label, style: Theme.of(context).textTheme.labelSmall),
      ],
    );
  }
}

class _MapMarker extends StatelessWidget {
  const _MapMarker({
    super.key,
    required this.report,
    required this.selected,
    required this.onTap,
  });

  final HomeReport report;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final markerColor = report.isFound
        ? const Color(0xFFFFC400)
        : const Color(0xFF171717);

    return Semantics(
      button: true,
      label: report.titleKey.tr,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: selected ? 38 : 34,
          height: selected ? 38 : 34,
          decoration: BoxDecoration(
            color: markerColor,
            shape: BoxShape.circle,
            border: Border.all(
              color: report.isFound ? Colors.black : Colors.white,
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: markerColor.withValues(alpha: selected ? 0.35 : 0.2),
                blurRadius: selected ? 9 : 5,
                spreadRadius: selected ? 2 : 0,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MapReportCard extends StatelessWidget {
  const _MapReportCard({required this.report});

  final HomeReport report;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Material(
      color: colorScheme.surface,
      borderRadius: BorderRadius.circular(16),
      elevation: 8,
      shadowColor: colorScheme.shadow.withValues(alpha: 0.2),
      child: Padding(
        padding: const EdgeInsets.all(9),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(11),
              ),
              child: Text(
                report.initials,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: colorScheme.onSurfaceVariant.withValues(alpha: 0.65),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    report.titleKey.tr,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${report.placeKey.tr} · ${report.timeKey.tr}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            HomeStatusBadge(isFound: report.isFound),
          ],
        ),
      ),
    );
  }
}

class _HomeMapPainter extends CustomPainter {
  _HomeMapPainter({required this.isDark, required this.mapLabelStyle});

  final bool isDark;
  final TextStyle mapLabelStyle;

  @override
  void paint(Canvas canvas, Size size) {
    final background = isDark
        ? const Color(0xFF202124)
        : const Color(0xFFF4F4F2);
    final blocks = isDark ? const Color(0xFF303134) : const Color(0xFFE7E7E5);
    canvas.drawColor(background, BlendMode.src);
    final blockPaint = Paint()..color = blocks;
    const columns = 3;
    const rows = 5;
    final marginX = size.width * 0.025;
    final marginY = size.height * 0.025;
    final gapX = size.width * 0.045;
    final gapY = size.height * 0.03;
    final blockWidth =
        (size.width - marginX * 2 - gapX * (columns - 1)) / columns;
    final blockHeight = (size.height - marginY * 2 - gapY * (rows - 1)) / rows;

    for (var row = 0; row < rows; row++) {
      for (var column = 0; column < columns; column++) {
        final rect = Rect.fromLTWH(
          marginX + column * (blockWidth + gapX),
          marginY + row * (blockHeight + gapY),
          blockWidth,
          blockHeight,
        );
        canvas.drawRect(rect, blockPaint);
      }
    }

    final labelColor = isDark
        ? const Color(0xFF92969A)
        : const Color(0xFF9A9A98);
    _drawMapLabel(
      canvas,
      'ST. 271',
      Offset(size.width * 0.04, size.height * 0.31),
      labelColor,
    );
    _drawMapLabel(
      canvas,
      'MONIVONG',
      Offset(size.width * 0.73, size.height * 0.57),
      labelColor,
    );
  }

  void _drawMapLabel(
    Canvas canvas,
    String label,
    Offset position,
    Color color,
  ) {
    final painter = TextPainter(
      text: TextSpan(
        text: label,
        style: mapLabelStyle.copyWith(color: color),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, position);
  }

  @override
  bool shouldRepaint(covariant _HomeMapPainter oldDelegate) =>
      oldDelegate.isDark != isDark ||
      oldDelegate.mapLabelStyle != mapLabelStyle;
}
