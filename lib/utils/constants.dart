// ========================================
// LIFELINK - APP CONSTANTS (UPDATED)
// ========================================

class AppConstants {
  // ========== BLOOD TYPES ==========
  static const List<String> bloodTypes = [
    'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'
  ];

  // ========== BLOOD COMPATIBILITY MAP ==========
  static const Map<String, List<String>> bloodCompatibility = {
    'A+': ['A+', 'A-', 'O+', 'O-'],
    'A-': ['A-', 'O-'],
    'B+': ['B+', 'B-', 'O+', 'O-'],
    'B-': ['B-', 'O-'],
    'AB+': ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'],
    'AB-': ['A-', 'B-', 'AB-', 'O-'],
    'O+': ['O+', 'O-'],
    'O-': ['O-'],
  };

  static const List<String> motivationalQuotes = [
    "Be a hero, donate blood! 🩸",
    "One donation can save three lives❤️",
    "The gift of blood is the gift of life💝",
    "Donate blood, share life 🌟",
    "Every drop counts! Be a lifesaver today💪",
    "Your blood type is not as rare as your kindness🙏",
    "Save a life, donate blood - it's in you to give✨",
    "Blood donors are real-life superheroes🦸",
    "Give blood, give life 💗",
    "Be someone's hope. Donate blood today 🌈",
  ];

  static const double searchRadiusKm = 10.0;

  // ========== FIREBASE COLLECTIONS (UPDATED) ==========
  static const String usersCollection = 'users';
  static const String requestsCollection = 'blood_requests';
  static const String hospitalsCollection = 'hospital'; // ✅ CHANGED FROM 'hospitals' TO 'hospital'
  static const String notificationsCollection = 'notifications';
  static const String donationHistoryCollection = 'donation_history';
  static const String chatsCollection = 'chats';

  static const String roleDonor = 'donor';
  static const String roleRecipient = 'recipient';
  static const String roleBoth = 'both';
  static const String roleHospital = 'hospital';

  static const String genderMale = 'male';
  static const String genderFemale = 'female';

  static const int donationGapMale = 12; // 3 months
  static const int donationGapFemale = 16; // 4 months

  static const List<Map<String, String>> emergencyContacts = [
    {'name': 'Ambulance', 'number': '108'},
    {'name': 'Police', 'number': '100'},
    {'name': 'Emergency', 'number': '112'},
  ];

  static const String urgencyCritical = 'critical';
  static const String urgencyUrgent = 'urgent';
  static const String urgencyNormal = 'normal';

  static const String statusActive = 'active';
  static const String statusFulfilled = 'fulfilled';
  static const String statusCancelled = 'cancelled';

  static const String donationCompleted = 'completed';
  static const String donationPending = 'pending';
  static const String donationCancelled = 'cancelled';

  static const String notificationBloodRequest = 'blood_request';
  static const String notificationHospitalMatch = 'hospital_match';
  static const String notificationDonorMatch = 'donor_match';
  static const String notificationChat = 'chat_message';
  static const String notificationDonationComplete = 'donation_complete';
}