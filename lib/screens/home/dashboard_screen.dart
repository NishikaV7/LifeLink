// ========================================
// DASHBOARD SCREEN (FIXED - REAL-TIME STATS)
// ========================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:animate_do/animate_do.dart';
import '../../services/auth_service.dart';
import '../../services/database_service.dart';
import '../../services/notification_service.dart';
import '../../models/user_model.dart';
import '../../models/blood_request_model.dart';
import '../../utils/theme.dart';
import '../donor/find_donors_screen.dart';
import '../hospital/hospital_stock_screen.dart';
import '../profile/profile_screen.dart';
import '../recipient/request_blood_screen.dart';
import '../chat/chat_list_screen.dart';
import '../donation/donation_history_screen.dart';
import '../notification/notification_screen.dart';
import '../auth/login_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  void initState() {
    super.initState();
    _updateFCMToken();
  }

  Future<void> _updateFCMToken() async {
    final authService = Provider.of<AuthService>(context, listen: false);
    final notificationService = Provider.of<NotificationService>(context, listen: false);
    
    User? user = authService.currentUser;
    if (user != null) {
      await notificationService.updateUserToken(user.uid);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context, listen: false);
    final notificationService = Provider.of<NotificationService>(context, listen: false);
    final currentUserId = authService.currentUser?.uid ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          // Notification Badge
          StreamBuilder<int>(
            stream: notificationService.getUnreadNotificationCount(currentUserId),
            builder: (context, snapshot) {
              int unreadCount = snapshot.data ?? 0;
              
              return Stack(
                children: [
                  IconButton(
                    icon: const Icon(Icons.notifications_outlined),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const NotificationScreen(),
                        ),
                      );
                    },
                  ),
                  if (unreadCount > 0)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 16,
                          minHeight: 16,
                        ),
                        child: Text(
                          unreadCount > 9 ? '9+' : unreadCount.toString(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _handleLogout,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ✅ REAL-TIME USER STATS
            StreamBuilder<DocumentSnapshot>(
              stream: _firestore.collection('users').doc(currentUserId).snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                
                if (!snapshot.data!.exists) {
                  return const Center(child: Text('User data not found'));
                }
                
                UserModel currentUser = UserModel.fromMap(
                  snapshot.data!.data() as Map<String, dynamic>,
                );
                
                return FadeInDown(
                  child: _buildUserStatsCard(currentUser, currentUserId),
                );
              },
            ),
            
            const SizedBox(height: 24),
            
            FadeInLeft(
              delay: const Duration(milliseconds: 200),
              child: const Text(
                'Quick Actions',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            FadeInUp(
              delay: const Duration(milliseconds: 300),
              child: _buildQuickActions(),
            ),
            
            const SizedBox(height: 24),
            
            FadeInLeft(
              delay: const Duration(milliseconds: 400),
              child: const Text(
                'Recent Blood Requests',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            FadeInUp(
              delay: const Duration(milliseconds: 500),
              child: _buildRecentRequests(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUserStatsCard(UserModel currentUser, String userId) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.primaryRed, AppTheme.secondaryRed],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryRed.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.person,
                  color: AppTheme.whiteColor,
                  size: 32,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      currentUser.fullName,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.whiteColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.whiteColor,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            currentUser.bloodType,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primaryRed,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            currentUser.role.toUpperCase(),
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.whiteColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (currentUser.isVerified)
                const Icon(
                  Icons.verified,
                  color: AppTheme.whiteColor,
                  size: 24,
                ),
            ],
          ),
          const SizedBox(height: 24),
          
          // ✅ FIXED: Real-time stats with proper labels
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem(
                'My Donations',
                '${currentUser.totalDonations}',
                Icons.favorite,
              ),
              // ✅ FIXED: Total lives saved across entire app (real-time)
              StreamBuilder<QuerySnapshot>(
                stream: _firestore
                    .collection('donation_history')
                    .where('status', isEqualTo: 'completed')
                    .snapshots(),
                builder: (context, snapshot) {
                  int totalDonations = snapshot.hasData ? snapshot.data!.docs.length : 0;
                  int livesSaved = totalDonations * 3;
                  
                  return _buildStatItem(
                    'Lives Saved',
                    '$livesSaved',
                    Icons.people,
                  );
                },
              ),
              _buildStatItem(
                'Status',
                currentUser.isAvailable ? 'Active' : 'Inactive',
                Icons.circle,
              ),
            ],
          ),
          
          const SizedBox(height: 12),
          
          // ✅ NEW: Total donations label
          Center(
            child: Text(
              'Lives saved by entire LifeLink community',
              style: TextStyle(
                fontSize: 11,
                color: AppTheme.whiteColor.withOpacity(0.7),
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: AppTheme.whiteColor, size: 28),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: AppTheme.whiteColor,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: AppTheme.whiteColor,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildQuickActions() {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      children: [
        _buildActionCard(
          'Find Donors',
          Icons.search,
          AppTheme.primaryRed,
          () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const FindDonorsScreen()),
          ),
        ),
        _buildActionCard(
          'Request Blood',
          Icons.bloodtype,
          AppTheme.secondaryRed,
          () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const RequestBloodScreen()),
          ),
        ),
        _buildActionCard(
          'Hospital Stock',
          Icons.local_hospital,
          AppTheme.successGreen,
          () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const HospitalStockScreen()),
          ),
        ),
        _buildActionCard(
          'My Profile',
          Icons.person,
          AppTheme.warningOrange,
          () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const ProfileScreen()),
          ),
        ),
        _buildActionCard(
          'Messages',
          Icons.chat,
          Colors.blue,
          () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const ChatListScreen()),
          ),
        ),
        _buildActionCard(
          'Donation History',
          Icons.history,
          Colors.purple,
          () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const DonationHistoryScreen()),
          ),
        ),
      ],
    );
  }

  Widget _buildActionCard(
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.whiteColor,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 36),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentRequests() {
    final databaseService = Provider.of<DatabaseService>(context, listen: false);
    
    return StreamBuilder<List<BloodRequestModel>>(
      stream: databaseService.getActiveBloodRequests(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: AppTheme.whiteColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Center(
              child: Text(
                'No active requests',
                style: TextStyle(color: AppTheme.textSecondary),
              ),
            ),
          );
        }

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: snapshot.data!.length > 3 ? 3 : snapshot.data!.length,
          itemBuilder: (context, index) {
            return _buildRequestCard(snapshot.data![index]);
          },
        );
      },
    );
  }

  Widget _buildRequestCard(BloodRequestModel request) {
    Color urgencyColor;
    switch (request.urgencyLevel) {
      case 'critical':
        urgencyColor = Colors.red;
        break;
      case 'urgent':
        urgencyColor = AppTheme.warningOrange;
        break;
      default:
        urgencyColor = AppTheme.successGreen;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.whiteColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: urgencyColor.withOpacity(0.3)),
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
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: urgencyColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              request.bloodType,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: urgencyColor,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  request.patientName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  request.hospitalName,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.access_time, size: 14, color: urgencyColor),
                    const SizedBox(width: 4),
                    Text(
                      request.urgencyLevel.toUpperCase(),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: urgencyColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_ios, color: AppTheme.textSecondary, size: 16),
        ],
      ),
    );
  }

  Future<void> _handleLogout() async {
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
      final authService = Provider.of<AuthService>(context, listen: false);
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