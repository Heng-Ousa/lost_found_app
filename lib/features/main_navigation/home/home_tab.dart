import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/localization/locale_keys.dart';

enum _HomeCategory { all, phones, wallets, keys }

enum _HomeView { list, map }

class _HomeReport {
  const _HomeReport({
    required this.titleKey,
    required this.placeKey,
    required this.timeKey,
    required this.initials,
    required this.category,
    required this.isFound,
  });

  final String titleKey;
  final String placeKey;
  final String timeKey;
  final String initials;
  final _HomeCategory category;
  final bool isFound;
}

const _reports = [
  _HomeReport(
    titleKey: LocaleKeys.homeWalletTitle,
    placeKey: LocaleKeys.homeWalletPlace,
    timeKey: LocaleKeys.homeWalletTime,
    initials: 'WL',
    category: _HomeCategory.wallets,
    isFound: false,
  ),
  _HomeReport(
    titleKey: LocaleKeys.homeKeysTitle,
    placeKey: LocaleKeys.homeKeysPlace,
    timeKey: LocaleKeys.homeKeysTime,
    initials: 'KY',
    category: _HomeCategory.keys,
    isFound: true,
  ),
  _HomeReport(
    titleKey: LocaleKeys.homePhoneTitle,
    placeKey: LocaleKeys.homePhonePlace,
    timeKey: LocaleKeys.homePhoneTime,
    initials: 'PH',
    category: _HomeCategory.phones,
    isFound: false,
  ),
];

class HomeTab extends StatefulWidget {
  const HomeTab({super.key, this.onOpenSearch});

  final VoidCallback? onOpenSearch;

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  var _selectedCategory = _HomeCategory.all;
  var _selectedView = _HomeView.list;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final visibleReports = _selectedCategory == _HomeCategory.all
        ? _reports
        : _reports
              .where((report) => report.category == _selectedCategory)
              .toList();

