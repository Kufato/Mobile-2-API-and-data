import 'package:flutter/material.dart';
import '../utils/weather_codes_utils.dart';

class TodayTab extends StatelessWidget {
  final Map<String, dynamic>? weatherData;
  final String? city;
  final String? country;
  final String? searchError;
  final bool? locationDenied;


  const TodayTab({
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
          searchError!,
          style: const TextStyle(color: Colors.amber, fontSize: 24),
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
          "Today",
          style: TextStyle(color: Colors.white, fontSize: 24),
        ),
      );
    }

    final hourly = weatherData!['hourly'];
    final times = List<String>.from(hourly['time']);
    final temps = hourly['temperature_2m'];
    final winds = hourly['windspeed_10m'];
    final codes = hourly['weathercode'];
    final todayDate = times.first.substring(0, 10);

    final todayIndexes = <int>[];
    for (int i = 0; i < times.length; i++) {
      if (times[i].startsWith(todayDate)) {
        todayIndexes.add(i);
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 100, bottom: 20),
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
            ],
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 100),
            child: ListView.builder(
              itemCount: todayIndexes.length,
              itemBuilder: (context, index) {
                final i = todayIndexes[index];
                final time = DateTime.parse(times[i]);
                final desc = weatherDescription(codes[i]);

                return ListTile(
                  title: Center(
                    child: Text(
                      '${time.hour.toString().padLeft(2, '0')}:00  -  $desc',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  subtitle: Center(
                    child: Text(
                      'Temp: ${temps[i]}°C   Wind: ${winds[i]} km/h',
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}