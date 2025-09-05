import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ManageResponderScreen extends StatefulWidget {
  const ManageResponderScreen({super.key});

  @override
  State<ManageResponderScreen> createState() => _ManageResponderScreenState();
}

class _ManageResponderScreenState extends State<ManageResponderScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  String? _selectedResponderId;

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
      body: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            color: const Color(0xFFFEFCFA),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    icon: const Icon(
                      Icons.arrow_back,
                      color: Color(0xFFB11000),
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
                const Text(
                  'Manage Responders',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Table + buttons
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  // Table container
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xffF5F5FA),
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: const Color.fromARGB(15, 0, 0, 0),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: StreamBuilder<QuerySnapshot>(
                        stream: _firestore
                            .collection('responders')
                            .orderBy('full_name')
                            .snapshots(),
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          }
                          if (!snapshot.hasData ||
                              snapshot.data!.docs.isEmpty) {
                            return const Center(
                              child: Text("No responders found."),
                            );
                          }

                          final responders = snapshot.data!.docs;

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // Table header
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                  horizontal: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFB11000),
                                  border: Border.all(
                                    color: const Color(0xFFEFEFEF),
                                  ),
                                  borderRadius: const BorderRadius.only(
                                    topLeft: Radius.circular(14),
                                    topRight: Radius.circular(14),
                                  ),
                                ),
                                child: Row(
                                  children: const [
                                    Expanded(
                                      child: Text(
                                        'Name',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: Text(
                                        'Role',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: Text(
                                        'View Responder Logs',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // Scrollable data rows
                              Expanded(
                                child: ListView.builder(
                                  itemCount: responders.length,
                                  itemBuilder: (context, index) {
                                    var responder = responders[index];
                                    var data =
                                        responder.data()
                                            as Map<String, dynamic>;
                                    bool isSelected =
                                        _selectedResponderId == responder.id;

                                    return GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          _selectedResponderId = responder.id;
                                        });
                                      },
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: isSelected
                                              ? Colors.grey.shade300
                                              : Colors.white,
                                          border: Border(
                                            bottom: BorderSide(
                                              color: const Color(0xFFEFEFEF),
                                            ),
                                          ),
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 12,
                                          horizontal: 8,
                                        ),
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                data['full_name'] ?? 'Unknown',
                                              ),
                                            ),
                                            Expanded(
                                              child: Text(data['role'] ?? '-'),
                                            ),
                                            Expanded(
                                              child: TextButton(
                                                onPressed: () {
                                                  debugPrint(
                                                    "View logs for ${data['full_name']}",
                                                  );
                                                  // Navigate to logs screen
                                                },
                                                child: const Text(
                                                  'View Logs',
                                                  style: TextStyle(
                                                    color: Color(0xFFB11000),
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Edit Responder button
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () async {
                        if (_selectedResponderId != null) {
                          var responderDoc = _firestore
                              .collection('responders')
                              .doc(_selectedResponderId);
                          final doc = await responderDoc.get();
                          if (!mounted) return;

                          if (doc.exists) {
                            var data = doc.data()!;
                            final nameController = TextEditingController(
                              text: data['full_name'],
                            );
                            final roleController = TextEditingController(
                              text: data['role'],
                            );

                            showDialog(
                              context: context,
                              builder: (context) {
                                return AlertDialog(
                                  backgroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  title: const Text(
                                    "Edit Responder",
                                    style: TextStyle(
                                      color: Color(0xFFB11000),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  content: SingleChildScrollView(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        TextField(
                                          controller: nameController,
                                          decoration: const InputDecoration(
                                            labelText: 'Full Name',
                                            border: OutlineInputBorder(),
                                          ),
                                        ),
                                        const SizedBox(height: 12),
                                        TextField(
                                          controller: roleController,
                                          decoration: const InputDecoration(
                                            labelText: 'Role',
                                            border: OutlineInputBorder(),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(context),
                                      child: const Text(
                                        "Cancel",
                                        style: TextStyle(
                                          color: Color(0xFFB11000),
                                        ),
                                      ),
                                    ),
                                    ElevatedButton(
                                      onPressed: () async {
                                        try {
                                          await responderDoc.update({
                                            'full_name': nameController.text,
                                            'role': roleController.text,
                                          });
                                          Navigator.pop(context);
                                        } catch (e) {
                                          debugPrint(
                                            "Error updating responder: $e",
                                          );
                                        }
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(
                                          0xFFB11000,
                                        ),
                                      ),
                                      child: const Text("Save"),
                                    ),
                                  ],
                                );
                              },
                            );
                          }
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFB11000),
                        shadowColor: Colors.black,
                        elevation: 4,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        "Edit Responder",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Delete Responder button
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () async {
                        if (_selectedResponderId != null) {
                          try {
                            await _firestore
                                .collection('responders')
                                .doc(_selectedResponderId)
                                .delete();
                            setState(() => _selectedResponderId = null);
                          } catch (e) {
                            debugPrint("Error deleting responder: $e");
                          }
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        shadowColor: Colors.black,
                        elevation: 4,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        "Delete Responder",
                        style: TextStyle(
                          color: Color(0xFFB11000),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
