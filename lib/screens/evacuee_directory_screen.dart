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

class EvacueeDirectoryScreen extends StatefulWidget {
  final void Function(int tabIndex) onNavigate;

  const EvacueeDirectoryScreen({super.key, required this.onNavigate});

  @override
  State<EvacueeDirectoryScreen> createState() => _EvacueeDirectoryScreenState();
}

class _EvacueeDirectoryScreenState extends State<EvacueeDirectoryScreen> {
  final _searchCtrl = TextEditingController();
  late final Stream<List<EvacuationCenter>> _centers;
  late final Stream<List<Evacuee>> _evacuees;

  String _query = '';
  String? _selectedCenterId;
  String? _selectedStatus;
  bool _showFilters = false;

  @override
  void initState() {
    super.initState();
    final fs = context.read<FirestoreService>();
    _centers = fs.activeCenters();
    _evacuees = fs.evacuees();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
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
                    'Could not load directory.\n${centerSnap.error ?? evSnap.error}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.danger),
                  ),
                ),
              );
            }
            if (!centerSnap.hasData || !evSnap.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final centers = centerSnap.data!;
            final all = evSnap.data!;
            final activeTotal = all.where((e) => e.isActive).length;

            final q = _query.trim().toLowerCase();
            final filtered = all.where((e) {
              if (_selectedCenterId != null &&
                  e.currentCenterId != _selectedCenterId) {
                return false;
              }
              if (_selectedStatus != null && e.status != _selectedStatus) {
                return false;
              }
              if (q.isEmpty) return true;
              return e.fullName.toLowerCase().contains(q) ||
                  e.evacueeCode.toLowerCase().contains(q) ||
                  e.currentCenterName.toLowerCase().contains(q) ||
                  e.householdName.toLowerCase().contains(q) ||
                  e.homeBarangay.toLowerCase().contains(q);
            }).toList();

            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
              children: [
                const Text(
                  'PEOPLE & HOUSEHOLDS',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.teal,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Evacuee directory',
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
                  'Search current records, confirm family connections, and open a complete history for any registered evacuee.',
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
                const SizedBox(height: 18),
                AppCard(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                        controller: _searchCtrl,
                        onChanged: (v) => setState(() => _query = v),
                        decoration: InputDecoration(
                          hintText: 'Search by name, Evacuee ID, or center...',
                          prefixIcon: const Icon(
                            Icons.search,
                            size: 20,
                            color: AppColors.subtle,
                          ),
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
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String?>(
                        initialValue: _selectedCenterId,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          contentPadding: EdgeInsets.symmetric(
                              horizontal: 14, vertical: 12),
                        ),
                        items: [
                          const DropdownMenuItem<String?>(
                            value: null,
                            child: Text('All evacuation centers'),
                          ),
                          for (final c in centers)
                            DropdownMenuItem<String?>(
                              value: c.id,
                              child: Text(
                                c.centerName,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                        ],
                        onChanged: (v) => setState(() => _selectedCenterId = v),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () =>
                            setState(() => _showFilters = !_showFilters),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: _selectedStatus != null
                              ? AppColors.teal
                              : AppColors.textSecondary,
                          side: BorderSide(
                            color: _selectedStatus != null
                                ? AppColors.teal
                                : AppColors.border,
                          ),
                          minimumSize: const Size.fromHeight(44),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: const Icon(Icons.filter_list, size: 18),
                        label: Text(
                          _selectedStatus == null
                              ? 'Filters'
                              : 'Filters (${AppConstants.statusLabel(_selectedStatus!)})',
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                      ),
                      if (_showFilters) ...[
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _StatusFilterChip(
                              label: 'All statuses',
                              selected: _selectedStatus == null,
                              onTap: () =>
                                  setState(() => _selectedStatus = null),
                            ),
                            for (final st in AppConstants.allStatuses)
                              _StatusFilterChip(
                                label: AppConstants.statusLabel(st),
                                selected: _selectedStatus == st,
                                onTap: () => setState(() => _selectedStatus =
                                    _selectedStatus == st ? null : st),
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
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
                            Row(
                              children: [
                                Text(
                                  '${filtered.length} ${filtered.length == 1 ? 'record' : 'records'}',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.text,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'shown from $activeTotal',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.subtle,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              'active evacuees',
                              style: TextStyle(
                                fontSize: 13,
                                color: AppColors.subtle,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (filtered.isEmpty)
                        const Padding(
                          padding: EdgeInsets.fromLTRB(20, 4, 20, 24),
                          child: Text(
                            'No matching evacuee records found.',
                            style: TextStyle(color: AppColors.muted),
                          ),
                        )
                      else
                        EvacueeTable(
                          evacuees: filtered,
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
            );
          },
        );
      },
    );
  }
}

class _StatusFilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _StatusFilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: AppColors.tealSoft,
      labelStyle: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: selected ? AppColors.teal : AppColors.textSecondary,
      ),
      side: BorderSide(
        color: selected ? AppColors.teal : AppColors.border,
      ),
      backgroundColor: AppColors.bg,
      showCheckmark: false,
    );
  }
}
