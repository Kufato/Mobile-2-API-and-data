import 'package:flutter/material.dart';
import '../utils/weather_codes_utils.dart';


class TodayTab extends StatelessWidget {
  final Map<String, dynamic>? weatherData;
  final String? city;
  final String? country;

  const TodayTab({
    super.key,
    required this.weatherData,
    required this.city,
    required this.country,
  });

  @override
  Widget build(BuildContext context) {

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
    final now = DateTime.now();
    final filteredIndexes = <int>[];
    final codes = hourly['weathercode'];

    for (int i = 0; i < times.length; i++) {
      final time = DateTime.parse(times[i]);

      if (time.year == now.year && time.month == now.month && time.day == now.day && time.hour >= now.hour) {
        filteredIndexes.add(i);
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
          child: ListView.builder(

            itemCount: filteredIndexes.length,
            itemBuilder: (context, index) {

              final i = filteredIndexes[index];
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
      ],
    );
  }
}