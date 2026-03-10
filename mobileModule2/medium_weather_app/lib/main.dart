import 'widgets/current_tab.dart';
import 'widgets/today_tab.dart';
import 'widgets/weekly_tab.dart';
import 'package:flutter/material.dart';
import 'services/weather_service.dart';
import 'services/location_service.dart';
import 'services/geocoding_service.dart';


void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: WeatherApp(),
    );
  }
}

class WeatherApp extends StatefulWidget {
  const WeatherApp({super.key});

  @override
  State<WeatherApp> createState() => _WeatherAppState();
}

class _WeatherAppState extends State<WeatherApp>
    with SingleTickerProviderStateMixin {

  int currentIndex = 0;
  bool locationDenied = false;
  String? searchError;

  List<dynamic> suggestions = [];

  Map<String, dynamic>? weatherData;
  String? selectedCity;
  String? selectedRegion;
  String? selectedCountry;

  late TabController _tabController;
  late TextEditingController _textController;

  final WeatherService weatherService = WeatherService();
  final LocationService locationService = LocationService();
  final GeocodingService geocodingService = GeocodingService();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _textController = TextEditingController();

    _tabController.addListener(() {
      setState(() {
        currentIndex = _tabController.index;
      });
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF3296E3),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2B7FCC),
        title: TextField(
          controller: _textController,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: 'Search city...',
            hintStyle: TextStyle(color: Colors.white70),
            border: InputBorder.none,
          ),
          onChanged: (value) {
            fetchSuggestions(value);
          },
          onSubmitted: (value) {
            searchCity(value);
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.white),
            onPressed: () {
              searchCity(_textController.text);
            },
          ),
          Container(
            height: 40,
            alignment: Alignment.center,
            child: const VerticalDivider(
              color: Colors.white,
              thickness: 2,
              width: 30,
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: IconButton(
              icon: const Icon(Icons.my_location, color: Colors.white),
              onPressed: () {
                _textController.clear();
                _getCurrentLocation();
              },
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          if (suggestions.isNotEmpty)
            Container(
              color: const Color.fromARGB(255, 24, 71, 116),
              height: 200,
              child: ListView.builder(
                itemCount: suggestions.length,
                itemBuilder: (context, index) {
                  final city = suggestions[index];
                  return ListTile(
                    title: Text(
                      city['name'],
                      style: const TextStyle(color: Colors.white),
                    ),
                    subtitle: Text(
                      '${city['admin1'] ?? ''}, ${city['country']}',
                      style: const TextStyle(color: Colors.white),
                    ),
                    onTap: () async {
                      double lat = city['latitude'];
                      double lon = city['longitude'];

                      setState(() {
                        suggestions = [];
                        _textController.text = city['name'];
                      });

                      await fetchWeather(lat, lon, city: city['name'], region: city['admin1'], country: city['country']);
                    },
                  );
                },
              ),
            ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                CurrentTab(
                  weatherData: weatherData,
                  city: selectedCity,
                  country: selectedCountry,
                  searchError: searchError,
                  locationDenied: locationDenied,
                ),
                TodayTab(
                  weatherData: weatherData,
                  city: selectedCity,
                  country: selectedCountry,
                  searchError: searchError,
                  locationDenied: locationDenied,

                ),
                WeeklyTab(
                  weatherData: weatherData,
                  city: selectedCity,
                  country: selectedCountry,
                  searchError: searchError,
                  locationDenied: locationDenied,

                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          labelTextStyle: WidgetStateProperty.resolveWith<TextStyle>(
            (states) {
              return const TextStyle(color: Colors.white);
            },
          ),
          iconTheme: WidgetStateProperty.resolveWith<IconThemeData>(
            (states) {
              return const IconThemeData(color: Colors.white);
            },
          ),
        ),
        child : NavigationBar(
          backgroundColor: const Color(0xFF2B7FCC),
          selectedIndex: currentIndex,
          onDestinationSelected: (int value) {
            setState(() {
              currentIndex = value;
              _tabController.animateTo(value);
            });
          },
          destinations: const [
            NavigationDestination(icon: Icon(Icons.cloud), label: 'Currently'),
            NavigationDestination(icon: Icon(Icons.today), label: 'Today'),
            NavigationDestination(icon: Icon(Icons.calendar_view_week), label: 'Weekly'),
          ],
        )
      ),
    );
  }

  Future<void> _getCurrentLocation() async {

    setState(() {
      locationDenied = false;
      searchError = null;
      suggestions = [];
    });

    final position = await locationService.getCurrentLocation();

    if (position == null) {
      setState(() {
        locationDenied = true;
      });
      return;
    }

    await fetchWeather(
      position.latitude,
      position.longitude,
      city: 'Lat: ${position.latitude.toStringAsFixed(3)}, Lon: ${position.longitude.toStringAsFixed(3)}',
      country: '',
    );
  }

  Future<void> fetchWeather(double lat, double lon, {String? city, String? region, String? country}) async {

    final data = await weatherService.fetchWeather(lat, lon);

    if (data == null) {
      setState(() {
        searchError = "Failed to connect to weather service";
        weatherData = null;
      });
      return;
    }

    setState(() {
      weatherData = data;
      selectedCity = city;
      selectedRegion = region;
      selectedCountry = country;
      locationDenied = false;
    });
  }

  Future<void> fetchSuggestions(String query) async {

    if (query.isEmpty) {
      setState(() {
        suggestions = [];
        searchError = null;
      });
      return;
    }

    final results = await geocodingService.searchCity(query);

    setState(() {
        searchError = null;
        suggestions = results;
    });
  }

  Future<void> searchCity(String query) async {
    if (query.trim().isEmpty) return;

    final results = await geocodingService.searchCity(query);

    if (results.isEmpty) {
      setState(() {
        searchError = "City not found";
        suggestions = [];
        locationDenied = false;
      });
      return;
    }

    final city = results[0];

    double lat = city['latitude'];
    double lon = city['longitude'];

    setState(() {
      searchError = null;
      suggestions = [];
      _textController.text = city['name'];
      locationDenied = false;
    });

    await fetchWeather(lat, lon, city: city['name'], region: city['admin1'], country: city['country'],);
  }
}