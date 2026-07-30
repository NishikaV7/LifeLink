// ========================================
// LIFELINK - USER MODEL
// ========================================

import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String email;
  final String fullName;
  final String phoneNumber;
  final String bloodType;
  final String role; // 'donor', 'recipient', 'both', 'hospital'
  final String gender; // 'male', 'female' - IMPORTANT FOR DONATION ELIGIBILITY
  final bool isVerified;
  final GeoPoint? location;
  final String? address;
  final DateTime? lastDonation; // TRACKS LAST DONATION DATE
  final bool isAvailable;
  final String? fcmToken;
  final int totalDonations; // TRACKS TOTAL DONATIONS MADE
  final DateTime createdAt;

  UserModel({
    required this.uid,
    required this.email,
    required this.fullName,
    required this.phoneNumber,
    required this.bloodType,
    required this.role,
    this.gender = 'male', // DEFAULT
    this.isVerified = false,
    this.location,
    this.address,
    this.lastDonation,
    this.isAvailable = true,
    this.fcmToken,
    this.totalDonations = 0,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  // ========== CONVERT TO MAP FOR FIREBASE ==========
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'fullName': fullName,
      'phoneNumber': phoneNumber,
      'bloodType': bloodType,
      'role': role,
      'gender': gender,
      'isVerified': isVerified,
      'location': location,
      'address': address,
      'lastDonation': lastDonation?.toIso8601String(),
      'isAvailable': isAvailable,
      'fcmToken': fcmToken,
      'totalDonations': totalDonations,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  // ========== CREATE FROM FIREBASE DOCUMENT ==========
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      email: map['email'] ?? '',
      fullName: map['fullName'] ?? '',
      phoneNumber: map['phoneNumber'] ?? '',
      bloodType: map['bloodType'] ?? '',
      role: map['role'] ?? 'recipient',
      gender: map['gender'] ?? 'male',
      isVerified: map['isVerified'] ?? false,
      location: map['location'],
      address: map['address'],
      lastDonation: map['lastDonation'] != null 
          ? DateTime.parse(map['lastDonation']) 
          : null,
      isAvailable: map['isAvailable'] ?? true,
      fcmToken: map['fcmToken'],
      totalDonations: map['totalDonations'] ?? 0,
      createdAt: map['createdAt'] != null 
          ? DateTime.parse(map['createdAt']) 
          : DateTime.now(),
    );
  }

  // ========== COPY WITH METHOD ==========
  UserModel copyWith({
    String? uid,
    String? email,
    String? fullName,
    String? phoneNumber,
    String? bloodType,
    String? role,
    String? gender,
    bool? isVerified,
    GeoPoint? location,
    String? address,
    DateTime? lastDonation,
    bool? isAvailable,
    String? fcmToken,
    int? totalDonations,
    DateTime? createdAt,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      bloodType: bloodType ?? this.bloodType,
      role: role ?? this.role,
      gender: gender ?? this.gender,
      isVerified: isVerified ?? this.isVerified,
      location: location ?? this.location,
      address: address ?? this.address,
      lastDonation: lastDonation ?? this.lastDonation,
      isAvailable: isAvailable ?? this.isAvailable,
      fcmToken: fcmToken ?? this.fcmToken,
      totalDonations: totalDonations ?? this.totalDonations,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}