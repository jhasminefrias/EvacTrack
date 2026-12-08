import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/constants.dart';
import '../core/theme.dart';
import '../models/evacuation_center.dart';
import '../models/evacuee.dart';
import '../providers/auth_provider.dart';
import '../services/firestore_service.dart';
import '../widgets/app_card.dart';

class _DraftFamilyMember {
  final String firstName;
  final String lastName;
  final String sex;
  final String relationshipToHead;

  const _DraftFamilyMember({
    required this.firstName,
    required this.lastName,
    required this.sex,
    required this.relationshipToHead,
  });
}

class RegisterEvacueeScreen extends StatefulWidget {
  final void Function(int tabIndex) onNavigate;

  const RegisterEvacueeScreen({super.key, required this.onNavigate});

  @override
  State<RegisterEvacueeScreen> createState() => _RegisterEvacueeScreenState();
}

class _RegisterEvacueeScreenState extends State<RegisterEvacueeScreen> {
  final _step1Key = GlobalKey<FormState>();
  final _step2Key = GlobalKey<FormState>();

  late final Stream<List<EvacuationCenter>> _centersStream;
  late final Stream<List<Evacuee>> _evacueesStream;

  int _step = 0; // 0, 1, 2
  bool _saving = false;

  // Step 1 controllers
  final _firstName = TextEditingController();
  final _middleName = TextEditingController();
  final _lastName = TextEditingController();
  final _suffix = TextEditingController();
  final _dobCtrl = TextEditingController();
  DateTime? _birthDate;
  String? _sex;
  final _contact = TextEditingController();
  String? _homeBarangay;
  final _homeAddress = TextEditingController();

  // Step 2 controllers
  final _householdName = TextEditingController();
  String? _selectedHouseholdId;
  String? _relationshipToHead;
  String? _selectedCenterId;
  final _assignedArea = TextEditingController();
  final List<_DraftFamilyMember> _familyMembers = [];

  // Step 3 state
  final Set<String> _selectedNeeds = {};
  final _needsNotes = TextEditingController();

  @override
  void initState() {
    super.initState();
    final fs = context.read<FirestoreService>();
    _centersStream = fs.activeCenters();
    _evacueesStream = fs.evacuees();
  }

  @override
  void dispose() {
    _firstName.dispose();
    _middleName.dispose();
    _lastName.dispose();
    _suffix.dispose();
    _dobCtrl.dispose();
    _contact.dispose();
    _homeAddress.dispose();
    _householdName.dispose();
    _assignedArea.dispose();
    _needsNotes.dispose();
    super.dispose();
  }

  void _resetForm() {
    setState(() {
      _step = 0;
      _firstName.clear();
      _middleName.clear();
      _lastName.clear();
      _suffix.clear();
      _dobCtrl.clear();
      _birthDate = null;
      _sex = null;
      _contact.clear();
      _homeBarangay = null;
      _homeAddress.clear();
      _householdName.clear();
      _selectedHouseholdId = null;
      _relationshipToHead = null;
      _selectedCenterId = null;
      _assignedArea.clear();
      _familyMembers.clear();
      _selectedNeeds.clear();
      _needsNotes.clear();
    });
  }

