import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants.dart';

class Evacuee {
  final String id;
  final String evacueeCode;
  final String firstName;
  final String middleName;
  final String lastName;
  final String suffix;
  final DateTime? birthDate;
  final String sex;
  final String contactNumber;
  final String homeBarangay;
  final String homeAddress;
  final String householdId;
  final String householdName;
  final String relationshipToHead;
  final String currentCenterId;
  final String currentCenterName;
  final String assignedArea;
  final List<String> needs;
  final String needsNotes;
  final String status;
  final String registeredBy;
  final String registeredByName;
  final DateTime? arrivalAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Evacuee({
    required this.id,
    required this.evacueeCode,
    required this.firstName,
    this.middleName = '',
    required this.lastName,
    this.suffix = '',
    this.birthDate,
    required this.sex,
    this.contactNumber = '',
    required this.homeBarangay,
    this.homeAddress = '',
    required this.householdId,
    required this.householdName,
    this.relationshipToHead = '',
    required this.currentCenterId,
    required this.currentCenterName,
    this.assignedArea = '',
    this.needs = const [],
    this.needsNotes = '',
    this.status = AppConstants.statusRegistered,
    this.registeredBy = '',
    this.registeredByName = '',
    this.arrivalAt,
    this.createdAt,
    this.updatedAt,
  });

  String get fullName => [firstName, middleName, lastName, suffix]
      .where((s) => s.trim().isNotEmpty)
      .join(' ');

  String get initials {
    final f = firstName.isNotEmpty ? firstName[0] : '';
    final l = lastName.isNotEmpty ? lastName[0] : '';
    return (f + l).toUpperCase();
  }

  int? get age {
    if (birthDate == null) return null;
    final now = DateTime.now();
    var a = now.year - birthDate!.year;
    if (now.month < birthDate!.month ||
        (now.month == birthDate!.month && now.day < birthDate!.day)) {
      a--;
    }
    return a;
  }

  bool get isActive => status != AppConstants.statusDeparted;

  static DateTime? _ts(dynamic v) => v is Timestamp ? v.toDate() : null;

  factory Evacuee.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return Evacuee(
      id: doc.id,
      evacueeCode: (d['evacueeCode'] ?? '') as String,
      firstName: (d['firstName'] ?? '') as String,
      middleName: (d['middleName'] ?? '') as String,
      lastName: (d['lastName'] ?? '') as String,
      suffix: (d['suffix'] ?? '') as String,
      birthDate: _ts(d['birthDate']),
      sex: (d['sex'] ?? '') as String,
      contactNumber: (d['contactNumber'] ?? '') as String,
      homeBarangay: (d['homeBarangay'] ?? '') as String,
      homeAddress: (d['homeAddress'] ?? '') as String,
      householdId: (d['householdId'] ?? '') as String,
      householdName: (d['householdName'] ?? '') as String,
      relationshipToHead: (d['relationshipToHead'] ?? '') as String,
      currentCenterId: (d['currentCenterId'] ?? '') as String,
      currentCenterName: (d['currentCenterName'] ?? '') as String,
      assignedArea: (d['assignedArea'] ?? '') as String,
      needs: List<String>.from(d['needs'] ?? const []),
      needsNotes: (d['needsNotes'] ?? '') as String,
      status: (d['status'] ?? AppConstants.statusRegistered) as String,
      registeredBy: (d['registeredBy'] ?? '') as String,
      registeredByName: (d['registeredByName'] ?? '') as String,
      arrivalAt: _ts(d['arrivalAt']),
      createdAt: _ts(d['createdAt']),
      updatedAt: _ts(d['updatedAt']),
    );
  }

  Map<String, dynamic> toMap() => {
        'evacueeCode': evacueeCode,
        'firstName': firstName,
        'middleName': middleName,
        'lastName': lastName,
        'suffix': suffix,
        'birthDate': birthDate == null ? null : Timestamp.fromDate(birthDate!),
        'sex': sex,
        'contactNumber': contactNumber,
        'homeBarangay': homeBarangay,
        'homeAddress': homeAddress,
        'householdId': householdId,
        'householdName': householdName,
        'relationshipToHead': relationshipToHead,
        'currentCenterId': currentCenterId,
        'currentCenterName': currentCenterName,
        'assignedArea': assignedArea,
        'needs': needs,
        'needsNotes': needsNotes,
        'status': status,
        'registeredBy': registeredBy,
        'registeredByName': registeredByName,
        'arrivalAt': arrivalAt == null ? null : Timestamp.fromDate(arrivalAt!),
      };
}
