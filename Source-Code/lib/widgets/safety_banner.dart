import 'package:flutter/material.dart';
import '../core/constants/safety_constants.dart';

class SafetyBanner extends StatelessWidget {
  final String message;
  final bool compact;

  const SafetyBanner({
    super.key,
    required this.message,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 10 : 14,
        vertical: compact ? 8 : 10,
      ),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF3A1A1D) : AppColors.softRed,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? const Color(0xFFEF5350) : AppColors.emergencyRed.withValues(alpha: 0.45),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.warning_amber_rounded,
            size: compact ? 18 : 20,
            color: isDark ? const Color(0xFFFF8A80) : AppColors.emergencyRedDark,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontSize: compact ? 11.5 : 12.2,
                height: 1.35,
                fontWeight: FontWeight.w500,
                color: isDark ? const Color(0xFFFFCDD2) : AppColors.emergencyRedDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
