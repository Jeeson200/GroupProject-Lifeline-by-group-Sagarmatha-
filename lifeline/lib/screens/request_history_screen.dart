// lib/screens/request_history_screen.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class RequestHistoryScreen extends StatelessWidget {
  const RequestHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Center(
        child: Text('Please log in to see your request history'),
      );
    }

    // Firestore query: only show accepted, declined, resolved requests
    final requestsRef = FirebaseFirestore.instance
        .collection(
          'requests',
        ) // replace with 'emergencies' if you kept that collection
        .where('userId', isEqualTo: user.uid)
        .where('status', whereIn: ['accepted', 'pending', 'resolved'])
        .orderBy('createdAt', descending: true);

    return StreamBuilder<QuerySnapshot>(
      stream: requestsRef.snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(child: Text('No requests found'));
        }

        final requests = snapshot.data!.docs;

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: requests.length,
          itemBuilder: (context, index) {
            final request = requests[index];
            final location = request['location'] ?? 'Unknown';
            final status = request['status'] ?? 'Pending';
            final timestamp = request['createdAt'] != null
                ? (request['createdAt'] as Timestamp).toDate()
                : DateTime.now();
            final description = request['description'] ?? '';

            Color statusColor;
            switch (status) {
              case 'accepted':
                statusColor = Colors.green;
                break;
              case 'declined':
                statusColor = Colors.red;
                break;
              case 'resolved':
                statusColor = Colors.grey;
                break;
              default:
                statusColor = Colors.black;
            }

            return Card(
              margin: const EdgeInsets.symmetric(vertical: 8),
              child: ListTile(
                title: Text('Location: $location'),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (description.isNotEmpty)
                      Text('Description: $description'),
                    Text(
                      'Status: ${status[0].toUpperCase()}${status.substring(1)}',
                      style: TextStyle(
                        color: statusColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text('Time: ${timestamp.toLocal().toString()}'),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
