import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../models/assistance_record.dart';
import '../models/evacuee.dart';
import '../models/transfer_record.dart';
import '../services/firestore_service.dart';
import '../widgets/app_card.dart';
import '../widgets/app_header.dart';
import '../widgets/status_badge.dart';
import 'assistance_screen.dart';
import 'edit_evacuee_screen.dart';
import 'transfers_screen.dart';

class EvacueeProfileScreen extends StatefulWidget {
  final String evacueeId;
  final void Function(int tabIndex)? onNavigate;

  const EvacueeProfileScreen({
    super.key,
    required this.evacueeId,
    this.onNavigate,
  });

  @override
  State<EvacueeProfileScreen> createState() => _EvacueeProfileScreenState();
}

class _EvacueeProfileScreenState extends State<EvacueeProfileScreen> {
  late final Stream<List<Evacuee>> _evacueesStream;
  late final Stream<List<TransferRecord>> _transfersStream;
  late final Stream<List<AssistanceRecord>> _assistanceStream;

  @override
  void initState() {
    super.initState();
    final fs = context.read<FirestoreService>();
    _evacueesStream = fs.evacuees();
    _transfersStream = fs.transfers();
    _assistanceStream = fs.assistanceRecords();
  }

  int _completenessPct(Evacuee e) {
    final checks = [
      e.firstName.isNotEmpty,
      e.lastName.isNotEmpty,
      e.birthDate != null,
      e.sex.isNotEmpty,
      e.contactNumber.isNotEmpty,
      e.homeBarangay.isNotEmpty,
      e.householdName.isNotEmpty,
      e.currentCenterId.isNotEmpty,
    ];
    final filled = checks.where((c) => c).length;
    return ((filled / checks.length) * 100).round();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: const AppHeader(),
      body: StreamBuilder<List<Evacuee>>(
        stream: _evacueesStream,
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final all = snap.data!;
          final matches = all.where((e) => e.id == widget.evacueeId).toList();
          if (matches.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Record not found.'),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Back to directory'),
                  ),
                ],
              ),
            );
          }

          final evacuee = matches.first;
          final householdMembers = all
              .where((e) =>
                  e.householdId.isNotEmpty &&
                  e.householdId == evacuee.householdId &&
                  e.id != evacuee.id)
              .toList();
          final completeness = _completenessPct(evacuee);

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => Navigator.of(context).pop(),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.muted,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                  ),
                  icon: const Icon(Icons.arrow_back, size: 17),
                  label: const Text('Back to directory'),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.teal,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      evacuee.initials,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              evacuee.fullName,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: AppColors.text,
                              ),
                            ),
                            StatusBadge(status: evacuee.status),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          [
                            evacuee.evacueeCode,
                            if (evacuee.age != null) '${evacuee.age} years old',
                            if (evacuee.sex.isNotEmpty) evacuee.sex,
                          ].join('   •   '),
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => EditEvacueeScreen(evacuee: evacuee),
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.text,
                        side: const BorderSide(color: AppColors.border),
                        minimumSize: const Size.fromHeight(44),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Edit record',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => showRecordTransferDialog(
                        context,
                        initialEvacuee: evacuee,
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.teal,
                        minimumSize: const Size.fromHeight(44),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.swap_horiz, size: 18),
                      label: const Text('Transfer'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              AppCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: AppColors.tealSoft,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.home_outlined,
                            size: 18,
                            color: AppColors.teal,
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Text(
                          'Current stay',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.text,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _InfoGridRow(
                      leftLabel: 'EVACUATION CENTER',
                      leftValue: evacuee.currentCenterName,
                      rightLabel: 'ROOM / AREA',
                      rightValue: evacuee.assignedArea.isEmpty
                          ? 'Unassigned'
                          : evacuee.assignedArea,
                    ),
                    const SizedBox(height: 14),
                    _InfoGridRow(
                      leftLabel: 'ARRIVAL',
                      leftValue: evacuee.arrivalAt == null
                          ? '—'
                          : DateFormat('MMM d • h:mm a')
                              .format(evacuee.arrivalAt!),
                      rightLabel: 'HOME BARANGAY',
                      rightValue: evacuee.homeBarangay.isEmpty
                          ? '—'
                          : evacuee.homeBarangay,
                    ),
                    const SizedBox(height: 14),
                    _InfoGridRow(
                      leftLabel: 'CONTACT NUMBER',
                      leftValue: evacuee.contactNumber.isEmpty
                          ? 'Not provided'
                          : evacuee.contactNumber,
                      rightLabel: 'REGISTERED BY',
                      rightValue: evacuee.registeredByName.isEmpty
                          ? 'Staff'
                          : evacuee.registeredByName,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              AppCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: AppColors.blueSoft,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.groups_outlined,
                            size: 18,
                            color: AppColors.blueText,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                evacuee.householdName.isEmpty
                                    ? 'Household'
                                    : evacuee.householdName,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.text,
                                ),
                              ),
                              Text(
                                '${householdMembers.length + 1} ${(householdMembers.length + 1) == 1 ? 'member' : 'members'} • accounted for',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.subtle,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    if (householdMembers.isEmpty)
                      const Text(
                        'No other household members linked yet.',
                        style: TextStyle(color: AppColors.muted, fontSize: 13),
                      )
                    else
                      for (final member in householdMembers)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: InkWell(
                            onTap: () => Navigator.of(context).pushReplacement(
                              MaterialPageRoute(
                                builder: (_) => EvacueeProfileScreen(
                                  evacueeId: member.id,
                                  onNavigate: widget.onNavigate,
                                ),
                              ),
                            ),
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.bg,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 18,
                                    backgroundColor: Colors.white,
                                    child: Text(
                                      member.initials,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          member.fullName,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 14,
                                          ),
                                        ),
                                        Text(
                                          [
                                            if (member
                                                .relationshipToHead.isNotEmpty)
                                              member.relationshipToHead,
                                            if (member.age != null)
                                              '${member.age}',
                                          ].join(' • '),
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
                        ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              AppCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: AppColors.purpleSoft,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.swap_horiz,
                            size: 18,
                            color: AppColors.purple,
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Text(
                          'Stay history',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.text,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    StreamBuilder<List<TransferRecord>>(
                      stream: _transfersStream,
                      builder: (context, trSnap) {
                        final history = (trSnap.data ?? const [])
                            .where((t) => t.evacueeId == evacuee.id)
                            .toList();
                        return Column(
                          children: [
                            _TimelineEntry(
                              color: AppColors.teal,
                              title: 'Arrived at ${evacuee.currentCenterName}',
                              subtitle: evacuee.arrivalAt == null
                                  ? 'Current center'
                                  : DateFormat('MMM d, yyyy • h:mm a')
                                      .format(evacuee.arrivalAt!),
                              showLine: true,
                            ),
                            for (final t in history)
                              _TimelineEntry(
                                color: AppColors.purple,
                                title:
                                    'Transferred: ${t.fromCenterName} → ${t.toCenterName}',
                                subtitle: DateFormat('MMM d, yyyy • h:mm a')
                                    .format(t.transferDateTime),
                                showLine: true,
                              ),
                            _TimelineEntry(
                              color: AppColors.subtle,
                              title:
                                  'Registered (${evacuee.homeBarangay.isEmpty ? 'Intake desk' : '${evacuee.homeBarangay} intake'})',
                              subtitle: evacuee.createdAt == null
                                  ? 'Initial registration'
                                  : DateFormat('MMM d, yyyy • h:mm a')
                                      .format(evacuee.createdAt!),
                              showLine: false,
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
              if (evacuee.needs.isNotEmpty ||
                  evacuee.needsNotes.isNotEmpty) ...[
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.amberSoft,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.amber.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.warning_amber_rounded,
                            size: 19,
                            color: AppColors.amberText,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Priority assistance',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.amberText,
                            ),
                          ),
                        ],
                      ),
                      if (evacuee.needs.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            for (final need in evacuee.needs)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  need,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.amberText,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                      if (evacuee.needsNotes.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.75),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            evacuee.needsNotes,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.amberText,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 16),
              AppCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Assistance received',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.text,
                      ),
                    ),
                    const SizedBox(height: 12),
                    StreamBuilder<List<AssistanceRecord>>(
                      stream: _assistanceStream,
                      builder: (context, asSnap) {
                        final received = (asSnap.data ?? const [])
                            .where((a) => a.evacueeId == evacuee.id)
                            .toList();
                        if (received.isEmpty) {
                          return const Text(
                            'No assistance distributions recorded for this evacuee yet.',
                            style: TextStyle(
                                fontSize: 13, color: AppColors.muted),
                          );
                        }
                        return Column(
                          children: [
                            for (final a in received)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 28,
                                      height: 28,
                                      decoration: const BoxDecoration(
                                        color: AppColors.tealSoft,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.check,
                                        size: 16,
                                        color: AppColors.teal,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            '${a.item} (${a.quantity})',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w600,
                                              fontSize: 14,
                                              color: AppColors.text,
                                            ),
                                          ),
                                          Text(
                                            '${a.category} • ${DateFormat('MMM d • h:mm a').format(a.dateTime)}',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: AppColors.subtle,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 14),
                    OutlinedButton.icon(
                      onPressed: () => showRecordAssistanceDialog(
                        context,
                        initialEvacuee: evacuee,
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textSecondary,
                        side: const BorderSide(color: AppColors.border),
                        minimumSize: const Size.fromHeight(44),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.add, size: 17),
                      label: const Text('Add assistance'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.text,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.info_outline,
                            size: 16, color: AppColors.tealAccent),
                        SizedBox(width: 8),
                        Text(
                          'Record integrity',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Profile completeness',
                          style: TextStyle(
                            color: AppColors.subtle,
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          '$completeness%',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: completeness / 100.0,
                        minHeight: 6,
                        color: AppColors.tealAccent,
                        backgroundColor: Colors.white.withValues(alpha: 0.14),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _InfoGridRow extends StatelessWidget {
  final String leftLabel;
  final String leftValue;
  final String rightLabel;
  final String rightValue;

  const _InfoGridRow({
    required this.leftLabel,
    required this.leftValue,
    required this.rightLabel,
    required this.rightValue,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                leftLabel,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AppColors.subtle,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                leftValue,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.text,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                rightLabel,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AppColors.subtle,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                rightValue,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.text,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TimelineEntry extends StatelessWidget {
  final Color color;
  final String title;
  final String subtitle;
  final bool showLine;

  const _TimelineEntry({
    required this.color,
    required this.title,
    required this.subtitle,
    required this.showLine,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 10,
              height: 10,
              margin: const EdgeInsets.only(top: 4),
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            if (showLine)
              Container(
                width: 1.5,
                height: 32,
                color: AppColors.border,
              ),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: showLine ? 12 : 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.subtle,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
