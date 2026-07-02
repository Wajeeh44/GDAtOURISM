import 'package:flutter/material.dart';
import '../../data/models/weather_model.dart';
import '../../data/models/region_model.dart';

class CurrentWeatherCard extends StatelessWidget {
  final WeatherModel? weather;
  final VoidCallback onViewForecast;
  final RegionModel? selectedRegion;

  const CurrentWeatherCard({
    required this.weather,
    required this.onViewForecast,
    required this.selectedRegion,
    super.key,
  });

  IconData _getWeatherIcon(String condition) {
    switch (condition.toLowerCase()) {
      case 'cloudy':
        return Icons.cloud_rounded;
      case 'heavy rain':
        return Icons.umbrella_rounded;
      case 'foggy':
      case 'mist':
        return Icons.blur_on_rounded;
      case 'partly cloudy':
        return Icons.wb_cloudy_rounded;
      case 'sunny':
      case 'clear':
        return Icons.wb_sunny_rounded;
      default:
        return Icons.cloud_queue_rounded;
    }
  }

  LinearGradient _getWeatherGradient(String condition) {
    switch (condition.toLowerCase()) {
      case 'heavy rain':
        return const LinearGradient(
          colors: [Color(0xFF2C3E50), Color(0xFF3498DB)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case 'foggy':
      case 'mist':
        return const LinearGradient(
          colors: [Color(0xFF78909C), Color(0xFFB0BEC5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case 'cloudy':
      case 'partly cloudy':
        return const LinearGradient(
          colors: [Color(0xFF4A5568), Color(0xFF718096)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      default:
        return const LinearGradient(
          colors: [Color(0xFF66BB6A), Color(0xFF81C784)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (weather == null) {
      return Container(
        height: 160,
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Center(
          child: Text('Weather details unavailable'),
        ),
      );
    }

    final weatherData = weather!;
    final gradient = _getWeatherGradient(weatherData.condition);
    final iconData = _getWeatherIcon(weatherData.condition);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: gradient.colors.first.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                selectedRegion?.name ?? 'Select Region',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Icon(
                iconData,
                color: Colors.white,
                size: 40,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            weatherData.condition,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${weatherData.temperature.toStringAsFixed(1)}°',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 38,
                  fontWeight: FontWeight.w300,
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(top: 6.0),
                child: Text(
                  'C',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Spacer(),
              // Mini details
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.water_drop_outlined, color: Colors.white70, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        '${weatherData.humidity.toStringAsFixed(0)}%',
                        style: const TextStyle(color: Colors.white, fontSize: 11),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.air_rounded, color: Colors.white70, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        '${weatherData.windSpeed.toStringAsFixed(1)} km/h',
                        style: const TextStyle(color: Colors.white, fontSize: 11),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          const Divider(color: Colors.white24, height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Hourly updates',
                style: TextStyle(
                  color: Colors.white60,
                  fontSize: 10,
                  fontStyle: FontStyle.italic,
                ),
              ),
              TextButton(
                onPressed: onViewForecast,
                style: TextButton.styleFrom(
                  foregroundColor: Colors.white,
                  backgroundColor: Colors.white.withOpacity(0.2),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Forecast',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(width: 3),
                    Icon(Icons.arrow_forward_rounded, size: 12),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
