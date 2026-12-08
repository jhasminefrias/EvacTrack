import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants.dart';
import '../models/assistance_record.dart';
import '../models/evacuation_center.dart';
import '../models/evacuee.dart';
import '../models/transfer_record.dart';

class FirestoreService {
  FirestoreService({this.demoMode = false}) {
    if (demoMode) {
      _seedDemoData();
    }
  }

  final bool demoMode;

  late final FirebaseFirestore _db = FirebaseFirestore.instance;

  final StreamController<List<Evacuee>> _demoEvacueesController =
      StreamController<List<Evacuee>>.broadcast();
  final StreamController<List<TransferRecord>> _demoTransfersController =
      StreamController<List<TransferRecord>>.broadcast();
  final StreamController<List<AssistanceRecord>> _demoAssistanceController =
      StreamController<List<AssistanceRecord>>.broadcast();

  late List<Evacuee> _demoEvacuees;
  late List<TransferRecord> _demoTransfers;
  late List<AssistanceRecord> _demoAssistance;

  void _seedDemoData() {
    final now = DateTime.now();
    _demoEvacuees = [
      Evacuee(
        id: 'ev-1',
        evacueeCode: 'EV-2026-0182',
        firstName: 'Maria',
        lastName: 'Santos',
        birthDate: DateTime(1992, 5, 14),
        sex: 'Female',
        contactNumber: '0917 482 2046',
        homeBarangay: 'Poblacion',
        homeAddress: 'Purok 4, Poblacion',
        householdId: 'hh-santos',
        householdName: 'Santos Household',
        relationshipToHead: 'Head',
        currentCenterId: 'center-1',
        currentCenterName: 'Valencia City Gymnasium',
        assignedArea: 'Section B - Cot 24',
        needs: const [AppConstants.needMedical],
        needsNotes: 'Requires maintenance medication for asthma.',
        status: AppConstants.statusNeedsAssistance,
        registeredBy: 'demo-admin',
        registeredByName: 'L. Mendoza',
        arrivalAt: now.subtract(const Duration(hours: 2)),
        createdAt: now.subtract(const Duration(hours: 2)),
        updatedAt: now.subtract(const Duration(hours: 2)),
      ),
      Evacuee(
        id: 'ev-2',
        evacueeCode: 'EV-2026-0181',
        firstName: 'Ramon',
        lastName: 'Dela Cruz',
        birthDate: DateTime(1958, 9, 3),
        sex: 'Male',
        contactNumber: '0918 234 5510',
        homeBarangay: 'Bagontaas',
        homeAddress: 'Purok 2, Bagontaas',
        householdId: 'hh-delacruz',
        householdName: 'Dela Cruz Household',
        relationshipToHead: 'Head',
        currentCenterId: 'center-2',
        currentCenterName: 'Bagontaas Covered Court',
        assignedArea: 'Zone A - Mat 11',
        needs: const [AppConstants.needSenior],
        needsNotes: 'Needs blood pressure monitoring.',
        status: AppConstants.statusRegistered,
        registeredBy: 'demo-admin',
        registeredByName: 'L. Mendoza',
        arrivalAt: now.subtract(const Duration(hours: 3)),
        createdAt: now.subtract(const Duration(hours: 3)),
        updatedAt: now.subtract(const Duration(hours: 3)),
      ),
      Evacuee(
        id: 'ev-3',
        evacueeCode: 'EV-2026-0180',
        firstName: 'Ana Mae',
        lastName: 'Flores',
        birthDate: DateTime(1998, 2, 20),
        sex: 'Female',
        contactNumber: '0926 771 9920',
        homeBarangay: 'Poblacion',
        homeAddress: 'Purok 7, Poblacion',
        householdId: 'hh-flores',
        householdName: 'Flores Household',
        relationshipToHead: 'Head',
        currentCenterId: 'center-1',
        currentCenterName: 'Valencia City Gymnasium',
        assignedArea: 'Section A - Cot 8',
        needs: const [AppConstants.needPregnant],
        needsNotes: 'Third trimester; check maternal nutrition kit.',
        status: AppConstants.statusRegistered,
        registeredBy: 'demo-admin',
        registeredByName: 'L. Mendoza',
        arrivalAt: now.subtract(const Duration(hours: 4)),
        createdAt: now.subtract(const Duration(hours: 4)),
        updatedAt: now.subtract(const Duration(hours: 4)),
      ),
      Evacuee(
        id: 'ev-4',
        evacueeCode: 'EV-2026-0179',
        firstName: 'Joel',
        lastName: 'Caballes',
        birthDate: DateTime(2012, 11, 8),
        sex: 'Male',
        homeBarangay: 'Lilingayon',
        homeAddress: 'Purok 1, Lilingayon',
        householdId: 'hh-caballes',
        householdName: 'Caballes Household',
        relationshipToHead: 'Member',
        currentCenterId: 'center-3',
        currentCenterName: 'Lilingayon Central School',
        assignedArea: 'Room 3',
        needs: const [AppConstants.needMinor],
        needsNotes: 'Verify guardian contact with Barangay desk.',
        status: AppConstants.statusFollowUp,
        registeredBy: 'demo-admin',
        registeredByName: 'L. Mendoza',
        arrivalAt: now.subtract(const Duration(days: 1)),
        createdAt: now.subtract(const Duration(days: 1)),
        updatedAt: now.subtract(const Duration(days: 1)),
      ),
    ];

    _demoTransfers = [
      TransferRecord(
        id: 'tr-1',
        evacueeId: 'ev-1',
        evacueeName: 'Maria Santos',
        evacueeCode: 'EV-2026-0182',
        fromCenterId: 'center-2',
        fromCenterName: 'Bagontaas Covered Court',
        toCenterId: 'center-1',
        toCenterName: 'Valencia City Gymnasium',
        transferDateTime: now.subtract(const Duration(hours: 2)),
        recordedBy: 'demo-admin',
        recordedByName: 'L. Mendoza',
        notes: 'Moved closer to medical desk for asthma monitoring.',
      ),
      TransferRecord(
        id: 'tr-2',
        evacueeId: 'ev-3',
        evacueeName: 'Ana Mae Flores',
        evacueeCode: 'EV-2026-0180',
        fromCenterId: 'center-3',
        fromCenterName: 'Lilingayon Central School',
        toCenterId: 'center-1',
        toCenterName: 'Valencia City Gymnasium',
        transferDateTime: now.subtract(const Duration(hours: 4)),
        recordedBy: 'demo-admin',
        recordedByName: 'L. Mendoza',
        notes: 'Reassigned to maternal care section.',
      ),
    ];

    _demoAssistance = [
      AssistanceRecord(
        id: 'as-1',
        assistanceCode: 'AD-0268',
        evacueeId: 'ev-1',
        evacueeName: 'Maria Santos',
        householdId: 'hh-santos',
        category: 'Food',
        item: 'Family food pack',
        quantity: '1 pack',
        centerId: 'center-1',
        centerName: 'Valencia City Gymnasium',
        dateTime: now.subtract(const Duration(minutes: 45)),
        recordedBy: 'demo-admin',
        recordedByName: 'L. Mendoza',
      ),
      AssistanceRecord(
        id: 'as-2',
        assistanceCode: 'AD-0267',
        evacueeId: 'ev-2',
        evacueeName: 'Ramon Dela Cruz',
        householdId: 'hh-delacruz',
        category: 'Hygiene',
        item: 'Hygiene kit',
        quantity: '1 kit',
        centerId: 'center-2',
        centerName: 'Bagontaas Covered Court',
        dateTime: now.subtract(const Duration(hours: 2)),
        recordedBy: 'demo-admin',
        recordedByName: 'L. Mendoza',
      ),
      AssistanceRecord(
        id: 'as-3',
        assistanceCode: 'AD-0266',
        evacueeId: 'ev-3',
        evacueeName: 'Ana Mae Flores',
        householdId: 'hh-flores',
        category: 'Shelter',
        item: 'Sleeping kit',
        quantity: '2 kits',
        centerId: 'center-1',
        centerName: 'Valencia City Gymnasium',
        dateTime: now.subtract(const Duration(hours: 3)),
        recordedBy: 'demo-admin',
        recordedByName: 'L. Mendoza',
      ),
      AssistanceRecord(
        id: 'as-4',
        assistanceCode: 'AD-0265',
        evacueeId: 'ev-4',
        evacueeName: 'Joel Caballes',
        householdId: 'hh-caballes',
        category: 'Water',
        item: 'Bottled water',
        quantity: '6 bottles',
        centerId: 'center-3',
        centerName: 'Lilingayon Central School',
        dateTime: now.subtract(const Duration(days: 1)),
        recordedBy: 'demo-admin',
        recordedByName: 'L. Mendoza',
      ),
    ];
  }