    if (_selectedView == _HomeView.map) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _locationHeader(theme, compact: true),
              const SizedBox(height: 16),
              _searchField(theme),
              const SizedBox(height: 16),
              _viewHeader(theme, LocaleKeys.homeNearYou.tr),
              const SizedBox(height: 10),
              Expanded(child: _HomeMapPreview(reports: visibleReports)),
            ],
          ),
        ),
      );
    }

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        children: [
          _locationHeader(theme),
          const SizedBox(height: 16),
          _searchField(theme),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _categoryChip(
                  theme,
                  label: LocaleKeys.homeCategoryAll.tr,
                  category: _HomeCategory.all,
                ),
                const SizedBox(width: 8),
                _categoryChip(
                  theme,
                  label: LocaleKeys.homeCategoryPhones.tr,
                  category: _HomeCategory.phones,
                ),
                const SizedBox(width: 8),
                _categoryChip(
                  theme,
                  label: LocaleKeys.homeCategoryWallets.tr,
                  category: _HomeCategory.wallets,
                ),
                const SizedBox(width: 8),
                _categoryChip(
                  theme,
                  label: LocaleKeys.homeCategoryKeys.tr,
                  category: _HomeCategory.keys,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _viewHeader(theme, LocaleKeys.homeRecentReports.tr),
          const SizedBox(height: 10),
          ...visibleReports.map(
            (report) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _ReportCard(report: report),
            ),
          ),
        ],
      ),
    );
  }

  Widget _locationHeader(ThemeData theme, {bool compact = false}) {
    final colorScheme = theme.colorScheme;

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!compact) ...[
                Text(
                  LocaleKeys.homeYourArea.tr,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 3),
              ],
              Row(
                children: [
                  Icon(
                    Icons.location_on_rounded,
                    size: 16,
                    color: colorScheme.onSurface,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    LocaleKeys.homeArea.tr,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (!compact)
          Semantics(
            label: LocaleKeys.notifications.tr,
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: colorScheme.outlineVariant),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Icon(
                    Icons.notifications_none_rounded,
                    color: colorScheme.onSurface,
                    size: 21,
                  ),
                  Positioned(
                    top: 8,
                    right: 9,
                    child: Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: colorScheme.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _searchField(ThemeData theme) {
    final colorScheme = theme.colorScheme;

    return SizedBox(
      height: 44,
      child: TextField(
        readOnly: true,
        onTap: widget.onOpenSearch,
        decoration: InputDecoration(
          hintText: LocaleKeys.homeSearchHint.tr,
          prefixIcon: Icon(
            Icons.search_rounded,
            color: colorScheme.onSurfaceVariant,
          ),
          filled: true,
          fillColor: colorScheme.surfaceContainerHighest,
          contentPadding: const EdgeInsets.symmetric(vertical: 10),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
          ),
        ),
      ),
    );
  }

  Widget _viewHeader(ThemeData theme, String title) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title.toUpperCase(),
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: 0.2,
            ),
          ),
        ),
        _viewSelector(theme, LocaleKeys.homeViewList.tr, _HomeView.list),
        _viewSelector(theme, LocaleKeys.homeViewMap.tr, _HomeView.map),
      ],
    );
  }

  Widget _categoryChip(
    ThemeData theme, {
    required String label,
    required _HomeCategory category,
  }) {
    final selected = _selectedCategory == category;

    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      onSelected: (_) => setState(() => _selectedCategory = category),
      labelStyle: theme.textTheme.labelMedium?.copyWith(
        color: selected
            ? theme.colorScheme.onPrimary
            : theme.colorScheme.onSurface,
        fontWeight: FontWeight.w500,
      ),
      selectedColor: theme.colorScheme.primary,
      backgroundColor: theme.colorScheme.surface,
      side: BorderSide(
        color: selected
            ? theme.colorScheme.primary
            : theme.colorScheme.outlineVariant,
      ),
      shape: const StadiumBorder(),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: VisualDensity.compact,
      padding: const EdgeInsets.symmetric(horizontal: 6),
    );
  }

  Widget _viewSelector(ThemeData theme, String label, _HomeView view) {
    final selected = _selectedView == view;

    return InkWell(
      onTap: () => setState(() => _selectedView = view),
      borderRadius: BorderRadius.circular(10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? theme.colorScheme.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: theme.colorScheme.shadow.withValues(alpha: 0.08),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: selected
                ? theme.colorScheme.onSurface
                : theme.colorScheme.onSurfaceVariant,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  const _ReportCard({required this.report});

  final _HomeReport report;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: 0.8),
        ),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.035),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              report.initials,
              style: theme.textTheme.titleSmall?.copyWith(
                color: colorScheme.onSurfaceVariant.withValues(alpha: 0.55),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        report.titleKey.tr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    _StatusBadge(isFound: report.isFound),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  report.placeKey.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  report.timeKey.tr,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.isFound});

  final bool isFound;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: isFound ? theme.colorScheme.primary : const Color(0xFF171717),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        (isFound ? LocaleKeys.homeFound : LocaleKeys.homeLost).tr.toUpperCase(),
        style: theme.textTheme.labelSmall?.copyWith(
          color: isFound ? theme.colorScheme.onPrimary : Colors.white,
          fontWeight: FontWeight.w700,
          fontSize: 8,
          letterSpacing: 0.25,
        ),
      ),
    );
  }
}

class _HomeMapPreview extends StatefulWidget {
  const _HomeMapPreview({required this.reports});

  final List<_HomeReport> reports;

  static const _positions = [
    (x: 0.34, y: 0.30),
    (x: 0.73, y: 0.21),
    (x: 0.53, y: 0.68),
  ];

  @override
  State<_HomeMapPreview> createState() => _HomeMapPreviewState();
}

class _HomeMapPreviewState extends State<_HomeMapPreview> {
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
                    constraints.maxWidth * _HomeMapPreview._positions[index].x -
                    18,
                top:
                    constraints.maxHeight *
                        _HomeMapPreview._positions[index].y -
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

  final _HomeReport report;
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

  final _HomeReport report;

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
            _StatusBadge(isFound: report.isFound),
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
