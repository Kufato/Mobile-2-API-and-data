import 'dart:convert';
import 'package:http/http.dart' as http;

class GeocodingService {

  Future<List<dynamic>> searchCity(String query) async {

    final url =
        'https://geocoding-api.open-meteo.com/v1/search?name=$query&count=10&language=fr';

    final response = await http.get(Uri.parse(url));
    final data = json.decode(response.body);
    return data['results'] ?? [];
  }
}
