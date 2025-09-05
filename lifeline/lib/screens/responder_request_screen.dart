import 'package:flutter/material.dart';

class ResponderRequestScreen extends StatefulWidget {
  const ResponderRequestScreen({super.key});

  @override
  ResponderRequestScreenState createState() => ResponderRequestScreenState();
}

class ResponderRequestScreenState extends State<ResponderRequestScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedRole = 'All';

  final List<Map<String, dynamic>> _exampleRequests = [
    {
      'responderName': 'John Doe',
      'role': 'Firefighter',
      'cvLink': 'link_to_john_cv.pdf',
    },
    {
      'responderName': 'Jane Smith',
      'role': 'Paramedic',
      'cvLink': 'link_to_jane_cv.pdf',
    },
    {
      'responderName': 'Alex Johnson',
      'role': 'Police Officer',
      'cvLink': 'link_to_alex_cv.pdf',
    },
    {
      'responderName': 'Emily Davis',
      'role': 'Firefighter',
      'cvLink': 'link_to_emily_cv.pdf',
    },
  ];

  List<String> get _roles {
    final roles = _exampleRequests
        .map((e) => e['role'].toString())
        .toSet()
        .toList();
    roles.sort();
    return ['All', ...roles];
  }

  List<Map<String, dynamic>> get _filteredRequests {
    return _exampleRequests.where((data) {
      final nameMatch = (data['responderName'] ?? '')
          .toString()
          .toLowerCase()
          .contains(_searchQuery);
      final roleMatch = _selectedRole == 'All' || data['role'] == _selectedRole;
      return nameMatch && roleMatch;
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.trim().toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _acceptRequest(String name) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Accepted request from $name')));
  }

  void _rejectRequest(String name) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Rejected request from $name')));
  }

  Widget _buildCard(Map<String, dynamic> data) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data['responderName'] ?? 'Unknown Responder',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    data['role'] ?? 'Role not specified',
                    style: const TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 6),
                  GestureDetector(
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Viewing CV: ${data['cvLink']}'),
                        ),
                      );
                    },
                    child: Text(
                      'View CV',
                      style: TextStyle(
                        color: Colors.blue.shade700,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Column(
              children: [
                SizedBox(
                  width: 135.71,
                  height: 29, // ✅ fixed height
                  child: ElevatedButton(
                    onPressed: () => _acceptRequest(data['responderName']),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF27733E),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: EdgeInsets.zero,
                    ),
                    child: const Text(
                      'Accept',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: 135.71,
                  height: 29, // ✅ fixed height
                  child: ElevatedButton(
                    onPressed: () => _rejectRequest(data['responderName']),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFB11000),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: EdgeInsets.zero,
                    ),
                    child: const Text(
                      'Reject',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredRequests;

    return Scaffold(
      backgroundColor: const Color(0xFFFEFCFA),
      appBar: AppBar(
        title: const Text(
          'Responder Requests',
          style: TextStyle(color: Colors.black),
        ),
        backgroundColor: const Color(0xFFF5F5FA),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search responders...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade400),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade400),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.blue),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4),
            child: DropdownButtonFormField<String>(
              value: _selectedRole,
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade400),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade400),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.blue),
                ),
              ),
              items: _roles
                  .map(
                    (role) => DropdownMenuItem<String>(
                      value: role,
                      child: Text(role),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                setState(() {
                  _selectedRole = value ?? 'All';
                });
              },
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? const Center(child: Text('No responder requests found'))
                : ListView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    children: filtered.map((data) => _buildCard(data)).toList(),
                  ),
          ),
        ],
      ),
    );
  }
}
