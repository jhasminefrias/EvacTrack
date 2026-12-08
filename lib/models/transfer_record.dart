import 'package:cloud_firestore/cloud_firestore.dart';

class TransferRecord {
  final String id;
  final String evacueeId;
  final String evacueeName;
  final String evacueeCode;
  final String fromCenterId;
  final String fromCenterName;
  final String toCenterId;
  final String toCenterName;
  final DateTime transferDateTime;
  final String recordedBy;
  final String recordedByName;
  final String notes;

  const TransferRecord({
    required this.id,
    required this.evacueeId,
    required this.evacueeName,
    required this.evacueeCode,
    required this.fromCenterId,
    required this.fromCenterName,
    required this.toCenterId,
    required this.toCenterName,
    required this.transferDateTime,
    required this.recordedBy,
    required this.recordedByName,
    this.notes = '',
  });

  String get initials {
    final parts = evacueeName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  factory TransferRecord.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    final ts = d['transferDateTime'];
    return TransferRecord(
      id: doc.id,
      evacueeId: (d['evacueeId'] ?? '') as String,
      evacueeName: (d['evacueeName'] ?? '') as String,
      evacueeCode: (d['evacueeCode'] ?? '') as String,
      fromCenterId: (d['fromCenterId'] ?? '') as String,
      fromCenterName: (d['fromCenterName'] ?? '') as String,
      toCenterId: (d['toCenterId'] ?? '') as String,
      toCenterName: (d['toCenterName'] ?? '') as String,
      transferDateTime: ts is Timestamp ? ts.toDate() : DateTime.now(),
      recordedBy: (d['recordedBy'] ?? '') as String,
      recordedByName: (d['recordedByName'] ?? '') as String,
      notes: (d['notes'] ?? '') as String,
    );
  }

  Map<String, dynamic> toMap() => {
        'evacueeId': evacueeId,
        'evacueeName': evacueeName,
        'evacueeCode': evacueeCode,
        'fromCenterId': fromCenterId,
        'fromCenterName': fromCenterName,
        'toCenterId': toCenterId,
        'toCenterName': toCenterName,
        'transferDateTime': Timestamp.fromDate(transferDateTime),
        'recordedBy': recordedBy,
        'recordedByName': recordedByName,
        'notes': notes,
      };
}
