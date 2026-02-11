import 'package:flutter/material.dart';

class CurrentTab extends StatelessWidget {
  final Map<String, dynamic>? weatherData;
  final String? city;
  final String? country;

  const CurrentTab({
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
          "Currently",
          style: TextStyle(color: Colors.white, fontSize: 24),
        ),
      );
    }

    final current = weatherData!['current_weather'];

    return Center(
      child: Text(
        '$city, $country\n'
        'Temp: ${current['temperature']}°C\n'
        'Wind: ${current['windspeed']} km/h',
        textAlign: TextAlign.center,
        style: const TextStyle(color: Colors.white, fontSize: 26),
      ),
    );
  }
}
