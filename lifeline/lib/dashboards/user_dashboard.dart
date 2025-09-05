import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../custom_bottom_navbar.dart';
import '../screens/profile_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/request_history_screen.dart';
import '../screens/emergency_details_screen.dart';
import '../screens/live_tracking_screen.dart'; // updated import

class UserDashboard extends StatefulWidget {
  final String currentUserId; // Pass logged-in user id

  const UserDashboard({super.key, required this.currentUserId});

  @override
  UserDashboardState createState() => UserDashboardState();
}

class UserDashboardState extends State<UserDashboard>
    with SingleTickerProviderStateMixin {
  bool isSOSPressed = false;
  Timer? _sosTimer;
  int _selectedIndex = 0;

  late AnimationController _rippleController;
  final String currentLocation = 'Kathmandu';

  @override
  void initState() {
    super.initState();
    _rippleController =
        AnimationController(vsync: this, duration: const Duration(seconds: 2))
          ..addStatusListener((status) {
            if (status == AnimationStatus.completed) {
              _rippleController.reset();
              if (isSOSPressed) _rippleController.forward();
            }
          });
  }

  void _startSosTimer() {
    setState(() => isSOSPressed = true);
    _rippleController.forward();

    _sosTimer = Timer(const Duration(seconds: 3), () async {
      if (!mounted) return;

      final result = await Navigator.push<Map<String, dynamic>>(
        context,
        MaterialPageRoute(
          builder: (context) =>
              EmergencyDetailsScreen(location: currentLocation),
        ),
      );

      if (!mounted) return;

      if (result != null && result['confirmed'] == true) {
        // Save to Firestore with default responder info for testing
        final docRef = FirebaseFirestore.instance
            .collection('emergencies')
            .doc();
        await docRef.set({
          'userId': widget.currentUserId,
          'responderName': 'Test Responder', // temporary for testing
          'responderLocation': 'Kathmandu',
          'responderLatitude': 27.7172, // Kathmandu latitude
          'responderLongitude': 85.3240, // Kathmandu longitude
          'responderDistance': 0.0,
          'emergencyType': result['emergencyType'],
          'description': result['description'] ?? '',
          'status': 'ongoing',
          'createdAt': FieldValue.serverTimestamp(),
        });
      }

      setState(() {
        isSOSPressed = false;
      });
      _rippleController.reset();
    });
  }

  void _cancelSosTimer() {
    _sosTimer?.cancel();
    setState(() => isSOSPressed = false);
    _rippleController.reset();
    debugPrint('SOS Cancelled');
  }

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  Widget _buildPage() {
    switch (_selectedIndex) {
      case 0:
        return _buildEmergencyTab();
      case 1:
        return const RequestHistoryScreen();
      case 2:
        return const SettingsScreen();
      case 3:
        return const ProfileScreen();
      default:
        return _buildEmergencyTab();
    }
  }

  Widget _buildEmergencyTab() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Current Location',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          Text(
            currentLocation,
            style: const TextStyle(fontSize: 14, color: Colors.blue),
          ),
          const SizedBox(height: 20),
          const Text(
            'Are you in an emergency?',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),

          // SOS Button Area
          Container(
            height: 372.36,
            decoration: BoxDecoration(
              color: const Color(0xFFF5F5FA),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Center(
              child: SizedBox(
                width: 240,
                height: 240,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 240,
                      height: 240,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5F5FA),
                        shape: BoxShape.circle,
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x80FFFFFF),
                            offset: Offset(-4, -5),
                            blurRadius: 15,
                            spreadRadius: 1,
                          ),
                          BoxShadow(
                            color: Color(0x80AAAACC),
                            offset: Offset(5, 5),
                            blurRadius: 15,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                    ),
                    if (isSOSPressed)
                      ...List.generate(3, (i) {
                        final delay = i * 0.3;
                        return AnimatedBuilder(
                          animation: _rippleController,
                          builder: (context, child) {
                            double progress = (_rippleController.value - delay)
                                .clamp(0.0, 1.0);
                            final double minSize = 160;
                            final double maxSize = 240;
                            final size =
                                minSize + progress * (maxSize - minSize);
                            return Container(
                              width: size,
                              height: size,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: RadialGradient(
                                  colors: [
                                    Colors.red.withAlpha(
                                      (120 * (1 - progress)).toInt(),
                                    ),
                                    Colors.red.withAlpha(0),
                                  ],
                                  stops: const [0.3, 1],
                                ),
                              ),
                            );
                          },
                        );
                      }),
                    GestureDetector(
                      onLongPressStart: (_) => _startSosTimer(),
                      onLongPressEnd: (_) => _cancelSosTimer(),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 100),
                        width: 160,
                        height: 160,
                        decoration: BoxDecoration(
                          color: const Color(0xFFB11000),
                          shape: BoxShape.circle,
                          boxShadow: isSOSPressed
                              ? [
                                  const BoxShadow(
                                    color: Color(0x80C12C1E),
                                    offset: Offset(-3, -3),
                                    blurRadius: 8,
                                    spreadRadius: 1,
                                  ),
                                  const BoxShadow(
                                    color: Color(0x80B11000),
                                    offset: Offset(3, 3),
                                    blurRadius: 8,
                                    spreadRadius: 1,
                                  ),
                                ]
                              : [
                                  const BoxShadow(
                                    color: Color(0x80B11000),
                                    offset: Offset(-3, -3),
                                    blurRadius: 8,
                                    spreadRadius: 1,
                                  ),
                                  const BoxShadow(
                                    color: Color(0x80C12C1E),
                                    offset: Offset(3, 3),
                                    blurRadius: 8,
                                    spreadRadius: 1,
                                  ),
                                ],
                        ),
                        child: const Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'SOS',
                                style: TextStyle(
                                  fontSize: 40,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(height: 8),
                              Text(
                                'press 3 second',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w400,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Ongoing Request Stream from Firestore
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('emergencies')
                .where('userId', isEqualTo: widget.currentUserId)
                .where('status', isEqualTo: 'ongoing')
                .snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) return const SizedBox();
              final docs = snapshot.data!.docs;
              if (docs.isEmpty) return const SizedBox();

              final data = docs.first.data() as Map<String, dynamic>;

              // Default values
              final responderName = data['responderName'] ?? 'Not Assigned';
              final responderLatitude = data['responderLatitude'] ?? 27.7172;
              final responderLongitude = data['responderLongitude'] ?? 85.3240;
              final responderDistance = (data['responderDistance'] ?? 0.0)
                  .toDouble();

              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Ongoing Request',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text('Responder: $responderName'),
                          Text(
                            'Distance: ${responderDistance.toStringAsFixed(1)} km',
                          ),
                          const SizedBox(height: 8),
                          GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => LiveTrackingScreen(
                                    role: 'user', // pass current role
                                    counterpartName: responderName,
                                    counterpartLatitude: responderLatitude,
                                    counterpartLongitude: responderLongitude,
                                    distanceKm: responderDistance,
                                    etaMinutes: 4,
                                    emergencyType:
                                        data['emergencyType'] ?? 'Unknown',
                                  ),
                                ),
                              );
                            },
                            child: const Text(
                              'Track',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.blue,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFEFCFA),
      appBar: PreferredSize(
        preferredSize: const Size(double.infinity, 50),
        child: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: const Color(0xFFF5F5FA),
          elevation: 0,
          title: Row(children: [Image.asset('assets/logo.png', height: 50)]),
          actions: [
            IconButton(
              icon: const Icon(Icons.notifications),
              onPressed: () => debugPrint('Notifications pressed'),
            ),
          ],
        ),
      ),
      body: _buildPage(),
      bottomNavigationBar: CustomBottomNavBar(
        selectedIndex: _selectedIndex,
        onItemTapped: _onItemTapped,
      ),
    );
  }

  @override
  void dispose() {
    _sosTimer?.cancel();
    _rippleController.dispose();
    super.dispose();
  }
}
