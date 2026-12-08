import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/constants.dart';
import '../core/theme.dart';
import '../models/evacuation_center.dart';
import '../models/evacuee.dart';
import '../services/firestore_service.dart';
import '../widgets/app_card.dart';
import '../widgets/evacuee_table.dart';
import 'evacuee_profile_screen.dart';

class DashboardScreen extends StatefulWidget {
  final void Function(int tabIndex) onNavigate;
  const DashboardScreen({super.key, required this.onNavigate});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late final Stream<List<EvacuationCenter>> _centers;
  late final Stream<List<Evacuee>> _evacuees;

  @override
  void initState() {
    super.initState();
    final fs = context.read<FirestoreService>();
    _centers = fs.activeCenters();
    _evacuees = fs.evacuees();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<EvacuationCenter>>(
      stream: _centers,
      builder: (context, centerSnap) {
        return StreamBuilder<List<Evacuee>>(
          stream: _evacuees,
          builder: (context, evSnap) {
            if (centerSnap.hasError || evSnap.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    'Could not load data.\n${centerSnap.error ?? evSnap.error}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.danger),
                  ),
                ),
              );
            }
            if (!centerSnap.hasData || !evSnap.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            return _content(centerSnap.data!, evSnap.data!);
          },
        );
      },
    );
  }

  Widget _content(List<EvacuationCenter> centers, List<Evacuee> all) {
    final active = all.where((e) => e.isActive).toList();

    final todayStart = DateTime(
        DateTime.now().year, DateTime.now().month, DateTime.now().day);
    final today = active
        .where((e) => e.createdAt != null && e.createdAt!.isAfter(todayStart))
        .toList();

    final households = active
        .map((e) => e.householdId)
        .where((id) => id.isNotEmpty)
        .toSet();
    final householdsToday = today
        .map((e) => e.householdId)
        .where((id) => id.isNotEmpty)
        .toSet();

    final priorityPeople = active
        .where((e) => e.needs.any(AppConstants.priorityNeeds.contains))
        .length;

    final occupancy = <String, int>{};
    for (final e in active) {
      occupancy[e.currentCenterId] = (occupancy[e.currentCenterId] ?? 0) + 1;
    }
    final totalCapacity = centers.fold<int>(0, (s, c) => s + c.capacity);
    final totalInCenters =
        centers.fold<int>(0, (s, c) => s + (occupancy[c.id] ?? 0));
    final filledPct = totalCapacity == 0
        ? 0
        : ((totalInCenters / totalCapacity) * 100).round();

    int needCount(String need) =>
        active.where((e) => e.needs.contains(need)).length;

    return RefreshIndicator(
      onRefresh: () async {},
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        children: [
          Text(
            DateFormat('EEEE, d MMMM yyyy').format(DateTime.now()).toUpperCase(),
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.teal,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Operations overview',
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.75,
              color: AppColors.text,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'A real-time view of evacuees, households, priority needs, and center capacity across Valencia City.',
            style: TextStyle(
              color: AppColors.muted,
              fontSize: 14,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => widget.onNavigate(2),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.teal,
              minimumSize: const Size.fromHeight(44),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(Icons.add, size: 20),
            label: const Text(
              'Register evacuee',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _StatTile(
                  icon: Icons.people_outline,
                  iconColor: AppColors.teal,
                  iconBg: AppColors.tealSoft,
                  badge: '+${today.length} today',
                  badgeColor: AppColors.teal,
                  badgeBg: AppColors.tealSoft,
                  badgeBorder: AppColors.tealAccent.withValues(alpha: 0.2),
                  value: '${active.length}',
                  label: 'Active evacuees',
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: _StatTile(
                  icon: Icons.groups_outlined,
                  iconColor: AppColors.blueText,
                  iconBg: AppColors.blueSoft,
                  badge: '+${householdsToday.length} today',
                  badgeColor: AppColors.blueText,
                  badgeBg: AppColors.blueSoft,
                  badgeBorder: AppColors.blue.withValues(alpha: 0.2),
                  value: '${households.length}',
                  label: 'Households',
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _StatTile(
                  icon: Icons.favorite_border,
                  iconColor: AppColors.amberText,
                  iconBg: AppColors.amberSoft,
                  badge: priorityPeople > 0 ? 'Needs action' : 'All clear',
                  badgeColor:
                      priorityPeople > 0 ? AppColors.amberText : AppColors.teal,
                  badgeBg:
                      priorityPeople > 0 ? AppColors.amberSoft : AppColors.tealSoft,
                  badgeBorder: (priorityPeople > 0
                          ? AppColors.amber
                          : AppColors.tealAccent)
                      .withValues(alpha: 0.25),
                  value: '$priorityPeople',
                  label: 'Priority needs',
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: _StatTile(
                  icon: Icons.apartment,
                  iconColor: AppColors.purple,
                  iconBg: AppColors.purpleSoft,
                  badge: '$filledPct% filled',
                  badgeColor: AppColors.textSecondary,
                  badgeBg: AppColors.divider,
                  badgeBorder: AppColors.muted.withValues(alpha: 0.2),
                  value: '${centers.length}',
                  label: 'Active centers',
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Evacuation center capacity',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
                                color: AppColors.text,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Live occupancy across operating centers',
                              style: TextStyle(
                                color: AppColors.muted,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      OutlinedButton.icon(
                        onPressed: () => widget.onNavigate(3),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.textSecondary,
                          side: const BorderSide(color: AppColors.border),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
                        ),
                        icon: const Icon(Icons.arrow_forward, size: 15),
                        iconAlignment: IconAlignment.end,
                        label: const Text(
                          'View all',
                          style: TextStyle(fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: AppColors.divider),
                if (centers.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(20),
                    child: Text(
                      'No active centers yet. Add them in Firestore.',
                      style: TextStyle(color: AppColors.muted),
                    ),
                  ),
                for (var i = 0; i < centers.length; i++) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 18),
                    child: _CapacityRow(
                      center: centers[i],
                      occupied: occupancy[centers[i].id] ?? 0,
                      color: _centerColor(i, occupancy[centers[i].id] ?? 0,
                          centers[i].capacity),
                    ),
                  ),
                  if (i < centers.length - 1)
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20),
                      child: Divider(height: 1, color: AppColors.divider),
                    ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Priority needs',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
                                color: AppColors.text,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Cases requiring attention',
                              style: TextStyle(
                                color: AppColors.muted,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 36,
                        height: 36,
                        decoration: const BoxDecoration(
                          color: AppColors.amberSoft,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.warning_amber_rounded,
                          size: 18,
                          color: AppColors.amber,
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: AppColors.divider),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      for (final n in AppConstants.priorityNeeds)
                        _NeedRow(
                          label: n,
                          count: needCount(n),
                          style: _needBadgeStyle(n),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 12, 16),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Recent registrations',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
                                color: AppColors.text,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Latest intake activity from all centers',
                              style: TextStyle(
                                color: AppColors.muted,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: () => widget.onNavigate(1),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.teal,
                        ),
                        child: const Text(
                          'View directory',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (all.isEmpty)
                  const Padding(
                    padding: EdgeInsets.fromLTRB(20, 0, 20, 20),
                    child: Text(
                      'No registrations yet.',
                      style: TextStyle(color: AppColors.muted),
                    ),
                  )
                else
                  EvacueeTable(
                    evacuees: all.take(5).toList(),
                    onTapRow: (evacuee) => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => EvacueeProfileScreen(
                          evacueeId: evacuee.id,
                          onNavigate: widget.onNavigate,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static Color _centerColor(int index, int occupied, int capacity) {
    final ratio = capacity == 0 ? 0.0 : occupied / capacity;
    if (ratio >= 0.9) return AppColors.danger;
    if (ratio >= 0.7) return AppColors.amber;
    const palette = [AppColors.amber, AppColors.tealAccent, AppColors.blue];
    return palette[index % palette.length];
  }

  static ({Color bg, Color fg, Color border}) _needBadgeStyle(String need) {
    switch (need) {
      case AppConstants.needMedical:
        return (
          bg: AppColors.dangerSoft,
          fg: AppColors.danger,
          border: AppColors.danger.withValues(alpha: 0.2),
        );
      case AppConstants.needSenior:
        return (
          bg: AppColors.amberSoft,
          fg: AppColors.amberText,
          border: AppColors.amber.withValues(alpha: 0.25),
        );
      case AppConstants.needPregnant:
        return (
          bg: AppColors.blueSoft,
          fg: AppColors.blueText,
          border: AppColors.blue.withValues(alpha: 0.2),
        );
      default:
        return (
          bg: AppColors.divider,
          fg: AppColors.textSecondary,
          border: AppColors.muted.withValues(alpha: 0.2),
        );
    }
  }
}

class _StatTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String badge;
  final Color badgeColor;
  final Color badgeBg;
  final Color badgeBorder;
  final String value;
  final String label;

  const _StatTile({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.badge,
    required this.badgeColor,
    required this.badgeBg,
    required this.badgeBorder,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 20, color: iconColor),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: badgeBorder),
                  ),
                  child: Text(
                    badge,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: badgeColor,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            value,
            style: const TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.75,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.muted,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _CapacityRow extends StatelessWidget {
  final EvacuationCenter center;
  final int occupied;
  final Color color;

  const _CapacityRow({
    required this.center,
    required this.occupied,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final ratio = center.capacity == 0
        ? 0.0
        : (occupied / center.capacity).clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    center.centerName,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: Color(0xFF1D293D),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    center.barangay,
                    style: const TextStyle(
                      color: AppColors.subtle,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              '$occupied',
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 18,
                color: AppColors.text,
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 2),
              child: Text(
                ' / ${center.capacity}',
                style: const TextStyle(
                  color: AppColors.subtle,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 8,
            color: color,
            backgroundColor: AppColors.divider,
          ),
        ),
      ],
    );
  }
}

class _NeedRow extends StatelessWidget {
  final String label;
  final int count;
  final ({Color bg, Color fg, Color border}) style;

  const _NeedRow({
    required this.label,
    required this.count,
    required this.style,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: style.bg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: style.border),
            ),
            child: Text(
              '$count ${count == 1 ? 'person' : 'people'}',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: style.fg,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
