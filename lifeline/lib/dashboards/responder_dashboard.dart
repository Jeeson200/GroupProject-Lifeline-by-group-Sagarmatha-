import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:location/location.dart';
import '../custom_bottom_navbar.dart';
import '../screens/request_details_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/request_history_screen.dart';
import '../screens/live_tracking_screen.dart';

class ResponderDashboardScreen extends StatefulWidget {
  const ResponderDashboardScreen({super.key});

  @override
  ResponderDashboardScreenState createState() =>
      ResponderDashboardScreenState();
}

class ResponderDashboardScreenState extends State<ResponderDashboardScreen> {
  int _selectedIndex = 0;
  LocationData? _responderLocation;
  final Location _locationService = Location();

  @override
  void initState() {
    super.initState();
    _getResponderLocation();
  }

  Future<void> _getResponderLocation() async {
    final loc = await _locationService.getLocation();
    if (mounted) {
      setState(() {
        _responderLocation = loc;
      });
    }
  }

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  Widget _buildPage() {
    switch (_selectedIndex) {
      case 0:
        return _buildDashboardPage();
      case 1:
        return const RequestHistoryScreen();
      case 2:
        return const SettingsScreen();
      case 3:
        return const ProfileScreen();
      default:
        return _buildDashboardPage();
    }
  }

  Stream<List<QueryDocumentSnapshot>> _pastRequestsStream() {
    return FirebaseFirestore.instance
        .collection('emergencies')
        .where('status', whereIn: ['Accepted', 'Resolved', 'Rejected'])
        .snapshots()
        .map((snapshot) => snapshot.docs);
  }

  Stream<List<QueryDocumentSnapshot>> _currentRequestsStream() {
    return FirebaseFirestore.instance
        .collection('emergencies')
        .where('status', isEqualTo: 'Pending')
        .snapshots()
        .map((snapshot) => snapshot.docs);
  }

  String formatDate(Timestamp? timestamp) {
    if (timestamp == null) return '';
    return DateFormat('d MMM yyyy').format(timestamp.toDate());
  }

