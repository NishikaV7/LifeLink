// ========================================
// BLOOD COMPATIBILITY SERVICE
// Smart matching system for blood types
// ========================================

class BloodCompatibilityService {
  // Get compatible donor blood types for a recipient
  static List<String> getCompatibleDonorTypes(String recipientBloodType) {
    final Map<String, List<String>> compatibility = {
      'A+': ['A+', 'A-', 'O+', 'O-'],
      'A-': ['A-', 'O-'],
      'B+': ['B+', 'B-', 'O+', 'O-'],
      'B-': ['B-', 'O-'],
      'AB+': ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'], // Universal recipient
      'AB-': ['A-', 'B-', 'AB-', 'O-'],
      'O+': ['O+', 'O-'],
      'O-': ['O-'],
    };

    return compatibility[recipientBloodType] ?? [];
  }

  // Get compatible recipient blood types for a donor
  static List<String> getCompatibleRecipientTypes(String donorBloodType) {
    final Map<String, List<String>> compatibility = {
      'O-': ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'], // Universal donor
      'O+': ['A+', 'B+', 'AB+', 'O+'],
      'A-': ['A+', 'A-', 'AB+', 'AB-'],
      'A+': ['A+', 'AB+'],
      'B-': ['B+', 'B-', 'AB+', 'AB-'],
      'B+': ['B+', 'AB+'],
      'AB-': ['AB+', 'AB-'],
      'AB+': ['AB+'],
    };

    return compatibility[donorBloodType] ?? [];
  }

  // Check if donor can donate to recipient
  static bool canDonate(String donorBloodType, String recipientBloodType) {
    List<String> compatibleDonors = getCompatibleDonorTypes(recipientBloodType);
    return compatibleDonors.contains(donorBloodType);
  }

  // Get urgency color
  static String getUrgencyMessage(String bloodType) {
    if (bloodType == 'O-') {
      return '🌟 You are a UNIVERSAL DONOR! You can save anyone!';
    } else if (bloodType == 'AB+') {
      return '💝 You can receive from any blood type!';
    } else if (bloodType.endsWith('-')) {
      return '⚡ Negative blood types are rare and highly needed!';
    }
    return '❤️ Your blood can save lives!';
  }
}