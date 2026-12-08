import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/constants.dart';
import '../core/theme.dart';
import '../models/evacuation_center.dart';
import '../models/evacuee.dart';
import '../services/firestore_service.dart';
import '../widgets/app_card.dart';

class EditEvacueeScreen extends StatefulWidget {
  final Evacuee evacuee;

  const EditEvacueeScreen({super.key, required this.evacuee});

  @override
  State<EditEvacueeScreen> createState() => _EditEvacueeScreenState();
}

class _EditEvacueeScreenState extends State<EditEvacueeScreen> {
  final _formKey = GlobalKey<FormState>();
  late final Stream<List<EvacuationCenter>> _centersStream;

  late final TextEditingController _firstName;
  late final TextEditingController _middleName;
  late final TextEditingController _lastName;
  late final TextEditingController _suffix;
  late final TextEditingController _dobCtrl;
  late final TextEditingController _contact;
  late final TextEditingController _homeAddress;
  late final TextEditingController _householdName;
  late final TextEditingController _assignedArea;
  late final TextEditingController _needsNotes;

  DateTime? _birthDate;
  late String _sex;
  late String _homeBarangay;
  late String _relationshipToHead;
  late String _centerId;
  late String _status;
  late Set<String> _needs;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final e = widget.evacuee;
    _centersStream = context.read<FirestoreService>().activeCenters();
    _firstName = TextEditingController(text: e.firstName);
    _middleName = TextEditingController(text: e.middleName);
    _lastName = TextEditingController(text: e.lastName);
    _suffix = TextEditingController(text: e.suffix);
    _birthDate = e.birthDate;
    _dobCtrl = TextEditingController(
      text: e.birthDate == null
          ? ''
          : DateFormat('dd/MM/yyyy').format(e.birthDate!),
    );
    _sex = AppConstants.sexOptions.contains(e.sex)
        ? e.sex
        : AppConstants.sexOptions.first;
    _contact = TextEditingController(text: e.contactNumber);
    _homeBarangay = AppConstants.valenciaBarangays.contains(e.homeBarangay)
        ? e.homeBarangay
        : AppConstants.valenciaBarangays.first;
    _homeAddress = TextEditingController(text: e.homeAddress);
    _householdName = TextEditingController(text: e.householdName);
    _relationshipToHead =
        AppConstants.relationshipOptions.contains(e.relationshipToHead)
            ? e.relationshipToHead
            : AppConstants.relationshipOptions.first;
    _centerId = e.currentCenterId;
    _assignedArea = TextEditingController(text: e.assignedArea);
    _status = AppConstants.allStatuses.contains(e.status)
        ? e.status
        : AppConstants.statusRegistered;
    _needs = e.needs.toSet();
    _needsNotes = TextEditingController(text: e.needsNotes);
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

  void _toggleNeed(String need) {
    setState(() {
      if (need == AppConstants.needNone) {
        if (_needs.contains(AppConstants.needNone)) {
          _needs.remove(AppConstants.needNone);
        } else {
          _needs
            ..clear()
            ..add(AppConstants.needNone);
        }
        return;
      }
      _needs.remove(AppConstants.needNone);
      if (_needs.contains(need)) {
        _needs.remove(need);
      } else {
        _needs.add(need);
      }
    });
  }

