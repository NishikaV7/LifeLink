// ========================================
// MATCH RESULTS SCREEN (FIXED - SHOW BOTH)
// ========================================

import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '../../models/hospital_model.dart';
import '../../models/user_model.dart';
import '../../services/chat_service.dart';
import '../../services/auth_service.dart';
import '../../services/communication_service.dart';
import '../../utils/theme.dart';
import '../chat/chat_detail_screen.dart';

class MatchResultsScreen extends StatelessWidget {
  final String matchType;
  final List<HospitalModel>? hospitals;
  final List<UserModel>? donors;
  final String bloodType;

  const MatchResultsScreen({
    Key? key,
    required this.matchType,
    this.hospitals,
    this.donors,
    required this.bloodType,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Match Results'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ✅ SUCCESS HEADER
            _buildSuccessHeader(),
            
            const SizedBox(height: 32),
            
            // ✅ HOSPITAL RESULTS (IF AVAILABLE)
            if (hospitals != null && hospitals!.isNotEmpty) ...[
              _buildSectionHeader(
                icon: Icons.local_hospital,
                title: 'Hospitals with Blood Stock',
                subtitle: '${hospitals!.length} hospital(s) have blood available',
                color: AppTheme.successGreen,
              ),
              const SizedBox(height: 16),
              ...hospitals!.asMap().entries.map((entry) {
                return FadeInUp(
                  delay: Duration(milliseconds: 200 + (entry.key * 100)),
                  child: _buildHospitalCard(context, entry.value, entry.key + 1),
                );
              }).toList(),
              const SizedBox(height: 32),
            ],
            
            // ✅ DONOR RESULTS (IF AVAILABLE)
            if (donors != null && donors!.isNotEmpty) ...[
              _buildSectionHeader(
                icon: Icons.people,
                title: 'Available Donors',
                subtitle: '${donors!.length} compatible donor(s) nearby',
                color: AppTheme.primaryRed,
              ),
              const SizedBox(height: 8),
              const Text(
                'Start a chat to request donation. Donors will be asked if they\'re willing to donate.',
                style: TextStyle(
                  fontSize: 13,
                  color: AppTheme.textSecondary,
                  fontStyle: FontStyle.italic,
                ),
              ),
              const SizedBox(height: 16),
              ...donors!.asMap().entries.map((entry) {
                return FadeInUp(
                  delay: Duration(milliseconds: 200 + (entry.key * 100)),
                  child: _buildDonorCard(context, entry.value, entry.key + 1),
                );
              }).toList(),
            ],
          ],
        ),
      ),
    );
  }

  // ========================================
  // SUCCESS HEADER
  // ========================================
  Widget _buildSuccessHeader() {
    // Determine header color based on what's available
    Color headerColor;
    IconData headerIcon;
    String headerTitle;
    String headerMessage;

    if (hospitals != null && hospitals!.isNotEmpty && donors != null && donors!.isNotEmpty) {
      headerColor = AppTheme.successGreen;
      headerIcon = Icons.check_circle;
      headerTitle = '✅ Multiple Options Found!';
      headerMessage = 'Blood available in hospitals and donors are ready to help';
    } else if (hospitals != null && hospitals!.isNotEmpty) {
      headerColor = AppTheme.successGreen;
      headerIcon = Icons.local_hospital;
      headerTitle = '✅ Hospital Stock Available!';
      headerMessage = '${hospitals!.length} hospital(s) have $bloodType blood';
    } else {
      headerColor = AppTheme.primaryRed;
      headerIcon = Icons.people;
      headerTitle = '✅ Donors Found!';
      headerMessage = '${donors?.length ?? 0} compatible donor(s) nearby';
    }

    return FadeInDown(
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [headerColor, headerColor.withOpacity(0.7)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: headerColor.withOpacity(0.3),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(headerIcon, color: Colors.white, size: 64),
            const SizedBox(height: 16),
            Text(
              headerTitle,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              headerMessage,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.bloodtype, color: Colors.white, size: 24),
                  const SizedBox(width: 8),
                  Text(
                    bloodType,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ========================================
  // SECTION HEADER
  // ========================================
  Widget _buildSectionHeader({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
  }) {
    return FadeInLeft(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3), width: 2),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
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
      ),
    );
  }

  // ========================================
  // HOSPITAL CARD (WITH STOCK VISIBILITY)
  // ========================================
  Widget _buildHospitalCard(BuildContext context, HospitalModel hospital, int rank) {
    int unitsAvailable = hospital.bloodStock[bloodType] ?? 0;
    
    Color stockColor;
    String stockStatus;
    
    if (unitsAvailable > 10) {
      stockColor = AppTheme.successGreen;
      stockStatus = 'Good Stock';
    } else if (unitsAvailable > 5) {
      stockColor = AppTheme.warningOrange;
      stockStatus = 'Limited Stock';
    } else {
      stockColor = Colors.red;
      stockStatus = 'Low Stock';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppTheme.whiteColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: stockColor.withOpacity(0.3), width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: stockColor.withOpacity(0.1),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
            ),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: stockColor,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '#$rank',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                const Icon(Icons.local_hospital, color: AppTheme.successGreen, size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        hospital.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      Text(
                        stockStatus,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: stockColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Blood Stock Display
          Container(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.bloodtype, color: stockColor, size: 28),
                    const SizedBox(width: 8),
                    Text(
                      '$bloodType Blood',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: stockColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: stockColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: stockColor.withOpacity(0.3)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '$unitsAvailable',
                        style: TextStyle(
                          fontSize: 42,
                          fontWeight: FontWeight.bold,
                          color: stockColor,
                          height: 1,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'UNITS',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: stockColor,
                            ),
                          ),
                          Text(
                            'available',
                            style: TextStyle(
                              fontSize: 11,
                              color: stockColor.withOpacity(0.7),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Details
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(Icons.location_on, size: 16, color: AppTheme.textSecondary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        hospital.address,
                        style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.phone, size: 16, color: AppTheme.textSecondary),
                    const SizedBox(width: 8),
                    Text(
                      hospital.phoneNumber,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Action Buttons
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.backgroundColor,
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(14)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      bool success = await CommunicationService.makePhoneCall(
                        hospital.phoneNumber,
                      );
                      if (!success && context.mounted) {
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
                      foregroundColor: stockColor,
                      side: BorderSide(color: stockColor, width: 2),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      bool success = await CommunicationService.openMaps(
                        hospital.location.latitude,
                        hospital.location.longitude,
                      );
                      if (!success && context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Could not open maps'),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.directions, size: 18),
                    label: const Text('Directions'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: stockColor,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ========================================
  // DONOR CARD (CHAT ONLY)
  // ========================================
  Widget _buildDonorCard(BuildContext context, UserModel donor, int rank) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.whiteColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.primaryRed.withOpacity(0.2), width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              // Rank
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppTheme.primaryRed,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '#$rank',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              
              // Blood Type
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.primaryRed.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  donor.bloodType,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryRed,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              
              // Donor Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            donor.fullName,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textPrimary,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (donor.isVerified) ...[
                          const SizedBox(width: 6),
                          const Icon(
                            Icons.verified,
                            color: AppTheme.successGreen,
                            size: 16,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.favorite, size: 12, color: AppTheme.textSecondary),
                        const SizedBox(width: 4),
                        Text(
                          '${donor.totalDonations} donation${donor.totalDonations != 1 ? 's' : ''}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              
              // Available Badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.successGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Available',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.successGreen,
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Chat Button Only
          SizedBox(
            width: double.infinity,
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

                  if (chatId != null && context.mounted) {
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
              label: const Text('Start Chat & Request Donation'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryRed,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}