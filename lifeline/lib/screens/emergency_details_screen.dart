import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'emergency_confirmation_screen.dart';

class EmergencyDetailsScreen extends StatefulWidget {
  final String location;
  const EmergencyDetailsScreen({super.key, required this.location});

  @override
  State<EmergencyDetailsScreen> createState() => _EmergencyDetailsScreenState();
}

class _EmergencyDetailsScreenState extends State<EmergencyDetailsScreen> {
  String? selectedEmergency;
  final TextEditingController _descriptionController = TextEditingController();

  late final Completer<GoogleMapController> _mapControllerCompleter;
  LatLng? _locationLatLng;
  CameraPosition? _currentCameraPosition;
  StreamSubscription<Position>? _positionStream;
  Set<Marker> _markers = {};

  final List<Map<String, dynamic>> emergencyTypes = [
    {
      'label': 'Medical',
      'icon': 'assets/icons/medical.png',
      'bgColor': const Color(0xFFDBE790),
    },
    {
      'label': 'Fire',
      'icon': 'assets/icons/fire.png',
      'bgColor': const Color(0xFFF5A6A6),
    },
    {
      'label': 'Natural disaster',
      'icon': 'assets/icons/natural_disaster.png',
      'bgColor': const Color(0xFFA6F5D4),
    },
    {
      'label': 'Accident',
      'icon': 'assets/icons/accident.png',
      'bgColor': const Color(0xFFD4CEFA),
    },
    {
      'label': 'Violence',
      'icon': 'assets/icons/violence.png',
      'bgColor': const Color(0xFFF5A6DF),
    },
    {
      'label': 'Rescue',
      'icon': 'assets/icons/rescue.png',
      'bgColor': const Color(0xFFF5E8A6),
    },
  ];

  final Color emergencyStrokeColor = const Color(0xFFEFEFEF);
  final Color emergencyStrokeSelectedColor = Colors.lightGreen;

  @override
  void initState() {
    super.initState();
    _mapControllerCompleter = Completer();
    _initLocation();
  }