  Future<void> _save(List<EvacuationCenter> centers) async {
    if (!_formKey.currentState!.validate()) return;
    final center = centers.firstWhere(
      (c) => c.id == _centerId,
      orElse: () => centers.first,
    );
    final e = widget.evacuee;
    final updated = Evacuee(
      id: e.id,
      evacueeCode: e.evacueeCode,
      firstName: _firstName.text.trim(),
      middleName: _middleName.text.trim(),
      lastName: _lastName.text.trim(),
      suffix: _suffix.text.trim(),
      birthDate: _birthDate,
      sex: _sex,
      contactNumber: _contact.text.trim(),
      homeBarangay: _homeBarangay,
      homeAddress: _homeAddress.text.trim(),
      householdId: e.householdId,
      householdName: _householdName.text.trim(),
      relationshipToHead: _relationshipToHead,
      currentCenterId: center.id,
      currentCenterName: center.centerName,
      assignedArea: _assignedArea.text.trim(),
      needs: _needs.where((n) => n != AppConstants.needNone).toList(),
      needsNotes: _needsNotes.text.trim(),
      status: _status,
      registeredBy: e.registeredBy,
      registeredByName: e.registeredByName,
      arrivalAt: e.arrivalAt,
      createdAt: e.createdAt,
      updatedAt: DateTime.now(),
    );

    setState(() => _saving = true);
    try {
      await context.read<FirestoreService>().updateEvacuee(updated);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Record updated.')),
      );
      Navigator.of(context).pop();
    } catch (err) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update: $err')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        foregroundColor: AppColors.text,
        elevation: 0,
        title: Text(
          'Edit ${widget.evacuee.evacueeCode}',
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17),
        ),
      ),
      body: StreamBuilder<List<EvacuationCenter>>(
        stream: _centersStream,
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final centers = snap.data!;
          final validCenterId =
              centers.any((c) => c.id == _centerId) ? _centerId : centers.first.id;

          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                AppCard(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Personal information',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _firstName,
                        decoration:
                            const InputDecoration(labelText: 'First name *'),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Required'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _middleName,
                        decoration:
                            const InputDecoration(labelText: 'Middle name'),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _lastName,
                        decoration:
                            const InputDecoration(labelText: 'Last name *'),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Required'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _suffix,
                        decoration: const InputDecoration(labelText: 'Suffix'),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _dobCtrl,
                        readOnly: true,
                        onTap: _pickDob,
                        decoration: const InputDecoration(
                          labelText: 'Date of birth',
                          suffixIcon: Icon(Icons.calendar_today_outlined,
                              size: 18),
                        ),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: _sex,
                        decoration: const InputDecoration(labelText: 'Sex *'),
                        items: [
                          for (final s in AppConstants.sexOptions)
                            DropdownMenuItem(value: s, child: Text(s)),
                        ],
                        onChanged: (v) => setState(() => _sex = v!),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _contact,
                        decoration:
                            const InputDecoration(labelText: 'Contact number'),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: _homeBarangay,
                        isExpanded: true,
                        decoration:
                            const InputDecoration(labelText: 'Home barangay *'),
                        items: [
                          for (final b in AppConstants.valenciaBarangays)
                            DropdownMenuItem(value: b, child: Text(b)),
                        ],
                        onChanged: (v) => setState(() => _homeBarangay = v!),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _homeAddress,
                        decoration:
                            const InputDecoration(labelText: 'Home address'),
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
                      const Text(
                        'Stay & status',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _householdName,
                        decoration: const InputDecoration(
                            labelText: 'Household name *'),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Required'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: _relationshipToHead,
                        decoration: const InputDecoration(
                            labelText: 'Relationship to head'),
                        items: [
                          for (final r in AppConstants.relationshipOptions)
                            DropdownMenuItem(value: r, child: Text(r)),
                        ],
                        onChanged: (v) =>
                            setState(() => _relationshipToHead = v!),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: validCenterId,
                        isExpanded: true,
                        decoration: const InputDecoration(
                            labelText: 'Evacuation center'),
                        items: [
                          for (final c in centers)
                            DropdownMenuItem(
                              value: c.id,
                              child: Text(c.centerName,
                                  overflow: TextOverflow.ellipsis),
                            ),
                        ],
                        onChanged: (v) => setState(() => _centerId = v!),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _assignedArea,
                        decoration:
                            const InputDecoration(labelText: 'Room / area'),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: _status,
                        decoration: const InputDecoration(labelText: 'Status'),
                        items: [
                          for (final s in AppConstants.allStatuses)
                            DropdownMenuItem(
                              value: s,
                              child: Text(AppConstants.statusLabel(s)),
                            ),
                        ],
                        onChanged: (v) => setState(() => _status = v!),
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
                      const Text(
                        'Special needs',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 10),
                      for (final need in AppConstants.allNeeds)
                        CheckboxListTile(
                          value: _needs.contains(need),
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          activeColor: AppColors.teal,
                          title: Text(need),
                          onChanged: (_) => _toggleNeed(need),
                        ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _needsNotes,
                        maxLines: 3,
                        decoration:
                            const InputDecoration(labelText: 'Needs notes'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: _saving ? null : () => _save(centers),
                  child: Text(_saving ? 'Saving changes...' : 'Save changes'),
                ),
                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
    );
  }
}