  Widget _buildDashboardPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Map Section
          SizedBox(
            height: 250,
            child: StreamBuilder<List<QueryDocumentSnapshot>>(
              stream: _currentRequestsStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final currentRequests = snapshot.data ?? [];
                Set<Marker> markers = {};

                for (var doc in currentRequests) {
                  final data = doc.data() as Map<String, dynamic>;
                  final lat = data['latitude'] ?? 0.0;
                  final lng = data['longitude'] ?? 0.0;

                  markers.add(
                    Marker(
                      markerId: MarkerId(doc.id),
                      position: LatLng(lat, lng),
                      infoWindow: InfoWindow(
                        title: data['emergencyType'] ?? 'Emergency',
                        snippet: data['status'] ?? '',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => RequestDetailsScreen(data: data),
                            ),
                          );
                        },
                      ),
                    ),
                  );
                }

                return GoogleMap(
                  initialCameraPosition: CameraPosition(
                    target: _responderLocation != null
                        ? LatLng(
                            _responderLocation!.latitude!,
                            _responderLocation!.longitude!,
                          )
                        : const LatLng(27.7172, 85.3240), // Kathmandu
                    zoom: 12,
                  ),
                  markers: markers,
                  myLocationEnabled: true,
                  myLocationButtonEnabled: true,
                );
              },
            ),
          ),
          const SizedBox(height: 20),

          // Past Requests
          StreamBuilder<List<QueryDocumentSnapshot>>(
            stream: _pastRequestsStream(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final pastRequests = snapshot.data ?? [];
              if (pastRequests.isEmpty) {
                return _buildCard(
                  child: const Text(
                    'No past requests available',
                    style: TextStyle(color: Colors.grey),
                  ),
                );
              }

              return _buildCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Past Requests',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF313A51),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: const [
                        Expanded(
                          child: Text(
                            'Date',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF313A51),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            'Type',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF313A51),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            'Status',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF313A51),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    ...pastRequests.map((doc) {
                      final data = doc.data() as Map<String, dynamic>;
                      final dateString = formatDate(
                        data['createdAt'] as Timestamp?,
                      );

                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                dateString,
                                style: const TextStyle(
                                  color: Color(0xFF313A51),
                                ),
                              ),
                            ),
                            Expanded(
                              child: Text(
                                data['emergencyType'] ?? '',
                                style: const TextStyle(
                                  color: Color(0xFF313A51),
                                ),
                              ),
                            ),
                            Expanded(
                              child: Text(
                                data['status'] ?? '',
                                style: const TextStyle(
                                  color: Color(0xFF313A51),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {},
                        child: const Text('View all'),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),

          const SizedBox(height: 20),
          const Text(
            'List of Requests',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),

          StreamBuilder<List<QueryDocumentSnapshot>>(
            stream: _currentRequestsStream(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final currentRequests = snapshot.data ?? [];
              if (currentRequests.isEmpty) {
                return const Text('No requests available');
              }

              return Column(
                children: List.generate(currentRequests.length, (index) {
                  final data =
                      currentRequests[index].data() as Map<String, dynamic>;
                  final dateString = formatDate(
                    data['createdAt'] as Timestamp?,
                  );

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _buildRequestItem(
                      'Request ${index + 1}',
                      () => _acceptRequest(currentRequests[index].id, data),
                      () => _rejectRequest(currentRequests[index].id),
                      emergencyData: {...data, 'dateString': dateString},
                    ),
                  );
                }),
              );
            },
          ),
        ],
      ),
    );
  }

  Future<void> _acceptRequest(
    String requestId,
    Map<String, dynamic> data,
  ) async {
    await FirebaseFirestore.instance
        .collection('emergencies')
        .doc(requestId)
        .update({'status': 'Accepted'});

    if (!mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => LiveTrackingScreen(
          role: 'responder',
          counterpartName: data['userName'] ?? 'User',
          counterpartLatitude: data['latitude'] ?? 0.0,
          counterpartLongitude: data['longitude'] ?? 0.0,
          distanceKm: 0.0,
          etaMinutes: 0,
          emergencyType: data['emergencyType'] ?? 'Unknown',
        ),
      ),
    );
  }

  Future<void> _rejectRequest(String requestId) async {
    await FirebaseFirestore.instance
        .collection('emergencies')
        .doc(requestId)
        .update({'status': 'Rejected'});
  }

  Widget _buildCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5FA),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: const Color.fromRGBO(0, 0, 0, 0.05),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildRequestItem(
    String title,
    VoidCallback onAccept,
    VoidCallback onReject, {
    required Map<String, dynamic> emergencyData,
  }) {
    return _buildCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF313A51),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  emergencyData['dateString'] ?? '',
                  style: const TextStyle(color: Color(0xFF313A51)),
                ),
                const SizedBox(height: 4),
                Text(
                  emergencyData['emergencyType'] ?? '',
                  style: const TextStyle(color: Color(0xFF313A51)),
                ),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            RequestDetailsScreen(data: emergencyData),
                      ),
                    );
                  },
                  icon: const Icon(
                    Icons.search,
                    size: 18,
                    color: Color(0xFF5793DF),
                  ),
                  label: const Text(
                    'View Details',
                    style: TextStyle(color: Color(0xFF5793DF)),
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              SizedBox(
                width: 132,
                height: 29,
                child: ElevatedButton(
                  onPressed: onAccept,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF27733E),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: EdgeInsets.zero,
                  ),
                  child: const Text(
                    'Accept',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: 132,
                height: 29,
                child: ElevatedButton(
                  onPressed: onReject,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFB11000),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: EdgeInsets.zero,
                  ),
                  child: const Text(
                    'Reject',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),
            ],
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
}
