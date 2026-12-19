import 'package:flutter/material.dart';
import '../../report_ui.dart' show yellow;
import 'package:l_f_app/features/item_report/controllers/item_report_controller.dart';

class ReportTypeSelector extends StatelessWidget {
  final ReportType selectedType;
  final ValueChanged<ReportType> onChanged;

  const ReportTypeSelector({
    super.key,
    required this.selectedType,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final type in ReportType.values)
                Expanded(child: _option(context, type)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _option(BuildContext context, ReportType type) {
    final selected = selectedType == type;
    final colors = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(12);
    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: Material(
        color: selected ? yellow : Colors.transparent,
        borderRadius: radius,
        animationDuration: const Duration(milliseconds: 180),
        child: InkWell(
          borderRadius: radius,
          onTap: () {
            if (!selected) onChanged(type);
          },
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (selected) ...[
                  const Icon(
                    Icons.check_rounded,
                    size: 18,
                    color: Colors.black,
                  ),
                  const SizedBox(width: 4),
                ],
                Flexible(
                  child: Text(
                    type == ReportType.lost
                        ? 'I lost an item'
                        : 'I found an item',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.25,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected ? Colors.black : colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
