import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../utils/app_theme.dart';
import 'ar_view_screen.dart';

class NavigationScreen extends StatefulWidget {
  final String destinationName;
  const NavigationScreen({super.key, required this.destinationName});

  @override
  State<NavigationScreen> createState() => _NavigationScreenState();
}

class _NavigationScreenState extends State<NavigationScreen> {
  final MapController _mapController = MapController();
  final LatLng _myLocation = const LatLng(37.42796133580664, -122.085749655962);
  final LatLng _destination = const LatLng(37.429, -122.082); // Simulated destination

  final FlutterTts flutterTts = FlutterTts();
  bool _isVoiceEnabled = false;

  final List<String> _steps = [
    "Head north towards the main quad.",
    "Turn right past the science building.",
    "Your destination is on the left in 200 feet."
  ];
  int _currentStep = 0;

  @override
  void initState() {
    super.initState();
    _initTts();
  }

  void _initTts() async {
    await flutterTts.setLanguage("en-US");
    await flutterTts.setSpeechRate(0.5);
  }

  void _speakInstruction() async {
    if (_isVoiceEnabled && _currentStep < _steps.length) {
      await flutterTts.speak(_steps[_currentStep]);
    }
  }

  @override
  void dispose() {
    flutterTts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _myLocation,
              initialZoom: 16.0,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.uni_nav',
              ),
              PolylineLayer(
                polylines: [
                  Polyline(
                    points: [_myLocation, _destination],
                    color: AppTheme.primary,
                    strokeWidth: 6.0,
                  ),
                ],
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: _myLocation,
                    width: 40,
                    height: 40,
                    child: const Icon(Icons.my_location, color: AppTheme.primary, size: 30),
                  ),
                  Marker(
                    point: _destination,
                    width: 40,
                    height: 40,
                    child: const Icon(Icons.location_on, color: AppTheme.secondary, size: 40),
                  ),
                ],
              ),
            ],
          ),
          
          // Header Back Button
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: Colors.white,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.black),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: const [
                        BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 5))
                      ]
                    ),
                    child: Text(
                      'Routing to ${widget.destinationName}',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  )
                ],
              ),
            ),
          ),

          // Action Buttons (Voice & AR)
          Positioned(
            right: 20,
            top: 100,
            child: Column(
              children: [
                FloatingActionButton(
                  heroTag: "ar_btn",
                  backgroundColor: AppTheme.secondary,
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ARViewScreen()),
                    );
                  },
                  child: const Icon(Icons.view_in_ar, color: Colors.white),
                ),
                const SizedBox(height: 16),
                FloatingActionButton(
                  heroTag: "voice_btn",
                  backgroundColor: _isVoiceEnabled ? AppTheme.primary : Colors.white,
                  onPressed: () {
                    setState(() {
                      _isVoiceEnabled = !_isVoiceEnabled;
                      if (_isVoiceEnabled) _speakInstruction();
                    });
                  },
                  child: Icon(
                    _isVoiceEnabled ? Icons.volume_up : Icons.volume_off,
                    color: _isVoiceEnabled ? Colors.white : Colors.black,
                  ),
                ),
              ],
            ),
          ),

          // Bottom Step Card
          Positioned(
            bottom: 30,
            left: 20,
            right: 20,
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: const [
                  BoxShadow(color: Colors.black26, blurRadius: 15, offset: Offset(0, 10))
                ]
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.turn_right, size: 32, color: AppTheme.primary),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _steps[_currentStep],
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '2 mins • 500 ft',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.arrow_forward_ios),
                    onPressed: () {
                      if (_currentStep < _steps.length - 1) {
                        setState(() {
                          _currentStep++;
                        });
                        if (_isVoiceEnabled) _speakInstruction();
                      }
                    },
                  )
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}
