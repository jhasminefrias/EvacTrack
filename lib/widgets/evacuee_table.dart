import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';
import '../models/evacuee.dart';
import 'status_badge.dart';

class EvacueeTable extends StatelessWidget {
  final List<Evacuee> evacuees;
  final ValueChanged<Evacuee> onTapRow;

  const EvacueeTable({
    super.key,
    required this.evacuees,
    required this.onTapRow,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final tableWidth =
            constraints.maxWidth > 740 ? constraints.maxWidth : 740.0;
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: tableWidth,
            child: Column(
              children: [
                Container(
                  color: AppColors.bg,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  child: const Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: Text(
                          'EVACUEE',
                          style: TextStyle(
                            color: AppColors.subtle,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          'CENTER',
                          style: TextStyle(
                            color: AppColors.subtle,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          'HOUSEHOLD',
                          style: TextStyle(
                            color: AppColors.subtle,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 210,
                        child: Text(
                          'STATUS',
                          style: TextStyle(
                            color: AppColors.subtle,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                for (var i = 0; i < evacuees.length; i++) ...[
                  _EvacueeTableRow(
                    evacuee: evacuees[i],
                    onTap: () => onTapRow(evacuees[i]),
                  ),
                  if (i < evacuees.length - 1)
                    const Divider(height: 1, color: AppColors.divider),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _EvacueeTableRow extends StatelessWidget {
  final Evacuee evacuee;
  final VoidCallback onTap;

  const _EvacueeTableRow({required this.evacuee, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Row(
          children: [
            Expanded(
              flex: 3,
              child: Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: AppColors.tealSoft,
                      child: Text(
                        evacuee.initials,
                        style: const TextStyle(
                          color: AppColors.teal,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            evacuee.fullName,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                              color: Color(0xFF1D293D),
                            ),
                          ),
                          Text(
                            evacuee.evacueeCode,
                            style: const TextStyle(
                              color: AppColors.subtle,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Text(
                  evacuee.currentCenterName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF45556C),
                  ),
                ),
              ),
            ),
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Text(
                  evacuee.householdName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF45556C),
                  ),
                ),
              ),
            ),
            SizedBox(
              width: 210,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(child: StatusBadge(status: evacuee.status)),
                  const SizedBox(width: 6),
                  const Icon(
                    Icons.chevron_right,
                    size: 18,
                    color: AppColors.subtle,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
