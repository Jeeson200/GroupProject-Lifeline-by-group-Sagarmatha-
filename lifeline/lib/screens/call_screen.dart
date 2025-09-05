import 'package:flutter/material.dart';

class CallScreen extends StatelessWidget {
  final String responderName;
  const CallScreen({super.key, required this.responderName});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFEFCFA),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            responderName,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            "calling...",
            style: TextStyle(fontSize: 16, color: Colors.black54),
          ),
          const SizedBox(height: 24),
          const CircleAvatar(
            radius: 50,
            backgroundColor: Colors.grey,
            child: Icon(Icons.person, size: 60, color: Colors.white),
          ),
          const SizedBox(height: 50),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: const [
              CircleAvatar(
                radius: 30,
                backgroundColor: Color(0xFFF2F2F2),
                child: Icon(Icons.speaker, color: Colors.black87),
              ),
              CircleAvatar(
                radius: 30,
                backgroundColor: Color(0xFFF2F2F2),
                child: Icon(Icons.mic_off, color: Colors.black87),
              ),
            ],
          ),
          const SizedBox(height: 50),
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: const CircleAvatar(
              radius: 35,
              backgroundColor: Color(0xFFB11000),
              child: Icon(Icons.call_end, color: Colors.white, size: 28),
            ),
          ),
        ],
      ),
    );
  }
}
