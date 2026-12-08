import 'package:cloud_firestore/cloud_firestore.dart';

class AssistanceRecord {
  final String id;
  final String assistanceCode;
  final String evacueeId;
  final String evacueeName;
  final String householdId;
  final String category;
  final String item;
  final String quantity;
  final String centerId;
  final String centerName;
  final DateTime dateTime;
  final String recordedBy;
  final String recordedByName;

  const AssistanceRecord({
    required this.id,
    required this.assistanceCode,
    required this.evacueeId,
    required this.evacueeName,
    this.householdId = '',
    required this.category,
    required this.item,
    required this.quantity,
    required this.centerId,
    required this.centerName,
    required this.dateTime,
    required this.recordedBy,
    required this.recordedByName,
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

  factory AssistanceRecord.fromDoc(
      DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    final ts = d['dateTime'];
    return AssistanceRecord(
      id: doc.id,
      assistanceCode: (d['assistanceCode'] ?? '') as String,
      evacueeId: (d['evacueeId'] ?? '') as String,
      evacueeName: (d['evacueeName'] ?? '') as String,
      householdId: (d['householdId'] ?? '') as String,
      category: (d['category'] ?? 'Food') as String,
      item: (d['item'] ?? '') as String,
      quantity: (d['quantity'] ?? '').toString(),
      centerId: (d['centerId'] ?? '') as String,
      centerName: (d['centerName'] ?? '') as String,
      dateTime: ts is Timestamp ? ts.toDate() : DateTime.now(),
      recordedBy: (d['recordedBy'] ?? '') as String,
      recordedByName: (d['recordedByName'] ?? '') as String,
    );
  }

  Map<String, dynamic> toMap() => {
        'assistanceCode': assistanceCode,
        'evacueeId': evacueeId,
        'evacueeName': evacueeName,
        'householdId': householdId,
        'category': category,
        'item': item,
        'quantity': quantity,
        'centerId': centerId,
        'centerName': centerName,
        'dateTime': Timestamp.fromDate(dateTime),
        'recordedBy': recordedBy,
        'recordedByName': recordedByName,
      };
}
