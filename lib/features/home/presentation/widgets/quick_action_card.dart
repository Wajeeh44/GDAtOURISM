import 'package:flutter/material.dart';
import '../../data/models/quick_action_model.dart';

class QuickActionCard extends StatelessWidget {
  final QuickActionModel action;
  final VoidCallback onTap;

  const QuickActionCard({
    required this.action,
    required this.onTap,
    super.key,
  });

  IconData _getIconData(String key) {
    switch (key) {
      case 'map':
        return Icons.map_rounded;
      case 'weather':
        return Icons.wb_sunny_rounded;
      case 'emergency':
        return Icons.emergency_rounded;
      case 'hotel':
        return Icons.hotel_rounded;
      case 'hospital':
        return Icons.local_hospital_rounded;
      case 'restaurant':
        return Icons.restaurant_rounded;
      case 'petrol':
        return Icons.local_gas_station_rounded;
      case 'parking':
        return Icons.local_parking_rounded;
      default:
        return Icons.help_outline_rounded;
    }
  }

  Color _getIconColor(String key) {
    switch (key) {
      case 'map':
        return const Color(0xFF66BB6A); // Soft Green
      case 'weather':
        return const Color(0xFF0284C7); // Sky Blue
      case 'emergency':
        return const Color(0xFFDC2626); // Emergency Red
      case 'hotel':
        return const Color(0xFFD97706); // Amber
      case 'hospital':
        return const Color(0xFF0D9488); // Teal
      case 'restaurant':
        return const Color(0xFFDB2777); // Pink
      case 'petrol':
        return const Color(0xFF4F46E5); // Indigo
      case 'parking':
        return const Color(0xFF6B7280); // Gray
      default:
        return const Color(0xFF66BB6A);
    }
  }

  @override
  Widget build(BuildContext context) {
    final iconColor = _getIconColor(action.iconKey);
    final iconData = _getIconData(action.iconKey);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border.all(
            color: Colors.grey.shade100,
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                iconData,
                color: iconColor,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                action.title,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1E293B),
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