  Future<void> _pickDob() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(now.year - 25, 1, 1),
      firstDate: DateTime(1900),
      lastDate: now,
    );
    if (picked != null) {
      setState(() {
        _birthDate = picked;
        _dobCtrl.text = DateFormat('dd/MM/yyyy').format(picked);
      });
    }
  }

  Future<void> _openAddFamilyDialog() async {
    final formKey = GlobalKey<FormState>();
    final fCtrl = TextEditingController();
    final lCtrl = TextEditingController(text: _lastName.text.trim());
    String? sex;
    String? relation = 'Child';

    final member = await showDialog<_DraftFamilyMember>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(
          'Add family member',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
        ),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: fCtrl,
                  decoration: const InputDecoration(labelText: 'First name *'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: lCtrl,
                  decoration: const InputDecoration(labelText: 'Last name *'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: sex,
                  decoration: const InputDecoration(labelText: 'Sex *'),
                  items: [
                    for (final s in AppConstants.sexOptions)
                      DropdownMenuItem(value: s, child: Text(s)),
                  ],
                  onChanged: (v) => sex = v,
                  validator: (v) => v == null ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: relation,
                  decoration:
                      const InputDecoration(labelText: 'Relationship to head *'),
                  items: [
                    for (final r in AppConstants.relationshipOptions)
                      DropdownMenuItem(value: r, child: Text(r)),
                  ],
                  onChanged: (v) => relation = v,
                  validator: (v) => v == null ? 'Required' : null,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (!formKey.currentState!.validate()) return;
              Navigator.of(ctx).pop(
                _DraftFamilyMember(
                  firstName: fCtrl.text.trim(),
                  lastName: lCtrl.text.trim(),
                  sex: sex!,
                  relationshipToHead: relation!,
                ),
              );
            },
            style: FilledButton.styleFrom(
              minimumSize: const Size(100, 42),
            ),
            child: const Text('Add'),
          ),
        ],
      ),
    );

    fCtrl.dispose();
    lCtrl.dispose();

    if (member != null && mounted) {
      setState(() => _familyMembers.add(member));
    }
  }

  void _toggleNeed(String need) {
    setState(() {
      if (need == AppConstants.needNone) {
        if (_selectedNeeds.contains(AppConstants.needNone)) {
          _selectedNeeds.remove(AppConstants.needNone);
        } else {
          _selectedNeeds
            ..clear()
            ..add(AppConstants.needNone);
        }
        return;
      }

      _selectedNeeds.remove(AppConstants.needNone);
      if (_selectedNeeds.contains(need)) {
        _selectedNeeds.remove(need);
      } else {
        _selectedNeeds.add(need);
      }
    });
  }

  Future<void> _save(List<EvacuationCenter> centers) async {
    final center = centers.firstWhere(
      (c) => c.id == _selectedCenterId,
      orElse: () => centers.first,
    );
    final auth = context.read<AuthProvider>();
    final fs = context.read<FirestoreService>();

    final cleanNeeds = _selectedNeeds
        .where((n) => n != AppConstants.needNone)
        .toList(growable: false);
    final hasPriority =
        cleanNeeds.any(AppConstants.priorityNeeds.contains);

    final householdText = _householdName.text.trim();
    final hhId = _selectedHouseholdId ??
        'hh-${householdText.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-')}';

    final primary = Evacuee(
      id: '',
      evacueeCode: '',
      firstName: _firstName.text.trim(),
      middleName: _middleName.text.trim(),
      lastName: _lastName.text.trim(),
      suffix: _suffix.text.trim(),
      birthDate: _birthDate,
      sex: _sex ?? '',
      contactNumber: _contact.text.trim(),
      homeBarangay: _homeBarangay ?? '',
      homeAddress: _homeAddress.text.trim(),
      householdId: hhId,
      householdName: householdText,
      relationshipToHead: _relationshipToHead ?? '',
      currentCenterId: center.id,
      currentCenterName: center.centerName,
      assignedArea: _assignedArea.text.trim(),
      needs: cleanNeeds,
      needsNotes: _needsNotes.text.trim(),
      status: hasPriority
          ? AppConstants.statusNeedsAssistance
          : AppConstants.statusRegistered,
      registeredBy: auth.profile?.uid ?? '',
      registeredByName: auth.profile?.displayName ?? 'Staff',
      arrivalAt: DateTime.now(),
    );

    final companions = _familyMembers
        .map(
          (m) => Evacuee(
            id: '',
            evacueeCode: '',
            firstName: m.firstName,
            lastName: m.lastName,
            sex: m.sex,
            homeBarangay: _homeBarangay ?? '',
            homeAddress: _homeAddress.text.trim(),
            householdId: hhId,
            householdName: householdText,
            relationshipToHead: m.relationshipToHead,
            currentCenterId: center.id,
            currentCenterName: center.centerName,
            assignedArea: _assignedArea.text.trim(),
            status: AppConstants.statusRegistered,
          ),
        )
        .toList();

    setState(() => _saving = true);
    try {
      final saved = await fs.registerEvacueeWithFamily(
        primary: primary,
        familyMembers: companions,
      );
      if (!mounted) return;
      final extra =
          companions.isEmpty ? '' : ' + ${companions.length} family member(s)';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              'Registered ${saved.fullName} (${saved.evacueeCode})$extra.'),
        ),
      );
      _resetForm();
      widget.onNavigate(1);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save registration: $e')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  List<Evacuee> _findDuplicates(List<Evacuee> all) {
    final fn = _firstName.text.trim().toLowerCase();
    final ln = _lastName.text.trim().toLowerCase();
    if (fn.isEmpty || ln.isEmpty) return const [];
    return all
        .where((e) =>
            e.firstName.trim().toLowerCase() == fn &&
            e.lastName.trim().toLowerCase() == ln)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<EvacuationCenter>>(
      stream: _centersStream,
      builder: (context, centerSnap) {
        return StreamBuilder<List<Evacuee>>(
          stream: _evacueesStream,
          builder: (context, evSnap) {
            if (!centerSnap.hasData || !evSnap.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final centers = centerSnap.data!;
            final allEvacuees = evSnap.data!;
            final duplicates = _findDuplicates(allEvacuees);

            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
              children: [
                const Text(
                  'NEW INTAKE',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.teal,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Register an evacuee',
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
                  'Create an accurate individual record and connect it to a household before adding the evacuee to the center headcount.',
                  style: TextStyle(
                    color: AppColors.muted,
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 18),
                _StepProgressCard(currentStep: _step),
                const SizedBox(height: 18),
                if (duplicates.isNotEmpty) ...[
                  _DuplicateWarningBanner(matches: duplicates),
                  const SizedBox(height: 18),
                ],
                if (_step == 0)
                  _buildStep1()
                else if (_step == 1)
                  _buildStep2(centers, allEvacuees)
                else
                  _buildStep3(centers),
                const SizedBox(height: 18),
                _IntakeChecklistCard(currentStep: _step),
                const SizedBox(height: 14),
                const _AvoidDuplicatesCard(),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildStep1() {
    return AppCard(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _step1Key,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Personal information',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              "Enter the evacuee's details as shown on a valid ID, when available.",
              style: TextStyle(color: AppColors.muted, fontSize: 13),
            ),
            const SizedBox(height: 18),
            const _FieldLabel('First name', required: true),
            TextFormField(
              controller: _firstName,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(hintText: 'e.g. Maria'),
              onChanged: (_) => setState(() {}),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'First name is required'
                  : null,
            ),
            const SizedBox(height: 14),
            const _FieldLabel('Middle name'),
            TextFormField(
              controller: _middleName,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(hintText: 'Optional'),
            ),
            const SizedBox(height: 14),
            const _FieldLabel('Last name', required: true),
            TextFormField(
              controller: _lastName,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(hintText: 'e.g. Santos'),
              onChanged: (_) => setState(() {}),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Last name is required'
                  : null,
            ),
            const SizedBox(height: 14),
            const _FieldLabel('Suffix'),
            TextFormField(
              controller: _suffix,
              decoration: const InputDecoration(hintText: 'e.g. Jr., III'),
            ),
            const SizedBox(height: 14),
            const _FieldLabel('Date of birth', required: true),
            TextFormField(
              controller: _dobCtrl,
              readOnly: true,
              onTap: _pickDob,
              decoration: const InputDecoration(
                hintText: 'dd/mm/yyyy',
                suffixIcon: Icon(
                  Icons.calendar_today_outlined,
                  size: 18,
                  color: AppColors.textSecondary,
                ),
              ),
              validator: (_) =>
                  _birthDate == null ? 'Date of birth is required' : null,
            ),
            const SizedBox(height: 14),
            const _FieldLabel('Sex', required: true),
            DropdownButtonFormField<String>(
              initialValue: _sex,
              decoration: const InputDecoration(hintText: 'Select sex'),
              items: [
                for (final s in AppConstants.sexOptions)
                  DropdownMenuItem(value: s, child: Text(s)),
              ],
              onChanged: (v) => setState(() => _sex = v),
              validator: (v) => v == null ? 'Sex is required' : null,
            ),
            const SizedBox(height: 14),
            const _FieldLabel('Contact number'),
            TextFormField(
              controller: _contact,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(hintText: '09XX XXX XXXX'),
            ),
            const SizedBox(height: 14),
            const _FieldLabel('Home barangay', required: true),
            DropdownButtonFormField<String>(
              initialValue: _homeBarangay,
              isExpanded: true,
              decoration: const InputDecoration(hintText: 'Select barangay'),
              items: [
                for (final b in AppConstants.valenciaBarangays)
                  DropdownMenuItem(value: b, child: Text(b)),
              ],
              onChanged: (v) => setState(() => _homeBarangay = v),
              validator: (v) => v == null ? 'Home barangay is required' : null,
            ),
            const SizedBox(height: 14),
            const _FieldLabel('Home address'),
            TextFormField(
              controller: _homeAddress,
              decoration:
                  const InputDecoration(hintText: 'Purok, street, or sitio'),
            ),
            const SizedBox(height: 22),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                OutlinedButton(
                  onPressed: () {
                    _resetForm();
                    widget.onNavigate(0);
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.textSecondary,
                    side: const BorderSide(color: AppColors.border),
                    minimumSize: const Size(100, 44),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Cancel'),
                ),
                FilledButton.icon(
                  onPressed: () {
                    if (!_step1Key.currentState!.validate()) return;
                    setState(() => _step = 1);
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.teal,
                    minimumSize: const Size(138, 44),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.arrow_forward, size: 17),
                  iconAlignment: IconAlignment.end,
                  label: const Text('Continue'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep2(
      List<EvacuationCenter> centers, List<Evacuee> allEvacuees) {
    final existingHouseholds = <String, String>{};
    for (final e in allEvacuees) {
      if (e.householdId.isNotEmpty && e.householdName.isNotEmpty) {
        existingHouseholds[e.householdId] = e.householdName;
      }
    }

    return AppCard(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _step2Key,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Household and current stay',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Connect this person to family members and their assigned center.',
              style: TextStyle(color: AppColors.muted, fontSize: 13),
            ),
            const SizedBox(height: 18),
            const _FieldLabel('Household name', required: true),
            TextFormField(
              controller: _householdName,
              textCapitalization: TextCapitalization.words,
              decoration:
                  const InputDecoration(hintText: 'e.g. Santos Household'),
              onChanged: (_) => _selectedHouseholdId = null,
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Household name is required'
                  : null,
            ),
            if (existingHouseholds.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final entry in existingHouseholds.entries.take(4))
                    ActionChip(
                      label: Text(
                        entry.value,
                        style: const TextStyle(fontSize: 11),
                      ),
                      backgroundColor: AppColors.bg,
                      side: const BorderSide(color: AppColors.border),
                      onPressed: () {
                        setState(() {
                          _selectedHouseholdId = entry.key;
                          _householdName.text = entry.value;
                        });
                      },
                    ),
                ],
              ),
            ],
            const SizedBox(height: 14),
            const _FieldLabel('Relationship to head', required: true),
            DropdownButtonFormField<String>(
              initialValue: _relationshipToHead,
              decoration: const InputDecoration(hintText: 'e.g. Spouse'),
              items: [
                for (final r in AppConstants.relationshipOptions)
                  DropdownMenuItem(value: r, child: Text(r)),
              ],
              onChanged: (v) => setState(() => _relationshipToHead = v),
              validator: (v) =>
                  v == null ? 'Relationship to head is required' : null,
            ),
            const SizedBox(height: 14),
            const _FieldLabel('Evacuation center', required: true),
            DropdownButtonFormField<String>(
              initialValue: _selectedCenterId,
              isExpanded: true,
              decoration:
                  const InputDecoration(hintText: 'Valencia City Gymnasium'),
              items: [
                for (final c in centers)
                  DropdownMenuItem(
                    value: c.id,
                    child: Text(c.centerName, overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: (v) => setState(() => _selectedCenterId = v),
              validator: (v) =>
                  v == null ? 'Evacuation center is required' : null,
            ),
            const SizedBox(height: 14),
            const _FieldLabel('Assigned area'),
            TextFormField(
              controller: _assignedArea,
              decoration: const InputDecoration(hintText: 'e.g. Section B'),
            ),
            const SizedBox(height: 18),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.bg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: AppColors.inputBorder,
                  width: 1.2,
                ),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.groups_outlined,
                    size: 26,
                    color: AppColors.subtle,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Add accompanying family members',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Members can also be linked from an existing household.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.subtle,
                    ),
                  ),
                  if (_familyMembers.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    for (var i = 0; i < _familyMembers.length; i++)
                      Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${_familyMembers[i].firstName} ${_familyMembers[i].lastName} • ${_familyMembers[i].relationshipToHead}',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close, size: 16),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              onPressed: () =>
                                  setState(() => _familyMembers.removeAt(i)),
                            ),
                          ],
                        ),
                      ),
                  ],
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: _openAddFamilyDialog,
                    style: OutlinedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.textSecondary,
                      side: const BorderSide(color: AppColors.border),
                      minimumSize: const Size(180, 42),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.add, size: 17),
                    label: const Text('Add family member'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                OutlinedButton(
                  onPressed: () => setState(() => _step = 0),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.textSecondary,
                    side: const BorderSide(color: AppColors.border),
                    minimumSize: const Size(92, 44),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Back'),
                ),
                FilledButton.icon(
                  onPressed: () {
                    if (!_step2Key.currentState!.validate()) return;
                    setState(() => _step = 2);
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.teal,
                    minimumSize: const Size(138, 44),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.arrow_forward, size: 17),
                  iconAlignment: IconAlignment.end,
                  label: const Text('Continue'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep3(List<EvacuationCenter> centers) {
    return AppCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Special needs and confirmation',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Flag assistance needs so center staff can respond promptly.',
            style: TextStyle(color: AppColors.muted, fontSize: 13),
          ),
          const SizedBox(height: 16),
          for (final need in AppConstants.allNeeds)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: InkWell(
                onTap: () => _toggleNeed(need),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                  decoration: BoxDecoration(
                    color: _selectedNeeds.contains(need)
                        ? AppColors.tealSoft
                        : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _selectedNeeds.contains(need)
                          ? AppColors.tealAccent
                          : AppColors.border,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _selectedNeeds.contains(need)
                            ? Icons.check_box
                            : Icons.check_box_outline_blank,
                        size: 20,
                        color: _selectedNeeds.contains(need)
                            ? AppColors.teal
                            : AppColors.subtle,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          need,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: AppColors.text,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(height: 8),
          const _FieldLabel('Needs notes'),
          TextFormField(
            controller: _needsNotes,
            maxLines: 3,
            decoration: const InputDecoration(
              hintText:
                  'Add medication, mobility, dietary, or other assistance details...',
            ),
          ),
          const SizedBox(height: 22),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              OutlinedButton(
                onPressed: _saving ? null : () => setState(() => _step = 1),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.textSecondary,
                  side: const BorderSide(color: AppColors.border),
                  minimumSize: const Size(92, 44),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Back'),
              ),
              FilledButton.icon(
                onPressed:
                    _saving || centers.isEmpty ? null : () => _save(centers),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.teal,
                  minimumSize: const Size(175, 44),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: _saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.check, size: 18),
                label: Text(_saving ? 'Saving...' : 'Save registration'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  final bool required;

  const _FieldLabel(this.text, {this.required = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: RichText(
        text: TextSpan(
          text: text,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
          children: required
              ? const [
                  TextSpan(
                    text: ' *',
                    style: TextStyle(color: AppColors.danger),
                  ),
                ]
              : const [],
        ),
      ),
    );
  }
}

class _StepProgressCard extends StatelessWidget {
  final int currentStep;

  const _StepProgressCard({required this.currentStep});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          _stepCircle(0),
          Expanded(
            child: Container(
              height: 2,
              margin: const EdgeInsets.symmetric(horizontal: 10),
              color: currentStep >= 1 ? AppColors.tealAccent : AppColors.divider,
            ),
          ),
          _stepCircle(1),
          Expanded(
            child: Container(
              height: 2,
              margin: const EdgeInsets.symmetric(horizontal: 10),
              color: currentStep >= 2 ? AppColors.tealAccent : AppColors.divider,
            ),
          ),
          _stepCircle(2),
        ],
      ),
    );
  }

  Widget _stepCircle(int stepIndex) {
    final completed = currentStep > stepIndex;
    final active = currentStep == stepIndex;
    return Container(
      width: 32,
      height: 32,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: completed || active ? AppColors.teal : AppColors.divider,
        shape: BoxShape.circle,
      ),
      child: completed
          ? const Icon(Icons.check, size: 17, color: Colors.white)
          : Text(
              '${stepIndex + 1}',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: active ? Colors.white : AppColors.subtle,
              ),
            ),
    );
  }
}

class _DuplicateWarningBanner extends StatelessWidget {
  final List<Evacuee> matches;

  const _DuplicateWarningBanner({required this.matches});

  @override
  Widget build(BuildContext context) {
    final m = matches.first;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.amberSoft,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.amber.withValues(alpha: 0.4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            size: 20,
            color: AppColors.amberText,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Possible duplicate record',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    color: AppColors.amberText,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${m.fullName} (${m.evacueeCode}) is already recorded at ${m.currentCenterName}. Please verify before saving a duplicate.',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.amberText,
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

class _IntakeChecklistCard extends StatelessWidget {
  final int currentStep;

  const _IntakeChecklistCard({required this.currentStep});

  @override
  Widget build(BuildContext context) {
    final items = [
      (label: 'Confirm identity details', done: currentStep >= 0),
      (label: 'Connect household members', done: currentStep >= 1),
      (label: 'Assign center and area', done: currentStep >= 2),
      (label: 'Flag priority assistance', done: false),
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.text,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.teal.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.assignment_outlined,
              size: 18,
              color: AppColors.tealAccent,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Intake checklist',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < items.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Container(
                    width: 20,
                    height: 20,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: items[i].done
                          ? AppColors.tealAccent
                          : Colors.white.withValues(alpha: 0.14),
                      shape: BoxShape.circle,
                    ),
                    child: items[i].done
                        ? const Icon(Icons.check,
                            size: 13, color: Colors.white)
                        : Text(
                            '${i + 1}',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.subtle,
                            ),
                          ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    items[i].label,
                    style: TextStyle(
                      fontSize: 13,
                      color: items[i].done ? Colors.white : AppColors.subtle,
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

class _AvoidDuplicatesCard extends StatelessWidget {
  const _AvoidDuplicatesCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.blueSoft,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.blue.withValues(alpha: 0.18)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, size: 18, color: AppColors.blueText),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Avoid duplicate records',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    color: AppColors.blueText,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Search the directory first if the person may have registered at another evacuation center.',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.blueText,
                    height: 1.4,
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
