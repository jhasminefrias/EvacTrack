import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/constants.dart';
import '../core/theme.dart';
import '../models/assistance_record.dart';
import '../models/evacuee.dart';
import '../providers/auth_provider.dart';
import '../services/firestore_service.dart';
import '../widgets/app_card.dart';

Future<void> showRecordAssistanceDialog(
  BuildContext context, {
  Evacuee? initialEvacuee,
}) async {
  final fs = context.read<FirestoreService>();
  final auth = context.read<AuthProvider>();

  final allEvacuees = await fs.evacuees().first;
  final activeEvacuees = allEvacuees.where((e) => e.isActive).toList();

  if (!context.mounted) return;
  if (activeEvacuees.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Register an evacuee before recording assistance.'),
      ),
    );
    return;
  }

  Evacuee selectedEvacuee = initialEvacuee ?? activeEvacuees.first;
  String category = AppConstants.assistanceCategories.first;
  final itemCtrl = TextEditingController();
  final qtyCtrl = TextEditingController(text: '1');
  final formKey = GlobalKey<FormState>();
  var saving = false;

  await showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setDialogState) {
        return AlertDialog(
          title: const Text(
            'Record assistance',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
          ),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: selectedEvacuee.id,
                    isExpanded: true,
                    decoration:
                        const InputDecoration(labelText: 'Recipient *'),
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
                            });
                          },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: category,
                    decoration:
                        const InputDecoration(labelText: 'Category *'),
                    items: [
                      for (final c in AppConstants.assistanceCategories)
                        DropdownMenuItem(value: c, child: Text(c)),
                    ],
                    onChanged: (v) {
                      if (v != null) setDialogState(() => category = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: itemCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Item / resource *',
                      hintText: 'e.g. Family food pack, Hygiene kit',
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: qtyCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Quantity *',
                      hintText: 'e.g. 1 pack, 2 kits, 6 bottles',
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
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
              onPressed: saving
                  ? null
                  : () async {
                      if (!formKey.currentState!.validate()) return;
                      setDialogState(() => saving = true);
                      try {
                        await fs.recordAssistance(
                          evacuee: selectedEvacuee,
                          category: category,
                          item: itemCtrl.text,
                          quantity: qtyCtrl.text,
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
                              'Recorded ${itemCtrl.text.trim()} for ${selectedEvacuee.fullName}.',
                            ),
                          ),
                        );
                      } catch (e) {
                        setDialogState(() => saving = false);
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Failed to save: $e')),
                        );
                      }
                    },
              style: FilledButton.styleFrom(minimumSize: const Size(125, 42)),
              child: Text(saving ? 'Saving...' : 'Save'),
            ),
          ],
        );
      },
    ),
  );

  itemCtrl.dispose();
  qtyCtrl.dispose();
}

class AssistanceScreen extends StatefulWidget {
  const AssistanceScreen({super.key});

  @override
  State<AssistanceScreen> createState() => _AssistanceScreenState();
}

class _AssistanceScreenState extends State<AssistanceScreen> {
  final _searchCtrl = TextEditingController();
  late final Stream<List<AssistanceRecord>> _assistanceStream;

  String _query = '';
  String? _selectedCategory;
  bool _showFilters = false;

