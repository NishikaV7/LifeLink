// ========================================
// LIFELINK - DONATION HISTORY MODEL
// Tracks all completed/pending donations
// ========================================

import 'package:cloud_firestore/cloud_firestore.dart';

class DonationHistoryModel {
  final String id;
  final String donorId;
  final String donorName;
  final String recipientId;
  final String recipientName;
  final String bloodType;
  final String hospitalName;
  final DateTime donationDate;
  final String? notes;
  final String status; // 'completed', 'pending', 'cancelled'

  DonationHistoryModel({
    required this.id,
    required this.donorId,
    required this.donorName,
    required this.recipientId,
    required this.recipientName,
    required this.bloodType,
    required this.hospitalName,
    required this.donationDate,
    this.notes,
    this.status = 'completed',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'donorId': donorId,
      'donorName': donorName,
      'recipientId': recipientId,
      'recipientName': recipientName,
      'bloodType': bloodType,
      'hospitalName': hospitalName,
      'donationDate': donationDate.toIso8601String(),
      'notes': notes,
      'status': status,
    };
  }

  factory DonationHistoryModel.fromMap(Map<String, dynamic> map, String docId) {
    return DonationHistoryModel(
      id: docId,
      donorId: map['donorId'] ?? '',
      donorName: map['donorName'] ?? '',
      recipientId: map['recipientId'] ?? '',
      recipientName: map['recipientName'] ?? '',
      bloodType: map['bloodType'] ?? '',
      hospitalName: map['hospitalName'] ?? '',
      donationDate: map['donationDate'] != null
          ? DateTime.parse(map['donationDate'])
          : DateTime.now(),
      notes: map['notes'],
      status: map['status'] ?? 'completed',
    );
  }
}