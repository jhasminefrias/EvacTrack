import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../models/evacuation_center.dart';
import '../models/evacuee.dart';
import '../models/transfer_record.dart';
import '../providers/auth_provider.dart';
import '../services/firestore_service.dart';
import '../widgets/app_card.dart';

Future<void> showRecordTransferDialog(
  BuildContext context, {
  Evacuee? initialEvacuee,
}) async {
  final fs = context.read<FirestoreService>();
  final auth = context.read<AuthProvider>();

  final centers = await fs.activeCenters().first;
  final allEvacuees = await fs.evacuees().first;
  final activeEvacuees = allEvacuees.where((e) => e.isActive).toList();

  if (!context.mounted) return;
  if (activeEvacuees.isEmpty || centers.length < 2) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
            'Need at least one active evacuee and two operating centers to record a transfer.'),
      ),
    );
    return;
  }

  Evacuee selectedEvacuee = initialEvacuee ?? activeEvacuees.first;
  EvacuationCenter? selectedToCenter = centers.firstWhere(
    (c) => c.id != selectedEvacuee.currentCenterId,
    orElse: () => centers.first,
  );
  final areaCtrl = TextEditingController();
  final notesCtrl = TextEditingController();
  final formKey = GlobalKey<FormState>();
  var saving = false;

  await showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setDialogState) {
        final destinations = centers
            .where((c) => c.id != selectedEvacuee.currentCenterId)
            .toList();
        if (selectedToCenter == null ||
            selectedToCenter!.id == selectedEvacuee.currentCenterId) {
          selectedToCenter =
              destinations.isNotEmpty ? destinations.first : null;
        }

        return AlertDialog(
          title: const Text(
            'Record transfer',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
          ),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: selectedEvacuee.id,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Evacuee *'),
                    items: [
                      for (final e in activeEvacuees)
                        DropdownMenuItem(
                          value: e.id,
                          child: Text(
                            '${e.fullName} (${e.evacueeCode})',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: initialEvacuee != null
                        ? null
                        : (id) {
                            if (id == null) return;
                            setDialogState(() {
                              selectedEvacuee = activeEvacuees
                                  .firstWhere((e) => e.id == id);
                              final nextDest = centers
                                  .where((c) =>
                                      c.id != selectedEvacuee.currentCenterId)
                                  .toList();
                              selectedToCenter =
                                  nextDest.isNotEmpty ? nextDest.first : null;
                            });
                          },
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.bg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'CURRENT CENTER',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: AppColors.subtle,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          selectedEvacuee.currentCenterName,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                            color: AppColors.text,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: selectedToCenter?.id,
                    isExpanded: true,
                    decoration:
                        const InputDecoration(labelText: 'Destination center *'),
                    items: [
                      for (final c in destinations)
                        DropdownMenuItem(
                          value: c.id,
                          child: Text(c.centerName,
                              overflow: TextOverflow.ellipsis),
                        ),
                    ],
                    onChanged: (id) {
                      if (id == null) return;
                      setDialogState(() {
                        selectedToCenter =
                            centers.firstWhere((c) => c.id == id);
                      });
                    },
                    validator: (v) =>
                        v == null ? 'Select a destination center' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: areaCtrl,
                    decoration: const InputDecoration(
                      labelText: 'New room / area (optional)',
                      hintText: 'e.g. Section A - Cot 12',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: notesCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Transfer notes (optional)',
                      hintText: 'Reason for transfer...',
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: saving ? null : () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: saving || selectedToCenter == null
                  ? null
                  : () async {
                      if (!formKey.currentState!.validate()) return;
                      setDialogState(() => saving = true);
                      try {
                        await fs.recordTransfer(
                          evacuee: selectedEvacuee,
                          toCenter: selectedToCenter!,
                          newAssignedArea: areaCtrl.text,
                          notes: notesCtrl.text,
                          recordedBy: auth.profile?.uid ?? '',
                          recordedByName:
                              auth.profile?.displayName ?? 'Staff',
                        );
                        if (!ctx.mounted) return;
                        Navigator.of(ctx).pop();
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Transferred ${selectedEvacuee.fullName} to ${selectedToCenter!.centerName}.',
                            ),
                          ),
                        );
                      } catch (e) {
                        setDialogState(() => saving = false);
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Transfer failed: $e')),
                        );
                      }
                    },
              style: FilledButton.styleFrom(minimumSize: const Size(125, 42)),
              child: Text(saving ? 'Saving...' : 'Confirm'),
            ),
          ],
        );
      },
    ),
  );

  areaCtrl.dispose();
  notesCtrl.dispose();
}

class TransfersScreen extends StatefulWidget {
  const TransfersScreen({super.key});

  @override
  State<TransfersScreen> createState() => _TransfersScreenState();
}

class _TransfersScreenState extends State<TransfersScreen> {
  final _searchCtrl = TextEditingController();
  late final Stream<List<TransferRecord>> _transfersStream;
  late final Stream<List<EvacuationCenter>> _centersStream;

  String _query = '';
  String? _centerFilterId;

