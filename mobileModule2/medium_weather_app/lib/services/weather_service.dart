import 'dart:convert';
import 'package:http/http.dart' as http;

class WeatherService {

  Future<Map<String, dynamic>?> fetchWeather(double lat, double lon) async {

    final url =
      'https://api.open-meteo.com/v1/forecast'
      '?latitude=$lat'
      '&longitude=$lon'
      '&current_weather=true'
      '&hourly=temperature_2m,weathercode,windspeed_10m'
      '&daily=temperature_2m_max,temperature_2m_min,weathercode'
      '&timezone=auto';

    // Test to failed the call API
    // final url =
    //   'https://api.open-meteo.com/WRONG_ENDPOINT'
    //   '?latitude=$lat'
    //   '&longitude=$lon';

    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      else {
        return null;
      }
    }
    catch (e){
      return null;
    }
  }
}
