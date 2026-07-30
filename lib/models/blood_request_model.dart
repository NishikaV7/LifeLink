// ========================================
// LIFELINK - BLOOD REQUEST MODEL
// ========================================

import 'package:cloud_firestore/cloud_firestore.dart';

class BloodRequestModel {
  final String id;
  final String requesterId;
  final String requesterName;
  final String bloodType;
  final String urgencyLevel; // 'critical', 'urgent', 'normal'
  final String patientName;
  final String hospitalName;
  final String contactNumber;
  final GeoPoint location;
  final String address;
  final String? additionalInfo;
  final DateTime requestDate;
  final String status; // 'active', 'fulfilled', 'cancelled'
  final List<String> respondedDonors;

  BloodRequestModel({
    required this.id,
    required this.requesterId,
    required this.requesterName,
    required this.bloodType,
    required this.urgencyLevel,
    required this.patientName,
    required this.hospitalName,
    required this.contactNumber,
    required this.location,
    required this.address,
    this.additionalInfo,
    DateTime? requestDate,
    this.status = 'active',
    this.respondedDonors = const [],
  }) : requestDate = requestDate ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'requesterId': requesterId,
      'requesterName': requesterName,
      'bloodType': bloodType,
      'urgencyLevel': urgencyLevel,
      'patientName': patientName,
      'hospitalName': hospitalName,
      'contactNumber': contactNumber,
      'location': location,
      'address': address,
      'additionalInfo': additionalInfo,
      'requestDate': requestDate.toIso8601String(),
      'status': status,
      'respondedDonors': respondedDonors,
    };
  }

  factory BloodRequestModel.fromMap(Map<String, dynamic> map, String docId) {
    return BloodRequestModel(
      id: docId,
      requesterId: map['requesterId'] ?? '',
      requesterName: map['requesterName'] ?? '',
      bloodType: map['bloodType'] ?? '',
      urgencyLevel: map['urgencyLevel'] ?? 'normal',
      patientName: map['patientName'] ?? '',
      hospitalName: map['hospitalName'] ?? '',
      contactNumber: map['contactNumber'] ?? '',
      location: map['location'],
      address: map['address'] ?? '',
      additionalInfo: map['additionalInfo'],
      requestDate: map['requestDate'] != null 
          ? DateTime.parse(map['requestDate']) 
          : DateTime.now(),
      status: map['status'] ?? 'active',
      respondedDonors: List<String>.from(map['respondedDonors'] ?? []),
    );
  }
}