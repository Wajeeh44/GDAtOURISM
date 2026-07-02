import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/home_provider.dart';
import '../../data/models/quick_action_model.dart';
import '../../data/models/weather_model.dart';
import '../widgets/region_selector.dart';

class ExploreScreen extends ConsumerWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final homeState = ref.watch(homeProvider);
    final homeNotifier = ref.read(homeProvider.notifier);
    final colorScheme = Theme.of(context).colorScheme;
    final visibleActions = homeState.quickActions
        .where(
          (action) =>
              action.iconKey != 'map' &&
              action.iconKey != 'weather' &&
              action.iconKey != 'emergency',
        )
        .toList();

    final regions = homeState.featuredRegions;
    final selectedRegion =
        homeState.selectedRegion ?? (regions.isNotEmpty ? regions.first : null);
    final currentWeather = homeState.currentWeather;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // ── Header ──────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Explore Galiyat',
                                style: TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w800,
                                  color: colorScheme.primary,
                                  letterSpacing: -0.5,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Services, weather & attractions',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: colorScheme.onSurface.withValues(alpha: 0.65),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (selectedRegion != null)
                          RegionSelector(
                            regions: regions,
                            selectedRegion: selectedRegion,
                            onRegionSelected: homeNotifier.selectRegion,
                            isDarkBackground: false,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // ── Section Title ────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                child: Row(
                  children: [
                    Icon(Icons.grid_view_rounded,
                        size: 18, color: colorScheme.onSurface),
                    const SizedBox(width: 8),
                    Text(
                      'Quick Services',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ── Quick Actions Grid ───────────────────────
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisExtent: 190,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final action = visibleActions[index];
                    return _ExploreActionCard(
                      action: action,
                      weather: action.iconKey == 'weather' ? currentWeather : null,
                      onTap: () => _handleAction(context, ref, action),
                    );
                  },
                  childCount: visibleActions.length,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Action Handler — Sab Buttons Functional ────────────────
  String _regionParam(WidgetRef ref) {
    final regionId = ref.read(homeProvider).selectedRegion?.id ?? 'nathia_gali';
    return 'region=$regionId';
  }

  void _handleAction(
      BuildContext context, WidgetRef ref, QuickActionModel action) {
    final region = _regionParam(ref);

    switch (action.iconKey) {
      case 'map':
        context.go('/explore/map?$region');
        break;

      case 'weather':
        context.go('/weather');
        break;

      case 'emergency':
        context.go('/explore/emergency');
        break;

      case 'hotel':
        context.go('/explore/map?category=hotel&$region');
        break;

      case 'hospital':
        context.go('/explore/map?category=hospital&$region');
        break;

      case 'restaurant':
        context.go('/explore/map?category=restaurant&$region');
        break;

      case 'petrol':
        context.go('/explore/map?category=fuel&$region');
        break;

      case 'parking':
        context.go('/explore/map?category=parking&$region');
        break;

      default:
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${action.title} — coming soon!'),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Theme.of(context).colorScheme.secondary,
          ),
        );
    }
  }

}

// ══════════════════════════════════════════════════════════════
// EXPLORE ACTION CARD — Enhanced Design
// ══════════════════════════════════════════════════════════════
class _ExploreActionCard extends StatelessWidget {
  final QuickActionModel action;
  final WeatherModel? weather;
  final VoidCallback onTap;

  const _ExploreActionCard({
    required this.action,
    this.weather,
    required this.onTap,
  });

  IconData _getIcon(String key) {
    switch (key) {
      case 'map':        return Icons.map_rounded;
      case 'weather':    return Icons.wb_sunny_rounded;
      case 'emergency':  return Icons.emergency_rounded;
      case 'hotel':      return Icons.hotel_rounded;
      case 'hospital':   return Icons.local_hospital_rounded;
      case 'restaurant': return Icons.restaurant_rounded;
      case 'petrol':     return Icons.local_gas_station_rounded;
      case 'parking':    return Icons.local_parking_rounded;
      default:           return Icons.help_outline_rounded;
    }
  }

  Color _getColor(String key) {
    switch (key) {
      case 'map':
      case 'hotel':
        return const Color(0xFF2B5748);
      case 'weather':
      case 'hospital':
        return const Color(0xFF618764);
      case 'emergency':
      case 'petrol':
        return const Color(0xFF273338);
      case 'restaurant':
      case 'parking':
        return const Color(0xFF9CB080);
      default:
        return const Color(0xFF618764);
    }
  }

  String _getSubtitle(String key) {
    switch (key) {
      case 'map':        return 'GDA Map Explorer';
      case 'weather':    return 'Live forecast';
      case 'emergency':  return 'Ambulance & rescue';
      case 'hotel':      return 'Find nearby hotels';
      case 'hospital':   return 'Medical centers';
      case 'restaurant': return 'Dining options';
      case 'petrol':     return 'Fuel stations';
      case 'parking':    return 'Parking spots';
      default:           return '';
    }
  }

  bool _navigatesToMap(String key) =>
      key == 'map' ||
      key == 'hotel' ||
      key == 'hospital' ||
      key == 'petrol' ||
      key == 'restaurant' ||
      key == 'parking';

  @override
  Widget build(BuildContext context) {
    final color = _getColor(action.iconKey);
    final icon = _getIcon(action.iconKey);
    final subtitle = _getSubtitle(action.iconKey);
    final goesToMap = _navigatesToMap(action.iconKey);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.08),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
            border: Border.all(
              color: color.withValues(alpha: 0.12),
              width: 1.5,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icon circle
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      color.withValues(alpha: 0.15),
                      color.withValues(alpha: 0.07),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 26),
              ),

              const Spacer(),

              // Title
              Text(
                action.title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF273338),
                  height: 1.2,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),

              // Subtitle
              Text(
                action.iconKey == 'weather' && weather != null
                    ? '${weather!.temperature.toStringAsFixed(0)}°C • ${weather!.condition}'
                    : subtitle,
                style: TextStyle(
                  fontSize: 11,
                  color: action.iconKey == 'weather' && weather != null
                      ? const Color(0xFF0277BD)
                      : Colors.grey.shade500,
                  fontWeight: action.iconKey == 'weather' && weather != null
                      ? FontWeight.w700
                      : FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),

              // Bottom indicator
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          goesToMap
                              ? Icons.map_outlined
                              : action.iconKey == 'weather'
                                  ? Icons.cloud_rounded
                                  : action.iconKey == 'emergency'
                                      ? Icons.warning_rounded
                                      : Icons.info_outline_rounded,
                          size: 10,
                          color: color,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          goesToMap
                              ? 'Map mein dekhein'
                              : action.iconKey == 'weather'
                                  ? 'Forecast dekhein'
                                  : action.iconKey == 'emergency'
                                      ? 'Helplines'
                                      : 'Info dekhein',
                          style: TextStyle(
                            fontSize: 9,
                            color: color,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
