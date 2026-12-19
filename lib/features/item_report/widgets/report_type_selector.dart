import 'package:flutter/material.dart';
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
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          _buildOption(
            context,
            label: 'I lost something',
            type: ReportType.lost,
          ),
          _buildOption(
            context,
            label: 'I found something',
            type: ReportType.found,
          ),
        ],
      ),
    );
  }

  Widget _buildOption(
    BuildContext context, {
    required String label,
    required ReportType type,
  }) {
    final isSelected = selectedType == type;

    return Expanded(
      child: InkWell(
        onTap: () => onChanged(type),
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 14),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected
                ? Theme.of(context).colorScheme.surface
                : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
