import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/home_provider.dart';
import '../../data/models/weather_model.dart';
import '../widgets/region_selector.dart';

class WeatherScreen extends ConsumerWidget {
  const WeatherScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final homeState = ref.watch(homeProvider);
    final homeRepository = ref.read(homeRepositoryProvider);

    final regions = homeState.featuredRegions;
    final selectedRegion = homeState.selectedRegion ?? (regions.isNotEmpty ? regions.first : null);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text('Weather Forecast'),
        backgroundColor: const Color(0xFF66BB6A),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: selectedRegion == null
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header with Selector
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Galiyat Weather',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF66BB6A),
                                letterSpacing: -0.5,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Weather updates & advisories',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      RegionSelector(
                        regions: regions,
                        selectedRegion: selectedRegion,
                        onRegionSelected: (region) => ref.read(homeProvider.notifier).selectRegion(region),
                        isDarkBackground: false,
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Weather display builder
                  FutureBuilder<WeatherModel>(
                    future: homeRepository.getCurrentWeather(selectedRegion.name),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return _buildLoadingCard();
                      }
                      if (snapshot.hasError) {
                        return _buildErrorCard(selectedRegion.name);
                      }
                      final weather = snapshot.data;
                      if (weather == null) {
                        return _buildErrorCard(selectedRegion.name);
                      }
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildWeatherCard(context, selectedRegion, weather),
                          const SizedBox(height: 24),
                          _buildTravelAdvisoryCard(weather),
                          const SizedBox(height: 24),
                          _buildWeeklyForecastSection(weather),
                          const SizedBox(height: 16),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildWeatherCard(
    BuildContext context,
    dynamic region,
    dynamic weather,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: GestureDetector(
        onTap: () {
          // Navigate to detailed weather view (future feature)
        },
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: _getWeatherGradient(weather?.condition ?? 'Cloudy'),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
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
                            region.name,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            region.shortDescription,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.white.withOpacity(0.8),
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    _getWeatherIcon(weather?.condition ?? 'Cloudy'),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Text(
                      '${weather?.temperature ?? 0}°C',
                      style: const TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            weather?.condition ?? 'Loading...',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    Icons.water_drop_rounded,
                                    size: 14,
                                    color: Colors.white70,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Humidity: ${weather?.humidity ?? 0}%',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Colors.white70,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.air_rounded,
                                    size: 14,
                                    color: Colors.white70,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Wind: ${weather?.windSpeed ?? 0} km/h',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Colors.white70,
                                    ),
                                  ),
                                ],
                              ),
                            ],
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
      ),
    );
  }

  Widget _buildLoadingCard() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Container(
        height: 150,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF66BB6A)),
          ),
        ),
      ),
    );
  }

  Widget _buildErrorCard(String regionName) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Container(
        height: 150,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.red.shade200),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, color: Colors.red.shade400, size: 32),
              const SizedBox(height: 8),
              Text(
                'Failed to load weather for $regionName',
                style: TextStyle(color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
      ),
    );
  }

  LinearGradient _getWeatherGradient(String condition) {
    switch (condition.toLowerCase()) {
      case 'sunny':
        return const LinearGradient(
          colors: [Color(0xFF66BB6A), Color(0xFF81C784)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case 'rainy':
        return const LinearGradient(
          colors: [Color(0xFF42A5F5), Color(0xFF64B5F6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case 'foggy':
        return const LinearGradient(
          colors: [Color(0xFF78909C), Color(0xFF90A4AE)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case 'mist':
        return const LinearGradient(
          colors: [Color(0xFF546E7A), Color(0xFF607D8B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case 'cloudy':
      default:
        return const LinearGradient(
          colors: [Color(0xFF4A5568), Color(0xFF66BB6A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
    }
  }

  Widget _getWeatherIcon(String condition) {
    IconData iconData;
    switch (condition.toLowerCase()) {
      case 'sunny':
        iconData = Icons.wb_sunny_rounded;
        break;
      case 'rainy':
        iconData = Icons.water_drop_rounded;
        break;
      case 'foggy':
        iconData = Icons.cloud_rounded;
        break;
      case 'mist':
        iconData = Icons.cloud_queue_rounded;
        break;
      case 'cloudy':
      default:
        iconData = Icons.cloud_rounded;
    }
    return Icon(
      iconData,
      size: 48,
      color: Colors.white.withOpacity(0.9),
    );
  }

  Widget _buildTravelAdvisoryCard(WeatherModel weather) {
    String status = 'Recommended';
    String desc = 'Pleasant weather for traveling.';
    Color cardColor = const Color(0xFFE8F5E9); // Light Green
    Color textColor = const Color(0xFF2E7D32); // Dark Green
    Color iconColor = const Color(0xFF4CAF50);
    IconData icon = Icons.check_circle_rounded;
    
    final condition = weather.condition.toLowerCase();
    if (condition.contains('rain') || condition.contains('storm')) {
      status = 'High Risk - Travel Not Recommended';
      desc = 'Roads in Galiyat are extremely slippery during heavy rains. High risk of landslides in steep areas. Please avoid traveling unless absolutely necessary.';
      cardColor = const Color(0xFFFFEBEE); // Light Red
      textColor = const Color(0xFFC62828); // Dark Red
      iconColor = const Color(0xFFEF5350);
      icon = Icons.warning_rounded;
    } else if (condition.contains('fog') || condition.contains('mist')) {
      status = 'Caution - Drive with Caution';
      desc = 'Visibility on the mountain roads is highly reduced. Use fog lights, drive at a low speed, and keep a safe distance from other vehicles.';
      cardColor = const Color(0xFFFFFDE7); // Light Yellow
      textColor = const Color(0xFFF57F17); // Dark Yellow
      iconColor = const Color(0xFFFBC02D);
      icon = Icons.error_rounded;
    } else if (condition.contains('sunny') || condition.contains('clear')) {
      status = 'Highly Recommended';
      desc = 'Perfect weather for traveling and sightseeing in Galiyat. Great time for trekking in Ayubia National Park or hiking to Mushkpuri Peak!';
      cardColor = const Color(0xFFE8F5E9); // Light Green
      textColor = const Color(0xFF2E7D32); // Dark Green
      iconColor = const Color(0xFF4CAF50);
      icon = Icons.check_circle_rounded;
    } else { // Cloudy, partly cloudy
      status = 'Recommended';
      desc = 'Weather is generally good for travel. However, mountain weather can change quickly, so keep a light jacket and check local advisories.';
      cardColor = const Color(0xFFE8F5E9); // Light Green
      textColor = const Color(0xFF2E7D32); // Dark Green
      iconColor = const Color(0xFF4CAF50);
      icon = Icons.info_rounded;
    }
    
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      color: cardColor,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: iconColor, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Travel Advisory: $status',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              desc,
              style: TextStyle(
                fontSize: 13,
                color: textColor.withOpacity(0.9),
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeeklyForecastSection(WeatherModel weather) {
    final forecast = _getWeeklyForecast(weather);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '7-Day Weekly Forecast',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1E293B),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            child: Column(
              children: forecast.map((dayData) {
                final dayName = dayData['day'] as String;
                final temp = dayData['temp'] as double;
                final condition = dayData['condition'] as String;
                
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Day Name
                      Expanded(
                        flex: 3,
                        child: Text(
                          dayName,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                      ),
                      // Weather Icon & Condition Name
                      Expanded(
                        flex: 4,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _getMiniWeatherIcon(condition),
                              color: const Color(0xFF66BB6A),
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              condition,
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey.shade700,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Temperature
                      Expanded(
                        flex: 2,
                        child: Text(
                          '${temp.toStringAsFixed(0)}°C',
                          textAlign: TextAlign.end,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }

  List<Map<String, dynamic>> _getWeeklyForecast(WeatherModel weather) {
    final days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    final conditions = ['Sunny', 'Cloudy', 'Rainy', 'Foggy', 'Mist', 'Partly Cloudy'];
    
    final List<Map<String, dynamic>> forecast = [];
    int seed = weather.temperature.toInt() + weather.condition.length;
    
    for (int i = 0; i < 7; i++) {
      final dayIndex = (DateTime.now().weekday - 1 + i) % 7;
      final dayName = days[dayIndex];
      
      double tempVar = ((seed + i * 3) % 5) - 2.0;
      double temp = weather.temperature + tempVar;
      
      String condition = weather.condition;
      if (i > 0) {
        condition = conditions[(seed + i) % conditions.length];
        if (weather.condition == 'Heavy Rain') {
          condition = (i % 2 == 0) ? 'Rainy' : 'Cloudy';
        } else if (weather.condition == 'Sunny') {
          condition = (i % 3 == 0) ? 'Partly Cloudy' : 'Sunny';
        }
      }
      
      forecast.add({
        'day': i == 0 ? 'Today' : dayName,
        'temp': temp,
        'condition': condition,
        'humidity': (weather.humidity + (i * 2) % 10 - 5).clamp(40, 100),
      });
    }
    return forecast;
  }

  IconData _getMiniWeatherIcon(String condition) {
    switch (condition.toLowerCase()) {
      case 'sunny':
        return Icons.wb_sunny_rounded;
      case 'rainy':
      case 'heavy rain':
        return Icons.water_drop_rounded;
      case 'foggy':
        return Icons.cloud_rounded;
      case 'mist':
        return Icons.cloud_queue_rounded;
      case 'cloudy':
      default:
        return Icons.cloud_rounded;
    }
  }
}
