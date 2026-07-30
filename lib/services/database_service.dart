// ========================================
// LIFELINK - DATABASE SERVICE
// Handles Firestore operations
// ========================================

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';
import 'dart:math' show cos, sqrt, asin, sin;
import '/models/user_model.dart';
import '/models/blood_request_model.dart';
import '/models/hospital_model.dart';
import '/utils/constants.dart';

class DatabaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ========== FIND DONORS NEARBY ==========
  Future<List<UserModel>> findDonorsNearby({
    required String bloodType,
    required double latitude,
    required double longitude,
    double radiusInKm = AppConstants.searchRadiusKm,
  }) async {
    try {
      // Get all donors with matching blood type
      QuerySnapshot querySnapshot = await _firestore
          .collection(AppConstants.usersCollection)
          .where('bloodType', isEqualTo: bloodType)
          .where('role', whereIn: ['donor', 'both'])
          .where('isAvailable', isEqualTo: true)
          .get();

      List<UserModel> nearbyDonors = [];

      for (var doc in querySnapshot.docs) {
        UserModel donor = UserModel.fromMap(doc.data() as Map<String, dynamic>);
        
        if (donor.location != null) {
          double distance = _calculateDistance(
            latitude,
            longitude,
            donor.location!.latitude,
            donor.location!.longitude,
          );

          if (distance <= radiusInKm) {
            nearbyDonors.add(donor);
          }
        }
      }

      // Sort by distance (closest first)
      nearbyDonors.sort((a, b) {
        double distA = _calculateDistance(latitude, longitude, 
            a.location!.latitude, a.location!.longitude);
        double distB = _calculateDistance(latitude, longitude, 
            b.location!.latitude, b.location!.longitude);
        return distA.compareTo(distB);
      });

      return nearbyDonors;
    } catch (e) {
      print('Error finding donors: $e');
      return [];
    }
  }

  // ========== CREATE BLOOD REQUEST ==========
  Future<String?> createBloodRequest(BloodRequestModel request) async {
    try {
      DocumentReference docRef = await _firestore
          .collection(AppConstants.requestsCollection)
          .add(request.toMap());
      
      return docRef.id;
    } catch (e) {
      print('Error creating blood request: $e');
      return null;
    }
  }

  // ========== GET ACTIVE BLOOD REQUESTS ==========
  Stream<List<BloodRequestModel>> getActiveBloodRequests() {
    return _firestore
        .collection(AppConstants.requestsCollection)
        .where('status', isEqualTo: 'active')
        .orderBy('requestDate', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => BloodRequestModel.fromMap(
              doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    });
  }

  // ========== GET USER'S BLOOD REQUESTS ==========
  Stream<List<BloodRequestModel>> getUserBloodRequests(String userId) {
    return _firestore
        .collection(AppConstants.requestsCollection)
        .where('requesterId', isEqualTo: userId)
        .orderBy('requestDate', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => BloodRequestModel.fromMap(
              doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    });
  }

  // ========== UPDATE BLOOD REQUEST STATUS ==========
  Future<void> updateRequestStatus(String requestId, String status) async {
    try {
      await _firestore
          .collection(AppConstants.requestsCollection)
          .doc(requestId)
          .update({'status': status});
    } catch (e) {
      print('Error updating request status: $e');
    }
  }

  // ========== ADD DONOR RESPONSE ==========
  Future<void> addDonorResponse(String requestId, String donorId) async {
    try {
      await _firestore
          .collection(AppConstants.requestsCollection)
          .doc(requestId)
          .update({
        'respondedDonors': FieldValue.arrayUnion([donorId])
      });
    } catch (e) {
      print('Error adding donor response: $e');
    }
  }

  // ========== GET NEARBY HOSPITALS ==========
  Future<List<HospitalModel>> getNearbyHospitals({
    required double latitude,
    required double longitude,
    double radiusInKm = AppConstants.searchRadiusKm,
  }) async {
    try {
      QuerySnapshot querySnapshot = await _firestore
          .collection(AppConstants.hospitalsCollection)
          .get();

      List<HospitalModel> nearbyHospitals = [];

      for (var doc in querySnapshot.docs) {
        HospitalModel hospital = HospitalModel.fromMap(
            doc.data() as Map<String, dynamic>, doc.id);
        
        double distance = _calculateDistance(
          latitude,
          longitude,
          hospital.location.latitude,
          hospital.location.longitude,
        );

        if (distance <= radiusInKm) {
          nearbyHospitals.add(hospital);
        }
      }

      // Sort by distance
      nearbyHospitals.sort((a, b) {
        double distA = _calculateDistance(latitude, longitude, 
            a.location.latitude, a.location.longitude);
        double distB = _calculateDistance(latitude, longitude, 
            b.location.latitude, b.location.longitude);
        return distA.compareTo(distB);
      });

      return nearbyHospitals;
    } catch (e) {
      print('Error getting nearby hospitals: $e');
      return [];
    }
  }

  // ========== CALCULATE DISTANCE (HAVERSINE FORMULA) ==========
  double _calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    const double earthRadius = 6371; // Radius in kilometers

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