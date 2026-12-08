import 'package:cloud_firestore/cloud_firestore.dart';

class EvacuationCenter {
  final String id;
  final String centerName;
  final String barangay;
  final int capacity;
  final bool activeStatus;
  final double? latitude;
  final double? longitude;

  const EvacuationCenter({
    required this.id,
    required this.centerName,
    required this.barangay,
    required this.capacity,
    required this.activeStatus,
    this.latitude,
    this.longitude,
  });

  factory EvacuationCenter.fromDoc(
      DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return EvacuationCenter(
      id: doc.id,
      centerName: (d['centerName'] ?? '') as String,
      barangay: (d['barangay'] ?? '') as String,
      capacity: (d['capacity'] ?? 0) as int,
      activeStatus: (d['activeStatus'] ?? true) as bool,
      latitude: (d['latitude'] as num?)?.toDouble(),
      longitude: (d['longitude'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toMap() => {
        'centerName': centerName,
        'barangay': barangay,
        'capacity': capacity,
        'activeStatus': activeStatus,
        if (latitude != null) 'latitude': latitude,
        if (longitude != null) 'longitude': longitude,
      };
}
