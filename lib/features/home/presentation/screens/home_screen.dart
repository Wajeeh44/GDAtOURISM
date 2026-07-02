import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/home_provider.dart';
import '../../data/models/quick_action_model.dart';
import '../widgets/quick_action_card.dart';
import '../widgets/current_weather_card.dart';
import '../widgets/attraction_card.dart';
import '../widgets/travel_alert_card.dart';
import '../widgets/shimmer_loading.dart';
import '../widgets/error_view.dart';
import '../widgets/region_selector.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final homeState = ref.watch(homeProvider);
    final homeNotifier = ref.read(homeProvider.notifier);
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        toolbarHeight: 65,
        leading: Container(
          margin: const EdgeInsets.only(left: 14),
          child: SizedBox(
            width: 42,
            height: 42,
            child: ClipOval(
              child: Image.asset(
                'assets/images/gda_logo.png',
                fit: BoxFit.cover,
              ),
            ),
          ),
        ),
        title: const FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'GDA TOURISM',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 18,
                  letterSpacing: 1.0,
                  color: Colors.white,
                ),
              ),
              Text(
                'Galiyat Development Authority',
                style: TextStyle(
                  fontWeight: FontWeight.w400,
                  fontSize: 10,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.admin_panel_settings_rounded, color: Colors.white),
            onPressed: () => context.go('/admin'),
          ),
          IconButton(
            icon: const Icon(Icons.notifications_active_outlined, color: Colors.white),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Notifications screen is under construction.'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
          ),
          GestureDetector(
            onTap: () => context.go('/profile'),
            child: const Padding(
              padding: EdgeInsets.only(right: 14, left: 4),
              child: CircleAvatar(
                radius: 18,
                backgroundColor: Colors.white24,
                child: Icon(Icons.person_rounded, color: Colors.white, size: 20),
              ),
            ),
          ),
        ],
        elevation: 0,
        centerTitle: false,
      ),
      body: RefreshIndicator(
        onRefresh: homeNotifier.refreshData,
        color: colorScheme.primary,
        backgroundColor: Colors.white,
        child: _buildHomeContent(context, homeState, homeNotifier),
      ),
    );
  }

  Widget _buildHomeContent(BuildContext context, homeState, homeNotifier) {
    final colorScheme = Theme.of(context).colorScheme;

    if (homeState.isLoading && homeState.featuredRegions.isEmpty) {
      return const ShimmerLoading();
    }

    if (homeState.errorMessage != null && homeState.featuredRegions.isEmpty) {
      return ErrorView(
        errorMessage: homeState.errorMessage!,
        onRetry: homeNotifier.loadHomeData,
      );
    }

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Short Welcome Text
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
            child: const Text(
              'Explore Galiyat',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: Color(0xFF2B5748),
                letterSpacing: -0.5,
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image Carousel
                const AutoSlidingCarousel(),
                const SizedBox(height: 24),

                // Current Weather Section
                LayoutBuilder(
                  builder: (context, constraints) {
                    if (constraints.maxWidth < 360) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Current Weather',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: colorScheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Align(
                            alignment: Alignment.centerRight,
                            child: RegionSelector(
                              regions: homeState.featuredRegions,
                              selectedRegion: homeState.selectedRegion,
                              onRegionSelected: (region) => homeNotifier.selectRegion(region),
                              isDarkBackground: false,
                            ),
                          ),
                        ],
                      );
                    }

                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Current Weather',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: colorScheme.onSurface,
                          ),
                        ),
                        RegionSelector(
                          regions: homeState.featuredRegions,
                          selectedRegion: homeState.selectedRegion,
                          onRegionSelected: (region) => homeNotifier.selectRegion(region),
                          isDarkBackground: false,
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 12),
                GestureDetector(
                  onTap: () => context.go('/weather'),
                  child: CurrentWeatherCard(
                    weather: homeState.currentWeather,
                    onViewForecast: () => context.go('/weather'),
                    selectedRegion: homeState.selectedRegion,
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Hotels Section
                Text(
                  'Hotels',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 12),
                RegionSelector(
                  regions: homeState.featuredRegions,
                  selectedRegion: homeState.selectedRegion,
                  onRegionSelected: (region) => homeNotifier.selectRegion(region),
                  isDarkBackground: false,
                ),
                const SizedBox(height: 16),
                if (homeState.selectedRegion != null) ...[
                  _HotelsSection(
                    regionName: homeState.selectedRegion!.name,
                    hotels: homeState.selectedRegion!.hotels,
                  ),
                ],
                const SizedBox(height: 24),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Popular Attractions (moved below Hotels)
                Text(
                  'Popular Attractions',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),

          SizedBox(
            height: 185,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.only(left: 16, right: 8),
              itemCount: homeState.attractions.length,
              itemBuilder: (context, index) {
                final attraction = homeState.attractions[index];
                return AttractionCard(
                  attraction: attraction,
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Opening track info for ${attraction.name}.'),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 24),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Travel Alerts
                if (homeState.travelAlerts.isNotEmpty) ...[
                  const Text(
                    'Active Travel Alerts',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...homeState.travelAlerts.map(
                    (alert) => TravelAlertCard(
                      alert: alert,
                      onTap: () {
                        _showAlertDetails(context, alert.title, alert.message);
                      },
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
                const SizedBox(height: 36),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showAlertDetails(BuildContext context, String title, String msg) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        content: Text(msg),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Dismiss', style: TextStyle(color: Color(0xFF66BB6A))),
          ),
        ],
      ),
    );
  }
}

class WelcomeSection extends StatelessWidget {
  const WelcomeSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Welcome to Galiyat Tourism Guide',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: Color(0xFF0D2B63),
              letterSpacing: -0.5,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Discover GDA Regions, Weather Updates, Tourist Attractions and Emergency Services',
            style: TextStyle(
              fontSize: 13,
              color: Color(0xFF475569),
              height: 1.4,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class AutoSlidingCarousel extends ConsumerStatefulWidget {
  const AutoSlidingCarousel({super.key});

  @override
  ConsumerState<AutoSlidingCarousel> createState() => _AutoSlidingCarouselState();
}

class _AutoSlidingCarouselState extends ConsumerState<AutoSlidingCarousel> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  Timer? _timer;

  final List<Map<String, String>> _banners = [
    {
      'title': 'Queen of Hills - Murree',
      'region': 'Murree',
      'url': 'https://images.unsplash.com/photo-1464822759023-fed622ff2c3b?w=800&auto=format&fit=crop&q=80'
    },
    {
      'title': 'Scenic Nathia Gali',
      'region': 'Nathia Gali',
      'url': 'https://images.unsplash.com/photo-1626082927389-6cd097cdc6ec?w=800&auto=format&fit=crop&q=80'
    },
    {
      'title': 'Ayubia National Park',
      'region': 'Ayubia',
      'url': 'https://images.unsplash.com/photo-1589979482837-e74f2e145060?w=800&auto=format&fit=crop&q=80'
    },
    {
      'title': 'Serene Thandiani',
      'region': 'Thandiani',
      'url': 'https://images.unsplash.com/photo-1470071459604-3b5ec3a7fe05?w=800&auto=format&fit=crop&q=80'
    },
    {
      'title': 'Patriata Chairlift',
      'region': 'Patriata (New Murree)',
      'url': 'https://images.unsplash.com/photo-1464278533981-50106e6176b1?w=800&auto=format&fit=crop&q=80'
    },
  ];

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 4), (Timer timer) {
      if (_currentPage < _banners.length - 1) {
        _currentPage++;
      } else {
        _currentPage = 0;
      }
      if (_pageController.hasClients) {
        _pageController.animateToPage(
          _currentPage,
          duration: const Duration(milliseconds: 800),
          curve: Curves.easeInOutCubic,
        );
      }
    });
  }

  void _showRegionDetails(BuildContext context, String regionName) {
    final homeState = ref.read(homeProvider);
    final region = homeState.featuredRegions.firstWhere(
      (r) => r.name.toLowerCase() == regionName.toLowerCase(),
      orElse: () => homeState.featuredRegions.first,
    );

    context.go('/region/${region.id}');
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 180,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: PageView.builder(
              controller: _pageController,
              onPageChanged: (int index) {
                setState(() {
                  _currentPage = index;
                });
              },
              itemCount: _banners.length,
              itemBuilder: (context, index) {
                final banner = _banners[index];
                return GestureDetector(
                  onTap: () => _showRegionDetails(context, banner['region']!),
                  child: Stack(
                    children: [
                      Image.network(
                        banner['url']!,
                        width: double.infinity,
                        height: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: Colors.grey.shade300,
                            child: const Icon(Icons.broken_image_rounded, size: 40),
                          );
                        },
                      ),
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.black.withValues(alpha: 0.65),
                              Colors.transparent,
                            ],
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 16,
                        left: 16,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFD4AF37),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                banner['region']!.toUpperCase(),
                                style: const TextStyle(
                                  color: Colors.black,
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              banner['title']!,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            _banners.length,
            (index) => AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              height: 6,
              width: _currentPage == index ? 20 : 6,
              decoration: BoxDecoration(
                color: _currentPage == index ? const Color(0xFF0D2B63) : Colors.grey.shade300,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _HotelsSection extends StatefulWidget {
  final String regionName;
  final List<String> hotels;

  const _HotelsSection({
    required this.regionName,
    required this.hotels,
  });

  @override
  State<_HotelsSection> createState() => _HotelsSectionState();
}

class _HotelsSectionState extends State<_HotelsSection> {
  int _selectedIndex = 0;

  @override
  void didUpdateWidget(covariant _HotelsSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.regionName != widget.regionName ||
        oldWidget.hotels.length != widget.hotels.length) {
      _selectedIndex = 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.hotels.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: const Center(
          child: Text(
            'No hotels available for this region',
            style: TextStyle(color: Colors.grey),
          ),
        ),
      );
    }

    final selected = _parseHotel(widget.hotels[_selectedIndex], _selectedIndex);
    final previewImage = selected.imageUrl.isNotEmpty
        ? selected.imageUrl
        : _fallbackHotelImage(widget.regionName, selected.name);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 42,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: widget.hotels.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final hotel = _parseHotel(widget.hotels[index], index);
              return ChoiceChip(
                selected: _selectedIndex == index,
                label: Text(
                  hotel.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                onSelected: (_) {
                  setState(() {
                    _selectedIndex = index;
                  });
                },
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Image.network(
                    previewImage,
                    fit: BoxFit.cover,
                    errorBuilder: (_, error, stackTrace) {
                      return Container(
                        color: const Color(0xFFE2E8F0),
                        child: const Center(
                          child: Icon(Icons.hotel_rounded, size: 34, color: Color(0xFF0D2B63)),
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        selected.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1E293B),
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        selected.note,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF64748B),
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  _HotelViewData _parseHotel(String rawHotel, int index) {
    final parts = rawHotel.split('|');
    final name = parts.first.trim();
    final imageUrl = parts.length > 1 ? parts[1].trim() : '';
    final note = imageUrl.isEmpty
        ? 'Database connect hone ke baad is hotel ki real photo aur details yahan show hongi.'
        : 'Live data se loaded hotel preview.';

    return _HotelViewData(
      name: name,
      imageUrl: imageUrl,
      note: note,
    );
  }

  String _fallbackHotelImage(String regionName, String hotelName) {
    final query = Uri.encodeComponent('$regionName $hotelName resort hotel');
    return 'https://source.unsplash.com/1200x675/?$query';
  }
}

class _HotelViewData {
  final String name;
  final String imageUrl;
  final String note;

  const _HotelViewData({
    required this.name,
    required this.imageUrl,
    required this.note,
  });
}

class QuickActionGrid extends StatelessWidget {
  final List<QuickActionModel> actions;
  final Function(QuickActionModel) onActionTap;

  const QuickActionGrid({
    required this.actions,
    required this.onActionTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    if (actions.isEmpty) return const SizedBox.shrink();
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 2.7,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: actions.length,
      itemBuilder: (context, index) {
        final action = actions[index];
        return QuickActionCard(
          action: action,
          onTap: () => onActionTap(action),
        );
      },
    );
  }
}

class EmergencyBanner extends StatelessWidget {
  const EmergencyBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFC62828), Color(0xFFE53935)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFC62828).withValues(alpha: 0.3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.report_problem_rounded, color: Colors.white, size: 24),
              SizedBox(width: 8),
              Text(
                'GDA EMERGENCY DISPATCH',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 14,
                  letterSpacing: 1.0,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Immediate response units active in Murree & Galiyat. Tap below to launch quick helpline.',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 11,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              // Build dynamic buttons spacing
              return Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _buildEmergencyButton(context, 'Ambulance', Icons.local_hospital_rounded),
                  _buildEmergencyButton(context, 'Police', Icons.shield_rounded),
                  _buildEmergencyButton(context, 'Fire Brigade', Icons.local_fire_department_rounded),
                  _buildEmergencyButton(context, 'Rescue 1122', Icons.phone_in_talk_rounded),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildEmergencyButton(BuildContext context, String service, IconData icon) {
    return InkWell(
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Simulating emergency call setup to Galiyat $service...'),
            backgroundColor: const Color(0xFFC62828),
            action: SnackBarAction(label: 'Call', textColor: Colors.white, onPressed: () {}),
            behavior: SnackBarBehavior.floating,
          ),
        );
      },
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: const Color(0xFFC62828), size: 16),
            const SizedBox(width: 4),
            Text(
              service,
              style: const TextStyle(
                color: Color(0xFFC62828),
                fontWeight: FontWeight.bold,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
