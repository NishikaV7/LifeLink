// ========================================
// FIND DONORS SCREEN
// Search for nearby blood donors
// ========================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:geolocator/geolocator.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../services/database_service.dart';
import '../../services/location_service.dart';
import '../../services/chat_service.dart';
import '../../services/auth_service.dart';
import '../../models/user_model.dart';
import '../../utils/theme.dart';
import '../../utils/constants.dart';
import '../../widgets/blood_type_selector.dart';
import '../chat/chat_detail_screen.dart';
import '../../services/communication_service.dart';

class FindDonorsScreen extends StatefulWidget {
  const FindDonorsScreen({Key? key}) : super(key: key);

  @override
  State<FindDonorsScreen> createState() => _FindDonorsScreenState();
}

class _FindDonorsScreenState extends State<FindDonorsScreen> {
  String _selectedBloodType = 'A+';
  List<UserModel> _donors = [];
  bool _isLoading = false;
  Position? _currentPosition;

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    final locationService = Provider.of<LocationService>(context, listen: false);
    Position? position = await locationService.getCurrentLocation();
    setState(() {
      _currentPosition = position;
    });
  }

  Future<void> _searchDonors() async {
    if (_currentPosition == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to get your location')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final databaseService = Provider.of<DatabaseService>(context, listen: false);
      
      List<UserModel> donors = await databaseService.findDonorsNearby(
        bloodType: _selectedBloodType,
        latitude: _currentPosition!.latitude,
        longitude: _currentPosition!.longitude,
      );

      setState(() {
        _donors = donors;
        _isLoading = false;
      });

      if (_donors.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No donors found in your area'),
            backgroundColor: AppTheme.warningOrange,
          ),
        );
      }
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Find Donors'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FadeInDown(
              child: const Text(
                'Select Blood Type',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            FadeInUp(
              delay: const Duration(milliseconds: 200),
              child: BloodTypeSelector(
                selectedType: _selectedBloodType,
                onChanged: (value) {
                  setState(() => _selectedBloodType = value);
                },
              ),
            ),
            
            const SizedBox(height: 24),
            
            FadeInUp(
              delay: const Duration(milliseconds: 300),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _searchDonors,
                  icon: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: AppTheme.whiteColor,
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(Icons.search),
                  label: Text(_isLoading ? 'Searching...' : 'Search Donors'),
                ),
              ),
            ),
            
            const SizedBox(height: 32),
            
            if (_donors.isNotEmpty) ...[
              FadeInLeft(
                child: Text(
                  'Found ${_donors.length} donor(s) within ${AppConstants.searchRadiusKm}km',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
            
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _donors.length,
              itemBuilder: (context, index) {
                return FadeInUp(
                  delay: Duration(milliseconds: 100 * index),
                  child: _buildDonorCard(_donors[index]),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDonorCard(UserModel donor) {
    double? distance;
    if (_currentPosition != null && donor.location != null) {
      final locationService = Provider.of<LocationService>(context, listen: false);
      distance = locationService.calculateDistance(
        _currentPosition!.latitude,
        _currentPosition!.longitude,
        donor.location!.latitude,
        donor.location!.longitude,
      );
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.whiteColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.primaryRed.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  donor.bloodType,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryRed,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          donor.fullName,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        if (donor.isVerified) ...[
                          const SizedBox(width: 8),
                          const Icon(
                            Icons.verified,
                            color: AppTheme.successGreen,
                            size: 20,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    if (distance != null)
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on,
                            size: 16,
                            color: AppTheme.textSecondary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${distance.toStringAsFixed(1)} km away',
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    if (donor.lastDonation != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Last donated: ${_formatDate(donor.lastDonation!)}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: donor.isAvailable
                      ? AppTheme.successGreen.withOpacity(0.1)
                      : AppTheme.textSecondary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  donor.isAvailable ? 'Available' : 'Unavailable',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: donor.isAvailable
                        ? AppTheme.successGreen
                        : AppTheme.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Replace the Row with contact buttons with this:

Row(
  children: [
    Expanded(
      child: OutlinedButton.icon(
        onPressed: () async {
          bool success = await CommunicationService.makePhoneCall(donor.phoneNumber);
          if (!success && mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Could not open phone app'),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        icon: const Icon(Icons.phone, size: 18),
        label: const Text('Call'),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppTheme.primaryRed,
          side: const BorderSide(color: AppTheme.primaryRed),
          padding: const EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    ),
    const SizedBox(width: 8),
    Expanded(
      child: ElevatedButton.icon(
        onPressed: () async {
          bool success = await CommunicationService.sendSMS(
            donor.phoneNumber,
            message: 'Hi, I need ${donor.bloodType} blood. Can you help?',
          );
          if (!success && mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Could not open SMS app'),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        icon: const Icon(Icons.message, size: 18),
        label: const Text('SMS'),
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    ),
    const SizedBox(width: 8),
    Expanded(
      child: ElevatedButton.icon(
        onPressed: () async {
          final chatService = Provider.of<ChatService>(context, listen: false);
          final authService = Provider.of<AuthService>(context, listen: false);
          
          User? currentUser = authService.currentUser;
          if (currentUser != null) {
            UserModel? userData = await authService.getUserData(currentUser.uid);
            
            String? chatId = await chatService.createChat(
              donorId: donor.uid,
              donorName: donor.fullName,
              recipientId: currentUser.uid,
              recipientName: userData?.fullName ?? 'User',
            );

            if (chatId != null && mounted) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ChatDetailScreen(
                    chatId: chatId,
                    otherPersonName: donor.fullName,
                    otherPersonId: donor.uid,
                  ),
                ),
              );
            }
          }
        },
        icon: const Icon(Icons.chat, size: 18),
        label: const Text('Chat'),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.successGreen,
          padding: const EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    ),
  ],
),
          
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final difference = DateTime.now().difference(date);
    if (difference.inDays < 30) {
      return '${difference.inDays} days ago';
    } else if (difference.inDays < 365) {
      return '${(difference.inDays / 30).floor()} months ago';
    } else {
      return '${(difference.inDays / 365).floor()} years ago';
    }
  }
}