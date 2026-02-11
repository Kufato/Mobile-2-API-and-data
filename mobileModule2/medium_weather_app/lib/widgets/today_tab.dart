import 'package:flutter/material.dart';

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

    final times = hourly['time'];
    final temps = hourly['temperature_2m'];
    final winds = hourly['windspeed_10m'];

    return ListView.builder(
      itemCount: 24,
      itemBuilder: (context, index) {
        return ListTile(
          title: Text(
            times[index],
            style: const TextStyle(color: Colors.white),
          ),
          subtitle: Text(
            'Temp: ${temps[index]}°C  Wind: ${winds[index]} km/h',
            style: const TextStyle(color: Colors.white70),
          ),
        );
      },
    );
  }
}
