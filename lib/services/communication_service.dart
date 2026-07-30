// ========================================
// COMMUNICATION SERVICE (FIXED)
// Handles Call, SMS, Email
// ========================================

import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/material.dart';

class CommunicationService {
  
  // ✅ MAKE PHONE CALL
  static Future<bool> makePhoneCall(String phoneNumber) async {
    // Remove any spaces or special characters
    String cleanNumber = phoneNumber.replaceAll(RegExp(r'[^\d+]'), '');
    
    final Uri phoneUri = Uri(
      scheme: 'tel',
      path: cleanNumber,
    );

    try {
      if (await canLaunchUrl(phoneUri)) {
        bool launched = await launchUrl(
          phoneUri,
          mode: LaunchMode.externalApplication,  // ✅ Open in phone app
        );
        
        if (launched) {
          print('✅ Phone call initiated to: $cleanNumber');
          return true;
        } else {
          print('❌ Failed to launch phone app');
          return false;
        }
      } else {
        print('❌ Cannot make phone calls on this device');
        return false;
      }
    } catch (e) {
      print('❌ Error making phone call: $e');
      return false;
    }
  }

  // ✅ SEND SMS
  static Future<bool> sendSMS(String phoneNumber, {String? message}) async {
    String cleanNumber = phoneNumber.replaceAll(RegExp(r'[^\d+]'), '');
    
    final Uri smsUri = Uri(
      scheme: 'sms',
      path: cleanNumber,
      queryParameters: message != null ? {'body': message} : null,
    );

    try {
      if (await canLaunchUrl(smsUri)) {
        bool launched = await launchUrl(
          smsUri,
          mode: LaunchMode.externalApplication,  // ✅ Open in SMS app
        );
        
        if (launched) {
          print('✅ SMS app opened for: $cleanNumber');
          return true;
        } else {
          print('❌ Failed to launch SMS app');
          return false;
        }
      } else {
        print('❌ Cannot send SMS on this device');
        return false;
      }
    } catch (e) {
      print('❌ Error sending SMS: $e');
      return false;
    }
  }

  // ✅ OPEN GOOGLE MAPS
  static Future<bool> openMaps(double latitude, double longitude) async {
    final Uri mapsUri = Uri(
      scheme: 'https',
      host: 'www.google.com',
      path: '/maps/search/',
      queryParameters: {
        'api': '1',
        'query': '$latitude,$longitude',
      },
    );

    try {
      if (await canLaunchUrl(mapsUri)) {
        bool launched = await launchUrl(
          mapsUri,
          mode: LaunchMode.externalApplication,  // ✅ Open in browser/maps app
        );
        
        if (launched) {
          print('✅ Google Maps opened');
          return true;
        } else {
          print('❌ Failed to launch Google Maps');
          return false;
        }
      } else {
        print('❌ Cannot open maps on this device');
        return false;
      }
    } catch (e) {
      print('❌ Error opening maps: $e');
      return false;
    }
  }

  // ✅ SEND EMAIL
  static Future<bool> sendEmail({
    required String email,
    String? subject,
    String? body,
  }) async {
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: email,
      query: _encodeQueryParameters({
        if (subject != null) 'subject': subject,
        if (body != null) 'body': body,
      }),
    );

    try {
      if (await canLaunchUrl(emailUri)) {
        bool launched = await launchUrl(emailUri);
        
        if (launched) {
          print('✅ Email app opened');
          return true;
        } else {
          print('❌ Failed to launch email app');
          return false;
        }
      } else {
        print('❌ Cannot send email on this device');
        return false;
      }
    } catch (e) {
      print('❌ Error sending email: $e');
      return false;
    }
  }

  // Helper to encode query parameters
  static String? _encodeQueryParameters(Map<String, String> params) {
    return params.entries
        .map((e) =>
            '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}')
        .join('&');
  }

  // ✅ SHOW ERROR DIALOG
  static void showErrorDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}