  Future<void> _requestLocationPermission() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      _showSnackBar("Enable location services");
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return;
    }
    if (permission == LocationPermission.deniedForever) {
      _showSnackBar(
        "Location permissions permanently denied, enable from settings",
      );
      return;
    }
  }

  Future<void> _initLocation() async {
    await _requestLocationPermission();

    try {
      List<Location> locations = await locationFromAddress(widget.location);
      if (locations.isNotEmpty) {
        _locationLatLng = LatLng(
          locations.first.latitude,
          locations.first.longitude,
        );
      } else {
        Position pos = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
          ),
        );
        _locationLatLng = LatLng(pos.latitude, pos.longitude);
      }
    } catch (_) {
      _locationLatLng = const LatLng(27.7172, 85.3240); // Kathmandu fallback
    }

    _currentCameraPosition = CameraPosition(target: _locationLatLng!, zoom: 14);
    _markers = {
      Marker(
        markerId: const MarkerId('emergencyLocation'),
        position: _locationLatLng!,
        infoWindow: const InfoWindow(title: 'Emergency Location'),
      ),
    };

    if (!mounted) return;
    setState(() {});

    _positionStream =
        Geolocator.getPositionStream(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            distanceFilter: 5,
          ),
        ).listen((Position position) async {
          if (!mounted) return;

          final newLatLng = LatLng(position.latitude, position.longitude);

          if (_locationLatLng == null ||
              Geolocator.distanceBetween(
                    _locationLatLng!.latitude,
                    _locationLatLng!.longitude,
                    newLatLng.latitude,
                    newLatLng.longitude,
                  ) >
                  5) {
            _locationLatLng = newLatLng;
            _currentCameraPosition = CameraPosition(
              target: newLatLng,
              zoom: 14,
            );
            _markers = {
              Marker(
                markerId: const MarkerId('emergencyLocation'),
                position: newLatLng,
                infoWindow: const InfoWindow(title: 'Emergency Location'),
              ),
            };

            if (_mapControllerCompleter.isCompleted) {
              final controller = await _mapControllerCompleter.future;
              controller.animateCamera(CameraUpdate.newLatLng(newLatLng));
            }

            if (!mounted) return;
            setState(() {});
          }
        });
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _positionStream?.cancel();
    super.dispose();
  }

  void _showSnackBar(String message, {Color? backgroundColor}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: backgroundColor),
    );
  }

  Future<void> _saveEmergency() async {
    if (selectedEmergency == null) {
      _showSnackBar("Please select an emergency type");
      return;
    }

    final User? currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      _showSnackBar("User not logged in");
      return;
    }

    try {
      await FirebaseFirestore.instance.collection('emergencies').add({
        'userId': currentUser.uid,
        'emergencyType': selectedEmergency,
        'description': _descriptionController.text.trim(),
        'location': widget.location,
        'createdAt': FieldValue.serverTimestamp(),
        'status': 'Pending',
      });

      await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser.uid)
          .update({
            'lastEmergency': selectedEmergency,
            'lastEmergencyDescription': _descriptionController.text.trim(),
            'lastEmergencyLocation': widget.location,
            'lastEmergencyAt': FieldValue.serverTimestamp(),
          });

      if (!mounted) return;

      final result = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (_) => EmergencyConfirmationScreen(
            location: widget.location,
            emergencyType: selectedEmergency!,
            description: _descriptionController.text.trim(),
          ),
        ),
      );

      if (!mounted) return;

      if (result == true) {
        _showSnackBar(
          'Emergency request sent successfully!',
          backgroundColor: const Color(0xFFB11000),
        );
        // Defer pop until after the current frame to avoid _debugLocked error
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            Navigator.pop(context, {
              'confirmed': true,
              'responderLocation':
                  'Sample Responder Location', // Replace with actual data
              'responderDistance': 2.5, // Replace with actual data
            });
          }
        });
      }
    } catch (e) {
      if (!mounted) return;
      _showSnackBar("Failed to save emergency: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFEFCFA),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFFB11000)),
          onPressed: () {
            if (!mounted) return;
            Navigator.pop(context, false);
          },
        ),
        title: const Text(
          "What's your emergency?",
          style: TextStyle(
            color: Color(0xFF313A51),
            fontWeight: FontWeight.w600,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F5FA),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Wrap(
                spacing: 12,
                runSpacing: 12,
                children: emergencyTypes.map((type) {
                  final isSelected = selectedEmergency == type['label'];
                  return GestureDetector(
                    onTap: () => mounted
                        ? setState(() => selectedEmergency = type['label'])
                        : null,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(
                          color: isSelected
                              ? emergencyStrokeSelectedColor
                              : emergencyStrokeColor,
                          width: 1.5,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: type['bgColor'],
                              shape: BoxShape.circle,
                            ),
                            child: Image.asset(
                              type['icon'],
                              height: 20,
                              width: 20,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            type['label'],
                            style: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _descriptionController,
              decoration: InputDecoration(
                hintText: "Description (optional)",
                filled: true,
                fillColor: const Color(0xFFF9F9F9),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(
                    color: emergencyStrokeColor,
                    width: 1.5,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(
                    color: emergencyStrokeColor,
                    width: 1.5,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(
                    color: emergencyStrokeColor,
                    width: 1.5,
                  ),
                ),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 150,
              child: _locationLatLng == null
                  ? const Center(child: CircularProgressIndicator())
                  : ClipRect(
                      child: GoogleMap(
                        initialCameraPosition: _currentCameraPosition!,
                        myLocationEnabled: true,
                        myLocationButtonEnabled: true,
                        zoomControlsEnabled: false,
                        onMapCreated: (controller) {
                          if (!_mapControllerCompleter.isCompleted) {
                            _mapControllerCompleter.complete(controller);
                          }
                        },
                        markers: _markers,
                      ),
                    ),
            ),
            const SizedBox(height: 16),
            Center(
              child: SizedBox(
                width: 130,
                height: 35,
                child: ElevatedButton(
                  onPressed: _saveEmergency,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFB11000),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    "Confirm SOS",
                    style: TextStyle(fontSize: 13, color: Colors.white),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
