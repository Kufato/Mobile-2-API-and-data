import 'package:flutter/material.dart';
import '../utils/weather_codes_utils.dart';

class WeeklyTab extends StatelessWidget {
  final Map<String, dynamic>? weatherData;
  final String? city;
  final String? country;

  const WeeklyTab({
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
          "Weekly",
          style: TextStyle(color: Colors.white, fontSize: 24),
        ),
      );
    }

    final daily = weatherData!['daily'];

    final dates = List<String>.from(daily['time']);
    final minTemps = daily['temperature_2m_min'];
    final maxTemps = daily['temperature_2m_max'];
    final codes = daily['weathercode'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 100, bottom: 20),
          child: Column(
            children: [
              Text(
                city ?? '',
                textAlign: TextAlign.center,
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
            itemCount: dates.length,
            itemBuilder: (context, index) {

              final desc = weatherDescription(codes[index]);

              return ListTile(
                title: Center(
                  child: Text(
                    '${dates[index]}  -  $desc',
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
                subtitle: Center(
                  child: Text(
                    'Min: ${minTemps[index]}°C   Max: ${maxTemps[index]}°C',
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