// auth_wrapper.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'dashboards/admin_dashboard.dart';
import 'dashboards/responder_dashboard.dart';
import 'dashboards/user_dashboard.dart';
import 'login_screen.dart';

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  User? user;
  String? role;
  bool checkingRole = true;

  @override
  void initState() {
    super.initState();
    _checkCurrentUser();
  }

  Future<void> _checkCurrentUser() async {
    user = FirebaseAuth.instance.currentUser;

    if (user != null) {
      try {
        final doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user!.uid)
            .get();
        role = doc.exists ? doc['role'] ?? 'user' : 'user';
      } catch (e) {
        role = 'user'; // fallback role if Firestore fails
      }
    }

    setState(() {
      checkingRole = false; // done fetching
    });
  }

  @override
  Widget build(BuildContext context) {
    // 1️⃣ Show login if no user
    if (user == null) {
      return const LoginScreen();
    }

    // 2️⃣ Show loading while fetching role
    if (checkingRole) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    // 3️⃣ Navigate based on role
    switch (role) {
      case 'admin':
        return const AdminDashboard();
      case 'responder':
        return const ResponderDashboardScreen();
      default:
        return UserDashboard(currentUserId: user!.uid); // ✅ Pass user ID
    }
  }
}