  @override
  void initState() {
    super.initState();
    final fs = context.read<FirestoreService>();
    _transfersStream = fs.transfers();
    _centersStream = fs.activeCenters();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<TransferRecord>>(
      stream: _transfersStream,
      builder: (context, trSnap) {
        return StreamBuilder<List<EvacuationCenter>>(
          stream: _centersStream,
          builder: (context, centerSnap) {
            if (trSnap.hasError || centerSnap.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    'Could not load transfers.\n${trSnap.error ?? centerSnap.error}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.danger),
                  ),
                ),
              );
            }
            if (!trSnap.hasData || !centerSnap.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final all = trSnap.data!;
            final centers = centerSnap.data!;
            final todayStart = DateTime(
              DateTime.now().year,
              DateTime.now().month,
              DateTime.now().day,
            );
            final todayCount = all
                .where((t) => t.transferDateTime.isAfter(todayStart))
                .length;

            final q = _query.trim().toLowerCase();
            final filtered = all.where((t) {
              if (_centerFilterId != null &&
                  t.fromCenterId != _centerFilterId &&
                  t.toCenterId != _centerFilterId) {
                return false;
              }
              if (q.isEmpty) return true;
              return t.evacueeName.toLowerCase().contains(q) ||
                  t.evacueeCode.toLowerCase().contains(q) ||
                  t.fromCenterName.toLowerCase().contains(q) ||
                  t.toCenterName.toLowerCase().contains(q);
            }).toList();

            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
              children: [
                const Text(
                  'TRANSFERS & MOVEMENTS',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.teal,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Transfers',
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
                  'Record evacuee movements between centers while preserving an immutable stay history.',
                  style: TextStyle(
                    color: AppColors.muted,
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () => showRecordTransferDialog(context),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.teal,
                    minimumSize: const Size.fromHeight(44),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.swap_horiz, size: 20),
                  label: const Text(
                    'Record transfer',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: _SummaryBox(
                        icon: Icons.swap_horiz,
                        iconColor: AppColors.teal,
                        iconBg: AppColors.tealSoft,
                        pill: 'Append-only',
                        pillBg: AppColors.tealSoft,
                        pillFg: AppColors.teal,
                        value: '$todayCount',
                        label: 'Transfers today',
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _SummaryBox(
                        icon: Icons.history,
                        iconColor: AppColors.blueText,
                        iconBg: AppColors.blueSoft,
                        pill: '${centers.length} centers',
                        pillBg: AppColors.blueSoft,
                        pillFg: AppColors.blueText,
                        value: '${all.length}',
                        label: 'Total movements',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                AppCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Transfer history',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: AppColors.text,
                              ),
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              'Chronological log of inter-center relocations',
                              style: TextStyle(
                                  fontSize: 13, color: AppColors.muted),
                            ),
                            const SizedBox(height: 14),
                            TextField(
                              controller: _searchCtrl,
                              onChanged: (v) => setState(() => _query = v),
                              decoration: InputDecoration(
                                hintText: 'Search evacuee or center...',
                                prefixIcon: const Icon(Icons.search,
                                    size: 20, color: AppColors.subtle),
                                suffixIcon: _query.isEmpty
                                    ? null
                                    : IconButton(
                                        icon: const Icon(Icons.close, size: 18),
                                        onPressed: () {
                                          _searchCtrl.clear();
                                          setState(() => _query = '');
                                        },
                                      ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            DropdownButtonFormField<String?>(
                              initialValue: _centerFilterId,
                              isExpanded: true,
                              decoration: const InputDecoration(
                                contentPadding: EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 12),
                              ),
                              items: [
                                const DropdownMenuItem<String?>(
                                  value: null,
                                  child: Text('All centers'),
                                ),
                                for (final c in centers)
                                  DropdownMenuItem<String?>(
                                    value: c.id,
                                    child: Text(c.centerName,
                                        overflow: TextOverflow.ellipsis),
                                  ),
                              ],
                              onChanged: (v) =>
                                  setState(() => _centerFilterId = v),
                            ),
                          ],
                        ),
                      ),
                      const Divider(height: 1, color: AppColors.divider),
                      if (filtered.isEmpty)
                        const Padding(
                          padding: EdgeInsets.all(20),
                          child: Text(
                            'No transfer records match your filters.',
                            style: TextStyle(color: AppColors.muted),
                          ),
                        )
                      else
                        for (var i = 0; i < filtered.length; i++) ...[
                          _TransferHistoryCard(record: filtered[i]),
                          if (i < filtered.length - 1)
                            const Divider(height: 1, color: AppColors.divider),
                        ],
                    ],
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _SummaryBox extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String pill;
  final Color pillBg;
  final Color pillFg;
  final String value;
  final String label;

  const _SummaryBox({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.pill,
    required this.pillBg,
    required this.pillFg,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 20, color: iconColor),
              ),
              Flexible(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: pillBg,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    pill,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: pillFg,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            value,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: AppColors.text,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.muted,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _TransferHistoryCard extends StatelessWidget {
  final TransferRecord record;

  const _TransferHistoryCard({required this.record});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: AppColors.tealSoft,
                child: Text(
                  record.initials,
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
                      record.evacueeName,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: AppColors.text,
                      ),
                    ),
                    Text(
                      '${record.evacueeCode} · ${DateFormat('MMM d, yyyy • h:mm a').format(record.transferDateTime)}',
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
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.bg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        record.fromCenterName,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.muted,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8),
                      child: Icon(Icons.arrow_forward,
                          size: 16, color: AppColors.teal),
                    ),
                    Expanded(
                      child: Text(
                        record.toCenterName,
                        textAlign: TextAlign.end,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.teal,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                if (record.notes.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    record.notes,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
                if (record.recordedByName.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Recorded by ${record.recordedByName}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.subtle,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
