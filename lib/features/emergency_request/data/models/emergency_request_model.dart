import 'package:cloud_firestore/cloud_firestore.dart';

class EmergencyRequestModel {
  final String id;
  final String userId;
  final String state;
  final String district;
  final String place;
  final String panchayat;
  final String bloodGroup;
  final int units;
  final DateTime createdAt;
  final bool resolved;
  final String status; // 'active', 'solved', 'removed'
  final String? actionMessage;

  EmergencyRequestModel({
    required this.id,
    required this.userId,
    required this.state,
    required this.district,
    required this.place,
    this.panchayat = '',
    required this.bloodGroup,
    required this.units,
    required this.createdAt,
    this.resolved = false,
    this.status = 'active',
    this.actionMessage,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'state': state,
      'district': district,
      'place': place,
      'panchayat': panchayat,
      'bloodGroup': bloodGroup,
      'units': units,
      'createdAt': Timestamp.fromDate(createdAt),
      'resolved': resolved,
      'status': status,
      'actionMessage': actionMessage,
    };
  }

  factory EmergencyRequestModel.fromMap(Map<String, dynamic> map) {
    DateTime parsedDate = DateTime.now();
    if (map['createdAt'] != null) {
      if (map['createdAt'] is Timestamp) {
        parsedDate = (map['createdAt'] as Timestamp).toDate();
      } else if (map['createdAt'] is String) {
        parsedDate = DateTime.tryParse(map['createdAt'] as String) ?? DateTime.now();
      }
    }
    return EmergencyRequestModel(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      state: map['state'] ?? '',
      district: map['district'] ?? '',
      place: map['place'] ?? '',
      panchayat: map['panchayat'] ?? '',
      bloodGroup: map['bloodGroup'] ?? '',
      units: map['units'] is int
          ? (map['units'] as int)
          : (int.tryParse(map['units']?.toString() ?? '') ?? 0),
      createdAt: parsedDate,
      resolved: map['resolved'] ?? false,
      status: map['status'] ?? (map['resolved'] == true ? 'solved' : 'active'),
      actionMessage: map['actionMessage'],
    );
  }

  EmergencyRequestModel copyWith({
    String? id,
    String? userId,
    String? state,
    String? district,
    String? place,
    String? panchayat,
    String? bloodGroup,
    int? units,
    DateTime? createdAt,
    bool? resolved,
    String? status,
    String? actionMessage,
  }) {
    return EmergencyRequestModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      state: state ?? this.state,
      district: district ?? this.district,
      place: place ?? this.place,
      panchayat: panchayat ?? this.panchayat,
      bloodGroup: bloodGroup ?? this.bloodGroup,
      units: units ?? this.units,
      createdAt: createdAt ?? this.createdAt,
      resolved: resolved ?? this.resolved,
      status: status ?? this.status,
      actionMessage: actionMessage ?? this.actionMessage,
    );
  }
}
