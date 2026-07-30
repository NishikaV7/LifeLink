// ========================================
// PROFILE SCREEN (UPDATED - REAL-TIME)
// ========================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:geolocator/geolocator.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/auth_service.dart';
import '../../services/location_service.dart';
import '../../services/donation_service.dart';
import '../../models/user_model.dart';
import '../../utils/theme.dart';
import '../../widgets/custom_button.dart';
import '../auth/login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isLoading = false;
  Map<String, dynamic>? _eligibilityInfo;

  @override
  void initState() {
    super.initState();
    _checkEligibility();
  }

  Future<void> _checkEligibility() async {
    final authService = Provider.of<AuthService>(context, listen: false);
    final donationService = Provider.of<DonationService>(context, listen: false);
    
    User? user = authService.currentUser;
    if (user != null) {
      Map<String, dynamic> eligibility = await donationService.checkDonationEligibility(user.uid);
      setState(() {
        _eligibilityInfo = eligibility;
      });
    }
  }

  Future<void> _toggleAvailability(UserModel currentUser) async {
    setState(() => _isLoading = true);

    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      await authService.updateUserData(currentUser.uid, {
        'isAvailable': !currentUser.isAvailable,
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            !currentUser.isAvailable
                ? 'You are now available for donation'
                : 'You are now unavailable',
          ),
          backgroundColor: AppTheme.successGreen,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _updateLocation(String userId) async {
    setState(() => _isLoading = true);

    try {
      final locationService = Provider.of<LocationService>(context, listen: false);
      Position? position = await locationService.getCurrentLocation();

      if (position != null) {
        final authService = Provider.of<AuthService>(context, listen: false);
        await authService.updateUserData(userId, {
          'location': GeoPoint(position.latitude, position.longitude),
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Location updated successfully'),
            backgroundColor: AppTheme.successGreen,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context, listen: false);
    final currentUserId = authService.currentUser?.uid ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(currentUserId)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.data!.exists) {
            return const Center(child: Text('User not found'));
          }

          UserModel currentUser = UserModel.fromMap(
            snapshot.data!.data() as Map<String, dynamic>,
          );

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                FadeInDown(
                  child: _buildProfileHeader(currentUser),
                ),
                
                const SizedBox(height: 24),
                
                // ✅ ELIGIBILITY CARD (NEW)
                if (currentUser.role == 'donor' || currentUser.role == 'both')
                  FadeInLeft(
                    delay: const Duration(milliseconds: 100),
                    child: _buildEligibilityCard(),
                  ),
                
                if (currentUser.role == 'donor' || currentUser.role == 'both')
                  const SizedBox(height: 12),
                
                FadeInLeft(
                  delay: const Duration(milliseconds: 200),
                  child: _buildInfoCard('Email', currentUser.email, Icons.email_outlined),
                ),
                
                const SizedBox(height: 12),
                
                FadeInRight(
                  delay: const Duration(milliseconds: 300),
                  child: _buildInfoCard('Phone', currentUser.phoneNumber, Icons.phone_outlined),
                ),
                
                const SizedBox(height: 12),
                
                FadeInLeft(
                  delay: const Duration(milliseconds: 400),
                  child: _buildInfoCard('Role', currentUser.role.toUpperCase(), Icons.person_outline),
                ),
                
                const SizedBox(height: 12),
                
                FadeInRight(
                  delay: const Duration(milliseconds: 500),
                  child: _buildInfoCard('Gender', currentUser.gender.toUpperCase(), Icons.info_outline),
                ),
                
                const SizedBox(height: 12),
                
                FadeInLeft(
                  delay: const Duration(milliseconds: 600),
                  child: _buildInfoCard('Total Donations', currentUser.totalDonations.toString(), Icons.favorite_outline),
                ),
                
                const SizedBox(height: 24),
                
                FadeInUp(
                  delay: const Duration(milliseconds: 700),
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppTheme.whiteColor,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: SwitchListTile(
                      title: const Text('Available for Donation'),
                      subtitle: Text(
                        currentUser.isAvailable
                            ? 'You will receive blood requests'
                            : 'You won\'t receive requests',
                      ),
                      value: currentUser.isAvailable,
                      onChanged: _isLoading ? null : (value) => _toggleAvailability(currentUser),
                      activeColor: AppTheme.primaryRed,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                
                const SizedBox(height: 16),
                
                FadeInUp(
                  delay: const Duration(milliseconds: 800),
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppTheme.whiteColor,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: ListTile(
                      leading: const Icon(Icons.location_on, color: AppTheme.primaryRed),
                      title: const Text('Update Location'),
                      subtitle: const Text('Update your current location'),
                      trailing: _isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: _isLoading ? null : () => _updateLocation(currentUser.uid),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                
                const SizedBox(height: 32),
                
                FadeInUp(
                  delay: const Duration(milliseconds: 900),
                  child: CustomButton(
                    text: 'Logout',
                    onPressed: () => _handleLogout(authService),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildProfileHeader(UserModel currentUser) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.primaryRed, AppTheme.secondaryRed],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: AppTheme.whiteColor,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.person,
              size: 60,
              color: AppTheme.primaryRed,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            currentUser.fullName,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppTheme.whiteColor,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: AppTheme.whiteColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  currentUser.bloodType,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryRed,
                  ),
                ),
              ),
              if (currentUser.isVerified) ...[
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: AppTheme.whiteColor,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.verified,
                    color: AppTheme.successGreen,
                    size: 20,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  // ✅ NEW: ELIGIBILITY CARD
  Widget _buildEligibilityCard() {
    if (_eligibilityInfo == null) {
      return const SizedBox.shrink();
    }

    bool isEligible = _eligibilityInfo!['eligible'];
    String reason = _eligibilityInfo!['reason'];
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isEligible 
            ? AppTheme.successGreen.withOpacity(0.1)
            : AppTheme.warningOrange.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isEligible 
              ? AppTheme.successGreen
              : AppTheme.warningOrange,
        ),
      ),
      child: Row(
        children: [
          Icon(
            isEligible ? Icons.check_circle : Icons.schedule,
            color: isEligible ? AppTheme.successGreen : AppTheme.warningOrange,
            size: 32,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isEligible ? 'Eligible to Donate' : 'Not Eligible Yet',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isEligible ? AppTheme.successGreen : AppTheme.warningOrange,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  reason,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.whiteColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.primaryRed),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.textSecondary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _handleLogout(AuthService authService) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await authService.signOut();
      
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const LoginScreen()),
          (route) => false,
        );
      }
    }
  }
}