// ========================================
// DONATION SERVICE (UPDATED)
// 3 MONTHS (male) / 4 MONTHS (female) gap
// ========================================

import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/donation_history_model.dart';
import '../models/user_model.dart';
import '../utils/constants.dart';

class DonationService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ========== CHECK DONATION ELIGIBILITY ==========
  Future<Map<String, dynamic>> checkDonationEligibility(String donorId) async {
    try {
      DocumentSnapshot userDoc = await _firestore
          .collection(AppConstants.usersCollection)
          .doc(donorId)
          .get();
      
      if (!userDoc.exists) {
        return {
          'eligible': false,
          'reason': 'User not found',
          'nextEligibleDate': null,
        };
      }

      UserModel donor = UserModel.fromMap(userDoc.data() as Map<String, dynamic>);

      if (donor.lastDonation == null) {
        return {
          'eligible': true,
          'reason': 'No previous donation recorded',
          'nextEligibleDate': null,
        };
      }

      // ✅ UPDATED: 3 months (12 weeks) for male, 4 months (16 weeks) for female
      int waitingWeeks = donor.gender == AppConstants.genderMale 
          ? 12  // 3 months
          : 16; // 4 months
      
      DateTime nextEligibleDate = donor.lastDonation!.add(
        Duration(days: waitingWeeks * 7)
      );
      DateTime now = DateTime.now();

      if (now.isBefore(nextEligibleDate)) {
        int daysRemaining = nextEligibleDate.difference(now).inDays;
        int weeksRemaining = (daysRemaining / 7).ceil();
        int monthsRemaining = (weeksRemaining / 4).ceil();
        
        return {
          'eligible': false,
          'reason': 'Must wait $monthsRemaining more month(s) (${donor.gender == AppConstants.genderMale ? '3 months' : '4 months'} total for ${donor.gender})',
          'nextEligibleDate': nextEligibleDate,
          'daysRemaining': daysRemaining,
          'weeksRemaining': weeksRemaining,
          'monthsRemaining': monthsRemaining,
        };
      }

      return {
        'eligible': true,
        'reason': 'Eligible to donate',
        'nextEligibleDate': null,
      };
    } catch (e) {
      print('Error checking eligibility: $e');
      return {
        'eligible': false,
        'reason': 'Error checking eligibility',
        'nextEligibleDate': null,
      };
    }
  }

  // ========== RECORD A DONATION ==========
  Future<bool> recordDonation({
    required String donorId,
    required String donorName,
    required String recipientId,
    required String recipientName,
    required String bloodType,
    required String hospitalName,
    String? notes,
  }) async {
    try {
      // Check eligibility first
      Map<String, dynamic> eligibility = await checkDonationEligibility(donorId);
      
      if (!eligibility['eligible']) {
        throw Exception(eligibility['reason']);
      }

      DateTime donationDate = DateTime.now();

      // Create donation history record
      DonationHistoryModel donation = DonationHistoryModel(
        id: '',
        donorId: donorId,
        donorName: donorName,
        recipientId: recipientId,
        recipientName: recipientName,
        bloodType: bloodType,
        hospitalName: hospitalName,
        donationDate: donationDate,
        notes: notes,
        status: AppConstants.donationCompleted,
      );

      // Add to donation history collection
      await _firestore
          .collection(AppConstants.donationHistoryCollection)
          .add(donation.toMap());

      // ✅ UPDATE: donor's last donation date and total donations (REAL-TIME)
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(donorId)
          .update({
        'lastDonation': donationDate.toIso8601String(),
        'totalDonations': FieldValue.increment(1),
      });

      return true;
    } catch (e) {
      print('Error recording donation: $e');
      rethrow;
    }
  }

  // ========== GET DONATION HISTORY (AS DONOR) - REAL-TIME ==========
  Stream<List<DonationHistoryModel>> getDonationHistory(String userId) {
    return _firestore
        .collection(AppConstants.donationHistoryCollection)
        .where('donorId', isEqualTo: userId)
        .orderBy('donationDate', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => DonationHistoryModel.fromMap(
              doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    });
  }

  // ========== GET RECEIVED DONATIONS (AS RECIPIENT) - REAL-TIME ==========
  Stream<List<DonationHistoryModel>> getReceivedDonations(String userId) {
    return _firestore
        .collection(AppConstants.donationHistoryCollection)
        .where('recipientId', isEqualTo: userId)
        .orderBy('donationDate', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => DonationHistoryModel.fromMap(
              doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    });
  }

  // ========== GET DONATION STATISTICS - REAL-TIME ==========
  Future<Map<String, int>> getDonationStats(String userId) async {
    try {
      QuerySnapshot donorSnapshot = await _firestore
          .collection(AppConstants.donationHistoryCollection)
          .where('donorId', isEqualTo: userId)
          .where('status', isEqualTo: AppConstants.donationCompleted)
          .get();

      QuerySnapshot recipientSnapshot = await _firestore
          .collection(AppConstants.donationHistoryCollection)
          .where('recipientId', isEqualTo: userId)
          .where('status', isEqualTo: AppConstants.donationCompleted)
          .get();

      int livesSaved = donorSnapshot.docs.length * 3;

      return {
        'totalDonations': donorSnapshot.docs.length,
        'totalReceived': recipientSnapshot.docs.length,
        'livesSaved': livesSaved,
      };
    } catch (e) {
      print('Error getting stats: $e');
      return {
        'totalDonations': 0,
        'totalReceived': 0,
        'livesSaved': 0,
      };
    }
  }

  // ========== GET NEXT ELIGIBLE DATE ==========
  Future<DateTime?> getNextEligibleDate(String donorId) async {
    Map<String, dynamic> eligibility = await checkDonationEligibility(donorId);
    return eligibility['nextEligibleDate'];
  }

  // ========== CHECK IF ELIGIBLE TO DONATE ==========
  Future<bool> isEligibleToDonate(String donorId) async {
    Map<String, dynamic> eligibility = await checkDonationEligibility(donorId);
    return eligibility['eligible'];
  }
}