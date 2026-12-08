import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../core/theme.dart';

class StatusBadge extends StatelessWidget {
  final String status;

  const StatusBadge({super.key, required this.status});

  static ({String label, Color bg, Color fg, Color border}) styleFor(
      String status) {
    switch (status) {
      case AppConstants.statusNeedsAssistance:
        return (
          label: AppConstants.statusLabel(status),
          bg: AppColors.amberSoft,
          fg: AppColors.amberText,
          border: AppColors.amber.withValues(alpha: 0.25),
        );
      case AppConstants.statusFollowUp:
        return (
          label: AppConstants.statusLabel(status),
          bg: AppColors.blueSoft,
          fg: AppColors.blueText,
          border: AppColors.blue.withValues(alpha: 0.2),
        );
      case AppConstants.statusDeparted:
        return (
          label: AppConstants.statusLabel(status),
          bg: AppColors.divider,
          fg: AppColors.muted,
          border: AppColors.muted.withValues(alpha: 0.2),
        );
      default:
        return (
          label: AppConstants.statusLabel(status),
          bg: AppColors.tealSoft,
          fg: AppColors.teal,
          border: AppColors.tealAccent.withValues(alpha: 0.2),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = styleFor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: s.bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: s.border),
      ),
      child: Text(
        s.label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: s.fg,
        ),
      ),
    );
  }
}
