// ========================================
// SMART MATCHING SERVICE (FIXED - SHOW BOTH)
// ========================================

import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/blood_request_model.dart';
import '../models/hospital_model.dart';
import '../models/user_model.dart';
import '../utils/constants.dart';
import 'notification_service.dart';
import 'dart:math' show cos, sqrt, asin, sin;

class SmartMatchingService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final NotificationService _notificationService = NotificationService();

  // ========== MAIN MATCHING LOGIC (FIXED) ==========
  Future<Map<String, dynamic>> findBloodMatch({
    required BloodRequestModel request,
  }) async {
    try {
      print('\n🔍 ==================== SMART MATCHING START ====================');
      print('📋 Request Details:');
      print('   Blood Type: ${request.bloodType}');
      print('   Urgency: ${request.urgencyLevel}');
      print('   Location: ${request.location.latitude}, ${request.location.longitude}');
      
      // ✅ STEP 1: Check Hospital Stock
      print('\n🏥 STEP 1: Checking hospital stock...');
      List<HospitalModel> hospitalsWithStock = await _checkHospitalStock(
        bloodType: request.bloodType,
        latitude: request.location.latitude,
        longitude: request.location.longitude,
      );
      print('📊 Hospital Check Result: ${hospitalsWithStock.length} hospitals found');

      // ✅ STEP 2: Find Compatible Donors (ALWAYS CHECK, DON'T RETURN EARLY)
      print('\n👥 STEP 2: Searching for donors...');
      List<UserModel> matchingDonors = await _findCompatibleDonors(
        bloodType: request.bloodType,
        latitude: request.location.latitude,
        longitude: request.location.longitude,
      );
      print('📊 Donor Check Result: ${matchingDonors.length} donors found');

      // ✅ DETERMINE MATCH TYPE
      String matchType;
      bool success;
      String message;

      if (hospitalsWithStock.isNotEmpty && matchingDonors.isNotEmpty) {
        // BOTH found
        matchType = 'both';
        success = true;
        message = 'Blood available in ${hospitalsWithStock.length} hospital(s) and ${matchingDonors.length} donor(s) found';
        print('✅ SUCCESS: Both hospitals and donors found');
      } else if (hospitalsWithStock.isNotEmpty) {
        // Only hospitals
        matchType = 'hospital';
        success = true;
        message = 'Blood available in ${hospitalsWithStock.length} hospital(s)';
        print('✅ SUCCESS: Only hospitals found');
      } else if (matchingDonors.isNotEmpty) {
        // Only donors
        matchType = 'donor';
        success = true;
        message = '${matchingDonors.length} compatible donor(s) found';
        print('✅ SUCCESS: Only donors found');
      } else {
        // None found
        matchType = 'none';
        success = false;
        message = 'No hospitals or donors available at the moment';
        print('⚠️ WARNING: No hospitals or donors available');
      }

      // ✅ SEND NOTIFICATIONS
      if (hospitalsWithStock.isNotEmpty) {
        await _notifyRecipientHospitalMatch(request, hospitalsWithStock);
      }
      
      if (matchingDonors.isNotEmpty) {
        await _notifyMatchingDonors(request, matchingDonors);
      }

      print('==================== SMART MATCHING END ====================\n');

      // ✅ RETURN BOTH HOSPITALS AND DONORS
      return {
        'success': success,
        'matchType': matchType,
        'hospitals': hospitalsWithStock.isNotEmpty ? hospitalsWithStock : null,
        'donors': matchingDonors.isNotEmpty ? matchingDonors : null,
        'message': message,
      };

    } catch (e, stackTrace) {
      print('❌ ERROR in smart matching: $e');
      print('Stack trace: $stackTrace');
      print('==================== SMART MATCHING END ====================\n');
      
      return {
        'success': false,
        'matchType': 'none',
        'hospitals': null,
        'donors': null,
        'error': e.toString(),
      };
    }
  }

  // ========== CHECK HOSPITAL STOCK ==========
  Future<List<HospitalModel>> _checkHospitalStock({
    required String bloodType,
    required double latitude,
    required double longitude,
  }) async {
    try {
      print('   🔍 Querying Firestore collection: "${AppConstants.hospitalsCollection}"');
      
      QuerySnapshot querySnapshot = await _firestore
          .collection(AppConstants.hospitalsCollection)
          .get();

      print('   📦 Total documents in collection: ${querySnapshot.docs.length}');

      if (querySnapshot.docs.isEmpty) {
        print('   ⚠️ WARNING: Collection is EMPTY!');
        return [];
      }

      List<HospitalModel> hospitalsWithStock = [];

      for (var doc in querySnapshot.docs) {
        try {
          Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
          
          if (!data.containsKey('location') || !data.containsKey('bloodStock')) {
            continue;
          }
          
          HospitalModel hospital = HospitalModel.fromMap(data, doc.id);
          
          int unitsAvailable = hospital.bloodStock[bloodType] ?? 0;

          if (unitsAvailable > 0) {
            double distance = _calculateDistance(
              latitude,
              longitude,
              hospital.location.latitude,
              hospital.location.longitude,
            );

            if (distance <= AppConstants.searchRadiusKm) {
              hospitalsWithStock.add(hospital);
              print('   ✅ ${hospital.name}: $unitsAvailable units, ${distance.toStringAsFixed(2)} km');
            }
          }
        } catch (e) {
          print('   ❌ Error parsing hospital: $e');
          continue;
        }
      }

      hospitalsWithStock.sort((a, b) {
        double distA = _calculateDistance(latitude, longitude, a.location.latitude, a.location.longitude);
        double distB = _calculateDistance(latitude, longitude, b.location.latitude, b.location.longitude);
        return distA.compareTo(distB);
      });

      return hospitalsWithStock;
    } catch (e) {
      print('   ❌ ERROR in _checkHospitalStock: $e');
      return [];
    }
  }

  // ========== FIND COMPATIBLE DONORS ==========
  Future<List<UserModel>> _findCompatibleDonors({
    required String bloodType,
    required double latitude,
    required double longitude,
  }) async {
    try {
      List<String> compatibleTypes = AppConstants.bloodCompatibility[bloodType] ?? [bloodType];
      print('   🔍 Compatible blood types: ${compatibleTypes.join(", ")}');

      List<UserModel> allCompatibleDonors = [];

      for (String compatibleType in compatibleTypes) {
        QuerySnapshot querySnapshot = await _firestore
            .collection(AppConstants.usersCollection)
            .where('bloodType', isEqualTo: compatibleType)
            .where('role', whereIn: ['donor', 'both'])
            .where('isAvailable', isEqualTo: true)
            .get();

        print('   📦 Found ${querySnapshot.docs.length} $compatibleType donors');

        for (var doc in querySnapshot.docs) {
          UserModel donor = UserModel.fromMap(doc.data() as Map<String, dynamic>);

          if (!await _isDonorEligible(donor)) {
            print('   ⏭️ ${donor.fullName}: Not eligible (recently donated)');
            continue;
          }

          if (donor.location != null) {
            double distance = _calculateDistance(
              latitude,
              longitude,
              donor.location!.latitude,
              donor.location!.longitude,
            );

            if (distance <= AppConstants.searchRadiusKm) {
              print('   ✅ ${donor.fullName}: ${distance.toStringAsFixed(2)} km away');
              allCompatibleDonors.add(donor);
            }
          }
        }
      }

      allCompatibleDonors.sort((a, b) {
        double distA = _calculateDistance(latitude, longitude, a.location!.latitude, a.location!.longitude);
        double distB = _calculateDistance(latitude, longitude, b.location!.latitude, b.location!.longitude);
        return distA.compareTo(distB);
      });

      return allCompatibleDonors;
    } catch (e) {
      print('   ❌ ERROR finding donors: $e');
      return [];
    }
  }

  // ========== CHECK DONOR ELIGIBILITY ==========
  Future<bool> _isDonorEligible(UserModel donor) async {
    if (donor.lastDonation == null) return true;

    int waitingWeeks = donor.gender == AppConstants.genderMale
        ? AppConstants.donationGapMale
        : AppConstants.donationGapFemale;

    DateTime nextEligibleDate = donor.lastDonation!.add(
      Duration(days: waitingWeeks * 7),
    );

    return DateTime.now().isAfter(nextEligibleDate);
  }

  // ========== NOTIFY RECIPIENT ABOUT HOSPITAL MATCH ==========
  Future<void> _notifyRecipientHospitalMatch(
    BloodRequestModel request,
    List<HospitalModel> hospitals,
  ) async {
    try {
      String hospitalNames = hospitals.take(3).map((h) => h.name).join(', ');
      
      await _notificationService.sendNotificationToUser(
        userId: request.requesterId,
        title: '🏥 Blood Available in Hospital!',
        body: 'Your ${request.bloodType} blood is available at: $hospitalNames',
        type: AppConstants.notificationHospitalMatch,
        data: {
          'requestId': request.id,
          'hospitals': hospitals.map((h) => h.id).toList(),
        },
      );

      print('   ✅ Hospital match notification sent to recipient');
    } catch (e) {
      print('   ❌ Error notifying recipient: $e');
    }
  }

  // ========== NOTIFY MATCHING DONORS ==========
  Future<void> _notifyMatchingDonors(
    BloodRequestModel request,
    List<UserModel> donors,
  ) async {
    try {
      for (UserModel donor in donors) {
        await _notificationService.sendNotificationToUser(
          userId: donor.uid,
          title: '🩸 Blood Donation Request - ${request.urgencyLevel.toUpperCase()}',
          body: '${request.requesterName} needs ${request.bloodType} blood at ${request.hospitalName}',
          type: AppConstants.notificationDonorMatch,
          data: {
            'urgency': request.urgencyLevel,
            'requestId': request.id,
            'requesterId': request.requesterId,
            'requesterName': request.requesterName,
            'bloodType': request.bloodType,
            'hospitalName': request.hospitalName,
          },
        );

        print('   ✅ Notification sent to donor: ${donor.fullName}');
      }
    } catch (e) {
      print('   ❌ Error notifying donors: $e');
    }
  }

  // ========== CALCULATE DISTANCE ==========
  double _calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    const double earthRadius = 6371;

    double dLat = _toRadians(lat2 - lat1);
    double dLon = _toRadians(lon2 - lon1);

    double a = (sin(dLat / 2) * sin(dLat / 2)) +
        (cos(_toRadians(lat1)) *
            cos(_toRadians(lat2)) *
            sin(dLon / 2) *
            sin(dLon / 2));

    double c = 2 * asin(sqrt(a));

    return earthRadius * c;
  }

  double _toRadians(double degree) {
    return degree * (3.141592653589793 / 180);
  }
}