  @override
  void initState() {
    super.initState();
    _assistanceStream = context.read<FirestoreService>().assistanceRecords();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  static ({Color bg, Color fg, Color border}) _categoryStyle(String cat) {
    switch (cat) {
      case 'Food':
        return (
          bg: AppColors.amberSoft,
          fg: AppColors.amberText,
          border: AppColors.amber.withValues(alpha: 0.25),
        );
      case 'Hygiene':
        return (
          bg: AppColors.blueSoft,
          fg: AppColors.blueText,
          border: AppColors.blue.withValues(alpha: 0.2),
        );
      case 'Shelter':
        return (
          bg: AppColors.tealSoft,
          fg: AppColors.teal,
          border: AppColors.tealAccent.withValues(alpha: 0.25),
        );
      case 'Medical':
        return (
          bg: AppColors.dangerSoft,
          fg: AppColors.danger,
          border: AppColors.danger.withValues(alpha: 0.2),
        );
      case 'Clothing':
        return (
          bg: AppColors.purpleSoft,
          fg: AppColors.purple,
          border: AppColors.purple.withValues(alpha: 0.2),
        );
      default:
        return (
          bg: AppColors.divider,
          fg: AppColors.textSecondary,
          border: AppColors.muted.withValues(alpha: 0.2),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<AssistanceRecord>>(
      stream: _assistanceStream,
      builder: (context, snap) {
        if (snap.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'Could not load assistance records.\n${snap.error}',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.danger),
              ),
            ),
          );
        }
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final all = snap.data!;
        final now = DateTime.now();
        final todayStart = DateTime(now.year, now.month, now.day);
        final hourAgo = now.subtract(const Duration(hours: 1));

        final todayCount =
            all.where((a) => a.dateTime.isAfter(todayStart)).length;
        final hourCount = all.where((a) => a.dateTime.isAfter(hourAgo)).length;
        final recipientsCount = all.map((a) => a.evacueeId).toSet().length;
        final householdsCount = all
            .map((a) => a.householdId)
            .where((id) => id.isNotEmpty)
            .toSet()
            .length;

        final q = _query.trim().toLowerCase();
        final filtered = all.where((a) {
          if (_selectedCategory != null && a.category != _selectedCategory) {
            return false;
          }
          if (q.isEmpty) return true;
          return a.evacueeName.toLowerCase().contains(q) ||
              a.assistanceCode.toLowerCase().contains(q) ||
              a.item.toLowerCase().contains(q) ||
              a.centerName.toLowerCase().contains(q);
        }).toList();

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          children: [
            const Text(
              'RESOURCE DISTRIBUTION',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.teal,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Assistance',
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
              'Record and review resources provided to evacuees, with each distribution linked to the recipient, center, date, and responsible personnel.',
              style: TextStyle(
                color: AppColors.muted,
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () => showRecordAssistanceDialog(context),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.teal,
                minimumSize: const Size.fromHeight(44),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.add, size: 20),
              label: const Text(
                'Record assistance',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: _AssistStatTile(
                    icon: Icons.assignment_outlined,
                    iconColor: AppColors.teal,
                    iconBg: AppColors.tealSoft,
                    pill: '+$hourCount this hour',
                    pillFg: AppColors.teal,
                    pillBg: AppColors.tealSoft,
                    pillBorder: AppColors.tealAccent.withValues(alpha: 0.2),
                    value: '$todayCount',
                    label: 'Distributions today',
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: _AssistStatTile(
                    icon: Icons.groups_outlined,
                    iconColor: AppColors.blueText,
                    iconBg: AppColors.blueSoft,
                    pill:
                        '$householdsCount ${householdsCount == 1 ? 'household' : 'households'}',
                    pillFg: AppColors.blueText,
                    pillBg: AppColors.blueSoft,
                    pillBorder: AppColors.blue.withValues(alpha: 0.2),
                    value: '$recipientsCount',
                    label: 'Recipients assisted',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _AssistStatTile(
                    icon: Icons.favorite_border,
                    iconColor: AppColors.amberText,
                    iconBg: AppColors.amberSoft,
                    pill: 'All available',
                    pillFg: AppColors.amberText,
                    pillBg: AppColors.amberSoft,
                    pillBorder: AppColors.amber.withValues(alpha: 0.25),
                    value: '${AppConstants.assistanceCategories.length}',
                    label: 'Resource categories',
                  ),
                ),
                const SizedBox(width: 14),
                const Expanded(child: SizedBox()),
              ],
            ),
            const SizedBox(height: 18),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Assistance records',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.text,
                          ),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'Resource distributions recorded across evacuation centers',
                          style:
                              TextStyle(fontSize: 13, color: AppColors.muted),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _searchCtrl,
                                onChanged: (v) => setState(() => _query = v),
                                decoration: InputDecoration(
                                  hintText: 'Search recipient...',
                                  prefixIcon: const Icon(Icons.search,
                                      size: 20, color: AppColors.subtle),
                                  suffixIcon: _query.isEmpty
                                      ? null
                                      : IconButton(
                                          icon: const Icon(Icons.close,
                                              size: 18),
                                          onPressed: () {
                                            _searchCtrl.clear();
                                            setState(() => _query = '');
                                          },
                                        ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            OutlinedButton.icon(
                              onPressed: () =>
                                  setState(() => _showFilters = !_showFilters),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: _selectedCategory != null
                                    ? AppColors.teal
                                    : AppColors.textSecondary,
                                side: BorderSide(
                                  color: _selectedCategory != null
                                      ? AppColors.teal
                                      : AppColors.border,
                                ),
                                minimumSize: const Size(96, 48),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              icon: const Icon(Icons.filter_list, size: 17),
                              label: const Text('Filter'),
                            ),
                          ],
                        ),
                        if (_showFilters) ...[
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              ChoiceChip(
                                label: const Text('All'),
                                selected: _selectedCategory == null,
                                onSelected: (_) =>
                                    setState(() => _selectedCategory = null),
                                selectedColor: AppColors.tealSoft,
                                showCheckmark: false,
                              ),
                              for (final cat
                                  in AppConstants.assistanceCategories)
                                ChoiceChip(
                                  label: Text(cat),
                                  selected: _selectedCategory == cat,
                                  onSelected: (_) => setState(() =>
                                      _selectedCategory =
                                          _selectedCategory == cat
                                              ? null
                                              : cat),
                                  selectedColor: AppColors.tealSoft,
                                  showCheckmark: false,
                                ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  const Divider(height: 1, color: AppColors.divider),
                  if (filtered.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(20),
                      child: Text(
                        'No assistance records match your search.',
                        style: TextStyle(color: AppColors.muted),
                      ),
                    )
                  else
                    for (var i = 0; i < filtered.length; i++) ...[
                      _AssistanceRecordTile(
                        record: filtered[i],
                        style: _categoryStyle(filtered[i].category),
                      ),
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
  }
}

class _AssistStatTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String pill;
  final Color pillFg;
  final Color pillBg;
  final Color pillBorder;
  final String value;
  final String label;

  const _AssistStatTile({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.pill,
    required this.pillFg,
    required this.pillBg,
    required this.pillBorder,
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
              const SizedBox(width: 6),
              Flexible(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: pillBg,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: pillBorder),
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

class _AssistanceRecordTile extends StatelessWidget {
  final AssistanceRecord record;
  final ({Color bg, Color fg, Color border}) style;

  const _AssistanceRecordTile({
    required this.record,
    required this.style,
  });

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
                      '${record.assistanceCode} · ${DateFormat('MMM d, yyyy').format(record.dateTime)}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.subtle,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: style.bg,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: style.border),
                ),
                child: Text(
                  record.category,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: style.fg,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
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
                        record.item,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: AppColors.text,
                        ),
                      ),
                    ),
                    Text(
                      record.quantity,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        color: AppColors.text,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  record.centerName,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.muted,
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
