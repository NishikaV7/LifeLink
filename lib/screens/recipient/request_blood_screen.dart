// ========================================
// REQUEST BLOOD SCREEN (DIAGNOSTIC VERSION)
// ========================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';
import '../../services/database_service.dart';
import '../../services/location_service.dart';
import '../../services/auth_service.dart';
import '../../services/smart_matching_service.dart';
import '../../models/blood_request_model.dart';
import '../../models/user_model.dart';
import '../../utils/theme.dart';
import '../../widgets/blood_type_selector.dart';
import '../../widgets/custom_textfield.dart';
import '../../widgets/custom_button.dart';
import '../recipient/match_results_screen.dart';

class RequestBloodScreen extends StatefulWidget {
  const RequestBloodScreen({Key? key}) : super(key: key);

  @override
  State<RequestBloodScreen> createState() => _RequestBloodScreenState();
}

class _RequestBloodScreenState extends State<RequestBloodScreen> {
  final _formKey = GlobalKey<FormState>();
  final _patientNameController = TextEditingController();
  final _hospitalNameController = TextEditingController();
  final _contactController = TextEditingController();
  final _additionalInfoController = TextEditingController();

  String _selectedBloodType = 'A+';
  String _urgencyLevel = 'urgent';
  bool _isLoading = false;
  Position? _currentPosition;
  String? _currentAddress;
  UserModel? _currentUser;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    await _getCurrentLocation();
    await _loadUserData();
  }

  Future<void> _getCurrentLocation() async {
    final locationService = Provider.of<LocationService>(context, listen: false);
    Position? position = await locationService.getCurrentLocation();
    
    if (position != null) {
      String address = await locationService.getAddressFromCoordinates(
        position.latitude,
        position.longitude,
      );
      
      setState(() {
        _currentPosition = position;
        _currentAddress = address;
      });
    }
  }

  Future<void> _loadUserData() async {
    final authService = Provider.of<AuthService>(context, listen: false);
    User? user = authService.currentUser;
    
    if (user != null) {
      UserModel? userData = await authService.getUserData(user.uid);
      setState(() {
        _currentUser = userData;
        _contactController.text = userData?.phoneNumber ?? '';
      });
    }
  }

  Future<void> _submitRequest() async {
    if (!_formKey.currentState!.validate()) return;

    if (_currentPosition == null || _currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to get location or user data')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final databaseService = Provider.of<DatabaseService>(context, listen: false);
      final smartMatching = SmartMatchingService();

      print('\n🔍 ========== DIAGNOSTIC START ==========');
      print('📍 Current Position: ${_currentPosition!.latitude}, ${_currentPosition!.longitude}');
      print('🩸 Blood Type Requested: $_selectedBloodType');
      print('🏥 Hospital Name Entered: ${_hospitalNameController.text.trim()}');

      // Create blood request
      BloodRequestModel request = BloodRequestModel(
        id: '',
        requesterId: _currentUser!.uid,
        requesterName: _currentUser!.fullName,
        bloodType: _selectedBloodType,
        urgencyLevel: _urgencyLevel,
        patientName: _patientNameController.text.trim(),
        hospitalName: _hospitalNameController.text.trim(),
        contactNumber: _contactController.text.trim(),
        location: GeoPoint(
          _currentPosition!.latitude,
          _currentPosition!.longitude,
        ),
        address: _currentAddress ?? '',
        additionalInfo: _additionalInfoController.text.trim(),
      );

      // Save request to Firestore
      String? requestId = await databaseService.createBloodRequest(request);
      print('✅ Request ID created: $requestId');

      if (requestId != null) {
        request = BloodRequestModel(
          id: requestId,
          requesterId: request.requesterId,
          requesterName: request.requesterName,
          bloodType: request.bloodType,
          urgencyLevel: request.urgencyLevel,
          patientName: request.patientName,
          hospitalName: request.hospitalName,
          contactNumber: request.contactNumber,
          location: request.location,
          address: request.address,
          additionalInfo: request.additionalInfo,
        );

        // 🔥 SMART MATCHING
        print('\n🔍 Starting Smart Matching...');
        Map<String, dynamic> matchResult = await smartMatching.findBloodMatch(
          request: request,
        );

        print('\n📊 Match Result:');
        print('  Success: ${matchResult['success']}');
        print('  Match Type: ${matchResult['matchType']}');
        print('  Message: ${matchResult['message']}');
        
        if (matchResult['hospitals'] != null) {
          print('  Hospitals Found: ${matchResult['hospitals'].length}');
        }
        if (matchResult['donors'] != null) {
          print('  Donors Found: ${matchResult['donors'].length}');
        }
        print('========== DIAGNOSTIC END ==========\n');

        setState(() => _isLoading = false);

        if (matchResult['success']) {
          String matchType = matchResult['matchType'];
          String message = matchResult['message'];

          _showSuccessDialog(matchType, message, matchResult);
        } else {
          _showNoMatchDialog();
        }
      }
    } catch (e) {
      print('❌ ERROR in _submitRequest: $e');
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  void _showSuccessDialog(String matchType, String message, Map<String, dynamic> matchResult) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(
              matchType == 'hospital' ? Icons.local_hospital : Icons.people,
              color: AppTheme.successGreen,
              size: 28,
            ),
            const SizedBox(width: 12),
            const Text('Match Found!'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message,
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: matchType == 'hospital'
                    ? AppTheme.successGreen.withOpacity(0.1)
                    : AppTheme.primaryRed.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    matchType == 'hospital' ? Icons.check_circle : Icons.notifications_active,
                    color: matchType == 'hospital' ? AppTheme.successGreen : AppTheme.primaryRed,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      matchType == 'hospital'
                          ? 'View hospital details and contact them directly'
                          : 'Chat with donors and coordinate donation',
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Go back to dashboard
            },
            child: const Text('Later'),
          ),
          ElevatedButton(
            onPressed: () {
              print('\n🚀 Navigating to MatchResultsScreen...');
              print('  Match Type: $matchType');
              print('  Hospitals: ${matchResult['hospitals']}');
              print('  Donors: ${matchResult['donors']}');
              print('  Blood Type: $_selectedBloodType');
              
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Go back to previous screen
              
              // Navigate to match results screen
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => MatchResultsScreen(
                    matchType: matchType,
                    hospitals: matchResult['hospitals'],
                    donors: matchResult['donors'],
                    bloodType: _selectedBloodType,
                  ),
                ),
              );
            },
            child: const Text('View Details'),
          ),
        ],
      ),
    );
  }

  void _showNoMatchDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.info_outline, color: AppTheme.warningOrange),
            SizedBox(width: 12),
            Text('No Match Found'),
          ],
        ),
        content: const Text(
          'No hospitals or donors are currently available in your area. We have saved your request and will notify you when a match is found.',
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Request Blood'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FadeInDown(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.warningOrange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppTheme.warningOrange.withOpacity(0.3),
                    ),
                  ),
                  child: Row(
                    children: const [
                      Icon(Icons.info_outline, color: AppTheme.warningOrange),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'We will check hospital stock first, then notify matching donors.',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 24),
              
              FadeInLeft(
                delay: const Duration(milliseconds: 200),
                child: const Text(
                  'Urgency Level',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ),
              
              const SizedBox(height: 12),
              
              FadeInUp(
                delay: const Duration(milliseconds: 300),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildUrgencyCard('critical', 'Critical', Colors.red),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildUrgencyCard('urgent', 'Urgent', AppTheme.warningOrange),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildUrgencyCard('normal', 'Normal', AppTheme.successGreen),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 24),
              
              FadeInLeft(
                delay: const Duration(milliseconds: 400),
                child: const Text(
                  'Blood Type Needed',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ),
              
              const SizedBox(height: 12),
              
              FadeInUp(
                delay: const Duration(milliseconds: 500),
                child: BloodTypeSelector(
                  selectedType: _selectedBloodType,
                  onChanged: (value) {
                    setState(() => _selectedBloodType = value);
                  },
                ),
              ),
              
              const SizedBox(height: 24),
              
              FadeInUp(
                delay: const Duration(milliseconds: 600),
                child: CustomTextField(
                  controller: _patientNameController,
                  label: 'Patient Name',
                  prefixIcon: Icons.person_outline,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter patient name';
                    }
                    return null;
                  },
                ),
              ),
              
              const SizedBox(height: 16),
              
              FadeInUp(
                delay: const Duration(milliseconds: 700),
                child: CustomTextField(
                  controller: _hospitalNameController,
                  label: 'Hospital Name',
                  prefixIcon: Icons.local_hospital_outlined,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter hospital name';
                    }
                    return null;
                  },
                ),
              ),
              
              const SizedBox(height: 16),
              
              FadeInUp(
                delay: const Duration(milliseconds: 800),
                child: CustomTextField(
                  controller: _contactController,
                  label: 'Contact Number',
                  prefixIcon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter contact number';
                    }
                    return null;
                  },
                ),
              ),
              
              const SizedBox(height: 16),
              
              FadeInUp(
                delay: const Duration(milliseconds: 900),
                child: CustomTextField(
                  controller: _additionalInfoController,
                  label: 'Additional Information (Optional)',
                  prefixIcon: Icons.notes_outlined,
                  maxLines: 3,
                ),
              ),
              
              const SizedBox(height: 16),
              
              if (_currentAddress != null)
                FadeInUp(
                  delay: const Duration(milliseconds: 1000),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.whiteColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE8E8E8)),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.location_on,
                          color: AppTheme.primaryRed,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Current Location',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _currentAddress!,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              
              const SizedBox(height: 32),
              
              FadeInUp(
                delay: const Duration(milliseconds: 1100),
                child: CustomButton(
                  text: _isLoading ? 'Matching...' : 'Send Request',
                  onPressed: _submitRequest,
                  isLoading: _isLoading,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUrgencyCard(String level, String label, Color color) {
    bool isSelected = _urgencyLevel == level;
    
    return GestureDetector(
      onTap: () => setState(() => _urgencyLevel = level),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? color : AppTheme.whiteColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? color : const Color(0xFFE8E8E8),
            width: 2,
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isSelected ? AppTheme.whiteColor : AppTheme.textPrimary,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _patientNameController.dispose();
    _hospitalNameController.dispose();
    _contactController.dispose();
    _additionalInfoController.dispose();
    super.dispose();
  }
}