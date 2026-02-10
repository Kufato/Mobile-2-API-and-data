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
  String displayedText = '';
  String locationStatus = '';
  List<dynamic> suggestions = [];
  late TabController _tabController;
  late TextEditingController _textController;
  final WeatherService weatherService = WeatherService();
  final LocationService locationService = LocationService();
  final GeocodingService geocodingService = GeocodingService();

  // Call only one time when the state is created
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _textController = TextEditingController();

    // For the swipe
    _tabController.addListener(() {
      setState(() {
        currentIndex = _tabController.index;
      });
    });
  }

  // When the widget is no longer on the screen
  // To clean the controller and the parent class, to avoid memory leaks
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
        centerTitle: false,
        title: TextField (
          controller: _textController,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: 'Search city...',
            hintStyle: TextStyle(color: Colors.white70),
            border: InputBorder.none,
          ),
          onSubmitted: (value) {
            setState(() {
              displayedText = value;
              locationDenied = false;
            });
          },
          onChanged: (value) {
            fetchSuggestions(value);
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.my_location,
              color: Colors.white,
            ),
            onPressed: () {
              setState(() {
                _textController.clear();
                _getCurrentLocation();
              });
            },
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

                      await fetchWeather(lat, lon);
                    },
                  );
                },
              ),
            ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                buildTabContent('Currently'),
                buildTabContent('Today'),
                buildTabContent('Weekly'),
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
        child: NavigationBar(
          backgroundColor: const Color(0xFF2B7FCC),
          indicatorColor: const Color(0xFF1F5FA0),
          selectedIndex: currentIndex,
          onDestinationSelected: (int value) {
            setState(() {
              currentIndex = value;
              _tabController.animateTo(value);
            });
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.cloud),
              label: 'Currently',
            ),
            NavigationDestination(
              icon: Icon(Icons.today),
              label: 'Today',
            ),
            NavigationDestination(
              icon: Icon(Icons.calendar_view_week),
              label: 'Weekly',
            ),
          ],
        ),
      ),
    );
  }

  Widget buildTabContent(String tabName) {
    return Center(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [ 
        if (locationDenied)
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Location access is disabled.\nPlease enable it or search for a city.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.amber,
                  fontSize: 26,
                ),
              ),
            ],
          )
        else 
          Text(
            displayedText.isEmpty ? tabName : '$tabName - $displayedText',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 26,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _getCurrentLocation() async {
    setState(() {
      locationDenied = false;
      displayedText = 'Getting location...';
    });

    final position = await locationService.getCurrentLocation();

    if (position == null) {
      setState(() {
        locationDenied = true;
      });
      return;
    }

    await fetchWeather(position.latitude, position.longitude);
  }


  Future<void> fetchWeather(double lat, double lon) async {
    final data = await weatherService.fetchWeather(lat, lon);

    setState(() {
      displayedText =
          'Temp: ${data['current_weather']['temperature']}°C';
    });
  }

  Future<void> fetchSuggestions(String query) async {
    final results = await geocodingService.searchCity(query);

    setState(() {
      suggestions = results;
    });
  }
}