  Stream<List<EvacuationCenter>> activeCenters() {
    if (demoMode) {
      return Stream.value(const [
        EvacuationCenter(
          id: 'center-1',
          centerName: 'Valencia City Gymnasium',
          barangay: 'Poblacion',
          capacity: 150,
          activeStatus: true,
          latitude: 7.9042,
          longitude: 125.0928,
        ),
        EvacuationCenter(
          id: 'center-2',
          centerName: 'Bagontaas Covered Court',
          barangay: 'Bagontaas',
          capacity: 120,
          activeStatus: true,
          latitude: 7.9494,
          longitude: 125.1076,
        ),
        EvacuationCenter(
          id: 'center-3',
          centerName: 'Lilingayon Central School',
          barangay: 'Lilingayon',
          capacity: 95,
          activeStatus: true,
          latitude: 7.9658,
          longitude: 124.9144,
        ),
      ]);
    }

    return _db
        .collection('evacuationCenters')
        .where('activeStatus', isEqualTo: true)
        .snapshots()
        .map((s) => s.docs.map(EvacuationCenter.fromDoc).toList()
          ..sort((a, b) => a.centerName.compareTo(b.centerName)));
  }

  /// All evacuee records, newest first. Filtering (active, by center, search)
  /// is done in the app, which is fine at the size of a class-project dataset.
  Stream<List<Evacuee>> evacuees() {
    if (demoMode) {
      return (() async* {
        yield List<Evacuee>.unmodifiable(_demoEvacuees);
        yield* _demoEvacueesController.stream;
      })();
    }

    return _db
        .collection('evacuees')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) => s.docs.map(Evacuee.fromDoc).toList());
  }

  Stream<List<TransferRecord>> transfers() {
    if (demoMode) {
      return (() async* {
        yield List<TransferRecord>.unmodifiable(_demoTransfers);
        yield* _demoTransfersController.stream;
      })();
    }

    return _db
        .collection('transfers')
        .orderBy('transferDateTime', descending: true)
        .snapshots()
        .map((s) => s.docs.map(TransferRecord.fromDoc).toList());
  }

  Stream<List<AssistanceRecord>> assistanceRecords() {
    if (demoMode) {
      return (() async* {
        yield List<AssistanceRecord>.unmodifiable(_demoAssistance);
        yield* _demoAssistanceController.stream;
      })();
    }

    return _db
        .collection('assistance')
        .orderBy('dateTime', descending: true)
        .snapshots()
        .map((s) => s.docs.map(AssistanceRecord.fromDoc).toList());
  }

  /// Generates sequential code like `EV-2026-0183` based on existing records.
  Future<String> generateNextEvacueeCode() async {
    final year = DateTime.now().year;
    final prefix = 'EV-$year-';
    var maxSeq = 0;

    if (demoMode) {
      for (final e in _demoEvacuees) {
        if (e.evacueeCode.startsWith(prefix)) {
          final parsed =
              int.tryParse(e.evacueeCode.substring(prefix.length)) ?? 0;
          if (parsed > maxSeq) maxSeq = parsed;
        }
      }
      return '$prefix${(maxSeq + 1).toString().padLeft(4, '0')}';
    }

    final snap = await _db.collection('evacuees').get();
    for (final doc in snap.docs) {
      final code = (doc.data()['evacueeCode'] ?? '') as String;
      if (code.startsWith(prefix)) {
        final parsed = int.tryParse(code.substring(prefix.length)) ?? 0;
        if (parsed > maxSeq) maxSeq = parsed;
      }
    }
    return '$prefix${(maxSeq + 1).toString().padLeft(4, '0')}';
  }

  /// Registers a primary evacuee and optional accompanying family members.
  Future<Evacuee> registerEvacueeWithFamily({
    required Evacuee primary,
    List<Evacuee> familyMembers = const [],
  }) async {
    final year = DateTime.now().year;
    final prefix = 'EV-$year-';
    final baseCode = await generateNextEvacueeCode();
    var nextSeq = int.tryParse(baseCode.substring(prefix.length)) ?? 1;

    String nextCode() {
      final code = '$prefix${nextSeq.toString().padLeft(4, '0')}';
      nextSeq++;
      return code;
    }

    final now = DateTime.now();

    if (demoMode) {
      final createdPrimary = Evacuee(
        id: 'ev-${now.microsecondsSinceEpoch}',
        evacueeCode: nextCode(),
        firstName: primary.firstName,
        middleName: primary.middleName,
        lastName: primary.lastName,
        suffix: primary.suffix,
        birthDate: primary.birthDate,
        sex: primary.sex,
        contactNumber: primary.contactNumber,
        homeBarangay: primary.homeBarangay,
        homeAddress: primary.homeAddress,
        householdId: primary.householdId,
        householdName: primary.householdName,
        relationshipToHead: primary.relationshipToHead,
        currentCenterId: primary.currentCenterId,
        currentCenterName: primary.currentCenterName,
        assignedArea: primary.assignedArea,
        needs: primary.needs,
        needsNotes: primary.needsNotes,
        status: primary.status,
        registeredBy: primary.registeredBy,
        registeredByName: primary.registeredByName,
        arrivalAt: primary.arrivalAt ?? now,
        createdAt: now,
        updatedAt: now,
      );

      final createdMembers = <Evacuee>[];
      for (var i = 0; i < familyMembers.length; i++) {
        final m = familyMembers[i];
        createdMembers.add(
          Evacuee(
            id: 'ev-${now.microsecondsSinceEpoch + i + 1}',
            evacueeCode: nextCode(),
            firstName: m.firstName,
            middleName: m.middleName,
            lastName: m.lastName,
            suffix: m.suffix,
            birthDate: m.birthDate,
            sex: m.sex,
            contactNumber: m.contactNumber,
            homeBarangay: m.homeBarangay,
            homeAddress: m.homeAddress,
            householdId: primary.householdId,
            householdName: primary.householdName,
            relationshipToHead: m.relationshipToHead,
            currentCenterId: primary.currentCenterId,
            currentCenterName: primary.currentCenterName,
            assignedArea: primary.assignedArea,
            needs: m.needs,
            needsNotes: m.needsNotes,
            status: m.status,
            registeredBy: primary.registeredBy,
            registeredByName: primary.registeredByName,
            arrivalAt: primary.arrivalAt ?? now,
            createdAt: now,
            updatedAt: now,
          ),
        );
      }

      _demoEvacuees = [
        createdPrimary,
        ...createdMembers,
        ..._demoEvacuees,
      ];
      _demoEvacueesController.add(List<Evacuee>.unmodifiable(_demoEvacuees));
      return createdPrimary;
    }

    final batch = _db.batch();
    final primaryRef = _db.collection('evacuees').doc();
    final primaryCode = nextCode();
    batch.set(primaryRef, {
      ...primary.toMap(),
      'evacueeCode': primaryCode,
      'arrivalAt': Timestamp.fromDate(primary.arrivalAt ?? now),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    for (final m in familyMembers) {
      final ref = _db.collection('evacuees').doc();
      batch.set(ref, {
        ...m.toMap(),
        'evacueeCode': nextCode(),
        'householdId': primary.householdId,
        'householdName': primary.householdName,
        'currentCenterId': primary.currentCenterId,
        'currentCenterName': primary.currentCenterName,
        'assignedArea': primary.assignedArea,
        'registeredBy': primary.registeredBy,
        'registeredByName': primary.registeredByName,
        'arrivalAt': Timestamp.fromDate(primary.arrivalAt ?? now),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }

    await batch.commit();
    return Evacuee(
      id: primaryRef.id,
      evacueeCode: primaryCode,
      firstName: primary.firstName,
      middleName: primary.middleName,
      lastName: primary.lastName,
      suffix: primary.suffix,
      birthDate: primary.birthDate,
      sex: primary.sex,
      contactNumber: primary.contactNumber,
      homeBarangay: primary.homeBarangay,
      homeAddress: primary.homeAddress,
      householdId: primary.householdId,
      householdName: primary.householdName,
      relationshipToHead: primary.relationshipToHead,
      currentCenterId: primary.currentCenterId,
      currentCenterName: primary.currentCenterName,
      assignedArea: primary.assignedArea,
      needs: primary.needs,
      needsNotes: primary.needsNotes,
      status: primary.status,
      registeredBy: primary.registeredBy,
      registeredByName: primary.registeredByName,
      arrivalAt: primary.arrivalAt ?? now,
      createdAt: now,
      updatedAt: now,
    );
  }

  Future<void> updateEvacuee(Evacuee evacuee) async {
    final now = DateTime.now();
    if (demoMode) {
      final updated = Evacuee(
        id: evacuee.id,
        evacueeCode: evacuee.evacueeCode,
        firstName: evacuee.firstName,
        middleName: evacuee.middleName,
        lastName: evacuee.lastName,
        suffix: evacuee.suffix,
        birthDate: evacuee.birthDate,
        sex: evacuee.sex,
        contactNumber: evacuee.contactNumber,
        homeBarangay: evacuee.homeBarangay,
        homeAddress: evacuee.homeAddress,
        householdId: evacuee.householdId,
        householdName: evacuee.householdName,
        relationshipToHead: evacuee.relationshipToHead,
        currentCenterId: evacuee.currentCenterId,
        currentCenterName: evacuee.currentCenterName,
        assignedArea: evacuee.assignedArea,
        needs: evacuee.needs,
        needsNotes: evacuee.needsNotes,
        status: evacuee.status,
        registeredBy: evacuee.registeredBy,
        registeredByName: evacuee.registeredByName,
        arrivalAt: evacuee.arrivalAt,
        createdAt: evacuee.createdAt,
        updatedAt: now,
      );
      _demoEvacuees = [
        for (final e in _demoEvacuees)
          if (e.id == evacuee.id) updated else e,
      ];
      _demoEvacueesController.add(List<Evacuee>.unmodifiable(_demoEvacuees));
      return;
    }

    await _db.collection('evacuees').doc(evacuee.id).update({
      ...evacuee.toMap(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Appends an immutable transfer log and updates the evacuee's current center.
  Future<void> recordTransfer({
    required Evacuee evacuee,
    required EvacuationCenter toCenter,
    String newAssignedArea = '',
    String notes = '',
    required String recordedBy,
    required String recordedByName,
  }) async {
    final now = DateTime.now();

    if (demoMode) {
      final tr = TransferRecord(
        id: 'tr-${now.microsecondsSinceEpoch}',
        evacueeId: evacuee.id,
        evacueeName: evacuee.fullName,
        evacueeCode: evacuee.evacueeCode,
        fromCenterId: evacuee.currentCenterId,
        fromCenterName: evacuee.currentCenterName,
        toCenterId: toCenter.id,
        toCenterName: toCenter.centerName,
        transferDateTime: now,
        recordedBy: recordedBy,
        recordedByName: recordedByName,
        notes: notes.trim(),
      );
      _demoTransfers = [tr, ..._demoTransfers];
      _demoTransfersController
          .add(List<TransferRecord>.unmodifiable(_demoTransfers));

      final updated = Evacuee(
        id: evacuee.id,
        evacueeCode: evacuee.evacueeCode,
        firstName: evacuee.firstName,
        middleName: evacuee.middleName,
        lastName: evacuee.lastName,
        suffix: evacuee.suffix,
        birthDate: evacuee.birthDate,
        sex: evacuee.sex,
        contactNumber: evacuee.contactNumber,
        homeBarangay: evacuee.homeBarangay,
        homeAddress: evacuee.homeAddress,
        householdId: evacuee.householdId,
        householdName: evacuee.householdName,
        relationshipToHead: evacuee.relationshipToHead,
        currentCenterId: toCenter.id,
        currentCenterName: toCenter.centerName,
        assignedArea: newAssignedArea.trim().isNotEmpty
            ? newAssignedArea.trim()
            : evacuee.assignedArea,
        needs: evacuee.needs,
        needsNotes: evacuee.needsNotes,
        status: evacuee.status,
        registeredBy: evacuee.registeredBy,
        registeredByName: evacuee.registeredByName,
        arrivalAt: now,
        createdAt: evacuee.createdAt,
        updatedAt: now,
      );
      _demoEvacuees = [
        for (final e in _demoEvacuees)
          if (e.id == evacuee.id) updated else e,
      ];
      _demoEvacueesController.add(List<Evacuee>.unmodifiable(_demoEvacuees));
      return;
    }

    final batch = _db.batch();
    final transferRef = _db.collection('transfers').doc();
    batch.set(transferRef, {
      'evacueeId': evacuee.id,
      'evacueeName': evacuee.fullName,
      'evacueeCode': evacuee.evacueeCode,
      'fromCenterId': evacuee.currentCenterId,
      'fromCenterName': evacuee.currentCenterName,
      'toCenterId': toCenter.id,
      'toCenterName': toCenter.centerName,
      'transferDateTime': FieldValue.serverTimestamp(),
      'recordedBy': recordedBy,
      'recordedByName': recordedByName,
      'notes': notes.trim(),
    });

    final evacueeRef = _db.collection('evacuees').doc(evacuee.id);
    batch.update(evacueeRef, {
      'currentCenterId': toCenter.id,
      'currentCenterName': toCenter.centerName,
      if (newAssignedArea.trim().isNotEmpty)
        'assignedArea': newAssignedArea.trim(),
      'arrivalAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    await batch.commit();
  }

  Future<void> recordAssistance({
    required Evacuee evacuee,
    required String category,
    required String item,
    required String quantity,
    required String recordedBy,
    required String recordedByName,
  }) async {
    final now = DateTime.now();

    if (demoMode) {
      var maxCode = 268;
      for (final a in _demoAssistance) {
        if (a.assistanceCode.startsWith('AD-')) {
          final parsed = int.tryParse(a.assistanceCode.substring(3)) ?? 0;
          if (parsed > maxCode) maxCode = parsed;
        }
      }
      final code = 'AD-${(maxCode + 1).toString().padLeft(4, '0')}';

      final record = AssistanceRecord(
        id: 'as-${now.microsecondsSinceEpoch}',
        assistanceCode: code,
        evacueeId: evacuee.id,
        evacueeName: evacuee.fullName,
        householdId: evacuee.householdId,
        category: category,
        item: item.trim(),
        quantity: quantity.trim(),
        centerId: evacuee.currentCenterId,
        centerName: evacuee.currentCenterName,
        dateTime: now,
        recordedBy: recordedBy,
        recordedByName: recordedByName,
      );
      _demoAssistance = [record, ..._demoAssistance];
      _demoAssistanceController
          .add(List<AssistanceRecord>.unmodifiable(_demoAssistance));
      return;
    }

    final snap = await _db.collection('assistance').get();
    final nextNum = snap.docs.length + 1;
    final code = 'AD-${nextNum.toString().padLeft(4, '0')}';

    await _db.collection('assistance').add({
      'assistanceCode': code,
      'evacueeId': evacuee.id,
      'evacueeName': evacuee.fullName,
      'householdId': evacuee.householdId,
      'category': category,
      'item': item.trim(),
      'quantity': quantity.trim(),
      'centerId': evacuee.currentCenterId,
      'centerName': evacuee.currentCenterName,
      'dateTime': FieldValue.serverTimestamp(),
      'recordedBy': recordedBy,
      'recordedByName': recordedByName,
    });
  }

  void dispose() {
    _demoEvacueesController.close();
    _demoTransfersController.close();
    _demoAssistanceController.close();
  }
}
