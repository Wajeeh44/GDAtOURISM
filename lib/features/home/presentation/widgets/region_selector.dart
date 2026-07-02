import 'package:flutter/material.dart';
import '../../data/models/region_model.dart';

class RegionSelector extends StatelessWidget {
  final List<RegionModel> regions;
  final RegionModel? selectedRegion;
  final Function(RegionModel) onRegionSelected;
  final bool isDarkBackground;

  const RegionSelector({
    required this.regions,
    required this.selectedRegion,
    required this.onRegionSelected,
    this.isDarkBackground = true,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showRegionSelector(context),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isDarkBackground 
              ? Colors.white.withOpacity(0.2)
              : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDarkBackground 
                ? Colors.white.withOpacity(0.3)
                : Colors.grey.shade300,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.location_on_rounded,
              color: isDarkBackground ? Colors.white70 : const Color(0xFF66BB6A),
              size: 16,
            ),
            const SizedBox(width: 6),
            Text(
              selectedRegion?.name ?? 'Select Region',
              style: TextStyle(
                color: isDarkBackground ? Colors.white : const Color(0xFF1E293B),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              color: isDarkBackground ? Colors.white70 : Colors.grey.shade600,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }

  void _showRegionSelector(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 20),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                'Select Region',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
              ),
            ),
            const SizedBox(height: 16),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: regions.length,
              separatorBuilder: (context, index) => Divider(
                color: Colors.grey.shade200,
                height: 1,
              ),
              itemBuilder: (context, index) {
                final region = regions[index];
                final isSelected = selectedRegion?.id == region.id;
                return ListTile(
                  onTap: () {
                    onRegionSelected(region);
                    Navigator.pop(context);
                  },
                  leading: CircleAvatar(
                    radius: 20,
                    backgroundImage: NetworkImage(region.imageUrl),
                  ),
                  title: Text(
                    region.name,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: isSelected ? const Color(0xFF66BB6A) : const Color(0xFF1E293B),
                    ),
                  ),
                  subtitle: Text(
                    region.shortDescription,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: isSelected
                      ? const Icon(Icons.check_circle_rounded, color: Color(0xFF66BB6A))
                      : null,
                );
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
