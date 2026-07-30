// ========================================
// BLOOD TYPE SELECTOR WIDGET
// ========================================

import 'package:flutter/material.dart';
import '../utils/theme.dart';
import '../utils/constants.dart';

class BloodTypeSelector extends StatelessWidget {
  final String selectedType;
  final Function(String) onChanged;

  const BloodTypeSelector({
    Key? key,
    required this.selectedType,
    required this.onChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1,
      ),
      itemCount: AppConstants.bloodTypes.length,
      itemBuilder: (context, index) {
        String bloodType = AppConstants.bloodTypes[index];
        bool isSelected = selectedType == bloodType;
        
        return GestureDetector(
          onTap: () => onChanged(bloodType),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              color: isSelected ? AppTheme.primaryRed : AppTheme.whiteColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected ? AppTheme.primaryRed : const Color(0xFFE8E8E8),
                width: 2,
              ),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: AppTheme.primaryRed.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : [],
            ),
            child: Center(
              child: Text(
                bloodType,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isSelected ? AppTheme.whiteColor : AppTheme.textPrimary,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}