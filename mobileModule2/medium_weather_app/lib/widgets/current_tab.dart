import 'package:flutter/material.dart';
import '../utils/weather_codes_utils.dart';

class CurrentTab extends StatelessWidget {
  final Map<String, dynamic>? weatherData;
  final String? city;
  final String? country;
  final String? searchError;
  final bool? locationDenied;

  const CurrentTab({
    super.key,
    required this.weatherData,
    required this.city,
    required this.country,
    required this.searchError,
    required this.locationDenied,
  });

  @override
  Widget build(BuildContext context) {
    if (searchError != null) {
      return Center(
        child: Text(
          // 'oui',
          searchError!,
          style: const TextStyle(
            color: Colors.amber,
            fontSize: 24,
          ),
        ),
      );
    }

    if (locationDenied == true) {
      return const Center(
        child: Text(
          'The geolocation service is denied',
          style: TextStyle(
            color: Colors.amber,
            fontSize: 24,
          ),
        ),
      );
    }

    if (weatherData == null) {
      return const Center(
        child: Text(
          "Currently",
          style: TextStyle(color: Colors.white, fontSize: 24),
        ),
      );
    }

    final current = weatherData!['current_weather'];
    final desc = weatherDescription(current['weathercode']);

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 20, bottom: 20),
            child: Column(
              children: [
                Text(
                  city ?? '',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (country != null && country!.isNotEmpty)
                  Text(
                    country!,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 18,
                    ),
                  ),
                Text(
                  desc,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                  ),
                ),
                Text(
                  'Temp: ${current['temperature']}°C  Wind: ${current['windspeed']} km/h',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 18,
                  ),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }
}