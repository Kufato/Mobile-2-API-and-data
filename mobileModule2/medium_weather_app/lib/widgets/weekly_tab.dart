import 'package:flutter/material.dart';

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

    final dates = daily['time'];
    final minTemps = daily['temperature_2m_min'];
    final maxTemps = daily['temperature_2m_max'];

    return ListView.builder(
      itemCount: dates.length,
      itemBuilder: (context, index) {
        return ListTile(
          title: Text(
            dates[index],
            style: const TextStyle(color: Colors.white),
          ),
          subtitle: Text(
            'Min: ${minTemps[index]}°C  Max: ${maxTemps[index]}°C',
            style: const TextStyle(color: Colors.white70),
          ),
        );
      },
    );
  }
}
