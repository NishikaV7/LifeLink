// ========================================
// LIFELINK - HOSPITAL MODEL
// ========================================

import 'package:cloud_firestore/cloud_firestore.dart';

class HospitalModel {
  final String id;
  final String name;
  final String address;
  final GeoPoint location;
  final String phoneNumber;
  final Map<String, int> bloodStock; // blood type -> units available
  final DateTime lastUpdated;

  HospitalModel({
    required this.id,
    required this.name,
    required this.address,
    required this.location,
    required this.phoneNumber,
    required this.bloodStock,
    DateTime? lastUpdated,
  }) : lastUpdated = lastUpdated ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'location': location,
      'phoneNumber': phoneNumber,
      'bloodStock': bloodStock,
      'lastUpdated': lastUpdated.toIso8601String(),
    };
  }

  factory HospitalModel.fromMap(Map<String, dynamic> map, String docId) {
    return HospitalModel(
      id: docId,
      name: map['name'] ?? '',
      address: map['address'] ?? '',
      location: map['location'],
      phoneNumber: map['phoneNumber'] ?? '',
      bloodStock: Map<String, int>.from(map['bloodStock'] ?? {}),
      lastUpdated: map['lastUpdated'] != null 
          ? DateTime.parse(map['lastUpdated']) 
          : DateTime.now(),
    );
  }
}