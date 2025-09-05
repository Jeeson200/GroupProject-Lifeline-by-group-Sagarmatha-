import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class RequestDetailsScreen extends StatefulWidget {
  final Map<String, dynamic>? data;
  final int? requestNumber; // Added for "Request 1", "Request 2" labeling

  const RequestDetailsScreen({super.key, this.data, this.requestNumber});

  @override
  State<RequestDetailsScreen> createState() => _RequestDetailsScreenState();
}

class _RequestDetailsScreenState extends State<RequestDetailsScreen> {
  String userName = 'Loading...';

  @override
  void initState() {
    super.initState();
    _fetchUserName();
  }

  Future<void> _fetchUserName() async {
    if (widget.data?['userId'] != null) {
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.data!['userId'])
          .get();
      if (mounted && userDoc.exists) {
        setState(() {
          userName = userDoc.data()?['full_name'] ?? 'Unknown';
        });
      }
    } else {
      setState(() {
        userName = 'Unknown';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.data == null) {
      return const Scaffold(body: Center(child: Text('No details available')));
    }

    final double latitude = widget.data!['latitude'] ?? 0.0;
    final double longitude = widget.data!['longitude'] ?? 0.0;
    final LatLng mapLocation = LatLng(latitude, longitude);

    return Scaffold(
      backgroundColor: const Color(0xFFFEFCFA),
      appBar: PreferredSize(
        preferredSize: const Size(double.infinity, 50),
        child: AppBar(
          automaticallyImplyLeading: true,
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            Text(
              'Request ${widget.requestNumber ?? ''} Details',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF313A51),
              ),
            ),
            const SizedBox(height: 16),

            // Request Info Cards
            _buildInfoRow('User', userName),
            _buildInfoRow('Type', widget.data!['emergencyType'] ?? 'N/A'),
            _buildInfoRow('Status', widget.data!['status'] ?? 'N/A'),
            _buildInfoRow('Location', widget.data!['location'] ?? 'N/A'),
            _buildInfoRow('Date', widget.data!['dateString'] ?? 'N/A'),
            _buildInfoRow('Description', widget.data!['description'] ?? 'N/A'),

            const SizedBox(height: 16),

            // Map
            Container(
              height: 200,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: const Color(0xFFF5F5FA),
              ),
              child: GoogleMap(
                initialCameraPosition: CameraPosition(
                  target: mapLocation,
                  zoom: 12,
                ),
                markers: {
                  Marker(
                    markerId: const MarkerId('emergencyLocation'),
                    position: mapLocation,
                    icon: BitmapDescriptor.defaultMarkerWithHue(
                      BitmapDescriptor.hueRed,
                    ),
                  ),
                },
                onMapCreated: (GoogleMapController controller) {},
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () {
                // Optional: logic to view larger map
              },
              child: const Text(
                'View larger map',
                style: TextStyle(color: Color(0xFF5793DF)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Reusable info row for consistency
  Widget _buildInfoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$title:',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFF313A51),
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: Color(0xFF313A51)),
            ),
          ),
        ],
      ),
    );
  }
}
