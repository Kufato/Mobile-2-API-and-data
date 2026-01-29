import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

void main() {
  runApp(const MyApp());
}

/// Root widget of the application
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const WeatherApp(),
    );
  }
}

/// Main screen of the weather application
class WeatherApp extends StatefulWidget {
  const WeatherApp({super.key});

  @override
  State<WeatherApp> createState() => _WeatherAppState();
}

class _WeatherAppState extends State<WeatherApp>
    with SingleTickerProviderStateMixin {

  /// Controller used to manage tab navigation
  late TabController _tabController;

  /// Text displayed inside all tabs
  String displayedText = '';

  /// Controller for the search TextField
  final TextEditingController _textController = TextEditingController();

  /// Main background color
  final Color mainBlue = const Color(0xFF3296E3);

  /// Darker color for top and bottom bars
  final Color barBlue = const Color(0xFF2B7FCC);

    /// Stores GPS coordinates or status message
  String locationStatus = '';

  /// Indicates if location permission is denied
  bool locationDenied = false;


  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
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
      backgroundColor: mainBlue,

      /// Top application bar
      appBar: AppBar(
        backgroundColor: barBlue,
        elevation: 8,
        iconTheme: const IconThemeData(color: Colors.white),

        /// Search input
        title: TextField(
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
          onChanged: (_) {
            if (locationDenied) {
              setState(() {
                locationDenied = false;
              });
            }
          },
        ),

        /// Geolocation button
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location, color: Colors.white),
            onPressed: () {
              _textController.clear();
              _getCurrentLocation();
            },
          ),
        ],
      ),

      /// Tab content (swipeable views)
      body: TabBarView(
        controller: _tabController,
        children: [
          buildTabContent('Currently'),
          buildTabContent('Today'),
          buildTabContent('Weekly'),
        ],
      ),

      /// Bottom navigation bar with tabs
      bottomNavigationBar: BottomAppBar(
        color: barBlue,
        elevation: 12,
        child: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(icon: Icon(Icons.cloud), text: 'Currently'),
            Tab(icon: Icon(Icons.today), text: 'Today'),
            Tab(icon: Icon(Icons.calendar_view_week), text: 'Weekly'),
          ],
        ),
      ),
    );
  }

  /// Check if the user authorize the goelocation
  Widget buildTabContent(String tabName) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Principal text
          Text(
            displayedText.isEmpty
                ? tabName
                : '$tabName - $displayedText',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),

          // Unique message if the GPS is denied
          if (locationDenied)
            const Padding(
              padding: EdgeInsets.only(top: 20),
              child: Text(
                'Location access is disabled.\nPlease enable it or search for a city.',
                style: TextStyle(
                  color: Colors.red,
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    /// Reset state
    setState(() {
      locationDenied = false;
      displayedText = '';
    });

    /// Check if the GPS is enable
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      setState(() {
        locationDenied = true;
      });
      return;
    }

    /// Check the permission
    permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    /// Permission denied
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      setState(() {
        locationDenied = true;
      });
      return;
    }

    /// Permission granted → retrieve position
    setState(() {
      displayedText = 'Getting location...';
    });

    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    setState(() {
      displayedText =
          'Lat: ${position.latitude}, Lon: ${position.longitude}';
    });
  }
}