// signup_screen.dart
// ignore_for_file: use_build_context_synchronously, deprecated_member_use

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'auth_wrapper.dart'; // <-- Import AuthWrapper

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  SignupScreenState createState() => SignupScreenState();
}

class SignupScreenState extends State<SignupScreen> {
  bool _obscureTextPassword = true;
  bool _obscureTextConfirm = true;
  String? _selectedRole;

  final _formKey = GlobalKey<FormState>();

  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // ------------------- Signup & Firestore ------------------- //
  Future<bool> _signupWithFirebase(
    String fullName,
    String email,
    String phone,
    String password,
    String? role,
  ) async {
    try {
      // 1️⃣ Create user in Firebase Auth
      UserCredential userCredential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(email: email, password: password);

      await userCredential.user?.updateDisplayName(fullName);

      // 2️⃣ Save user details in Firestore
      await FirebaseFirestore.instance
          .collection('users')
          .doc(userCredential.user!.uid)
          .set({
            'full_name': fullName,
            'email': email,
            'phone': phone,
            'role': role ?? 'user',
            'createdAt': FieldValue.serverTimestamp(),
          });

      // 3️⃣ Add to responders collection if role is responder
      if (role == 'responder') {
        await FirebaseFirestore.instance.collection('responders').add({
          'full_name': fullName,
          'email': email,
          'phone': phone,
          'location': {'latitude': 0.0, 'longitude': 0.0},
          'status': 'Available',
          'created_at': FieldValue.serverTimestamp(),
        });
        debugPrint('Responder added to responders collection');
      }

      return true;
    } on FirebaseAuthException catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Signup failed: ${e.message}')));
      return false;
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Unexpected error: $e')));
      return false;
    }
  }

  // ------------------- Build UI ------------------- //
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFEFCFA),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 41.0, vertical: 50),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 150,
                    height: 150,
                    child: Image.asset(
                      'assets/lifeline_logo.png',
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(height: 30),
                  const Text(
                    'Create your Account',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 24,
                      color: Color(0xFFA30000),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Full name
                  _buildInputBox(
                    controller: _fullNameController,
                    hintText: 'Full Name',
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your full name';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 10),

                  // Email
                  _buildInputBox(
                    controller: _emailController,
                    hintText: 'Email',
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your email';
                      }
                      if (!RegExp(
                        r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                      ).hasMatch(value)) {
                        return 'Please enter a valid email';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 10),

                  // Phone
                  _buildInputBox(
                    controller: _phoneController,
                    hintText: 'Phone Number',
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your phone number';
                      }
                      if (!RegExp(r'^\+?\d{10,15}$').hasMatch(value)) {
                        return 'Please enter a valid phone number';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 10),

                  // Password
                  _buildInputBox(
                    controller: _passwordController,
                    hintText: 'Password',
                    obscureText: _obscureTextPassword,
                    toggleVisibility: () {
                      setState(() {
                        _obscureTextPassword = !_obscureTextPassword;
                      });
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your password';
                      }
                      if (value.length < 6) {
                        return 'Password must be at least 6 characters';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 10),

                  // Confirm Password
                  _buildInputBox(
                    controller: _confirmPasswordController,
                    hintText: 'Confirm Password',
                    obscureText: _obscureTextConfirm,
                    toggleVisibility: () {
                      setState(() {
                        _obscureTextConfirm = !_obscureTextConfirm;
                      });
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please confirm your password';
                      }
                      if (value != _passwordController.text) {
                        return 'Passwords do not match';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 10),

                  _buildRoleSelector(),
                  const SizedBox(height: 20),
                  _buildSignUpButton(),
                  const SizedBox(height: 20),

                  const Text(
                    '- or sign up with -',
                    style: TextStyle(color: Colors.black54),
                  ),
                  const SizedBox(height: 10),
                  _buildSocialIcons(),

                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'Already have an account?',
                        style: TextStyle(color: Colors.black),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.pushNamed(context, '/login');
                        },
                        child: const Text(
                          'Login',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            color: Color(0xFFA30000),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ------------------- Widgets ------------------- //

  Widget _buildInputBox({
    required TextEditingController controller,
    required String hintText,
    bool obscureText = false,
    VoidCallback? toggleVisibility,
    String? Function(String?)? validator,
  }) {
    return Container(
      width: 308,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(5),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.5),
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: TextFormField(
        controller: controller,
        obscureText: obscureText,
        validator: validator,
        style: const TextStyle(color: Color(0xFFAAAAAA)),
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: const TextStyle(color: Color(0xFFAAAAAA)),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 12,
          ),
          suffixIcon: toggleVisibility != null
              ? IconButton(
                  icon: Icon(
                    obscureText ? Icons.visibility : Icons.visibility_off,
                    color: Colors.grey,
                  ),
                  onPressed: toggleVisibility,
                )
              : null,
        ),
        autovalidateMode: AutovalidateMode.onUserInteraction,
      ),
    );
  }

  Widget _buildRoleSelector() {
    return Container(
      width: 308,
      alignment: Alignment.centerLeft,
      child: Row(
        children: [
          _buildRoleOption('responder'),
          const SizedBox(width: 20),
          _buildRoleOption('admin'),
        ],
      ),
    );
  }

  Widget _buildRoleOption(String role) {
    return Row(
      children: [
        GestureDetector(
          onTap: () {
            setState(() {
              _selectedRole = _selectedRole == role ? null : role;
            });
          },
          child: Icon(
            _selectedRole == role
                ? Icons.radio_button_checked
                : Icons.radio_button_unchecked,
            color: _selectedRole == role
                ? const Color(0xFFA30000)
                : Colors.grey,
          ),
        ),
        const SizedBox(width: 6),
        GestureDetector(
          onTap: () {
            setState(() {
              _selectedRole = role;
            });
          },
          child: Text(
            role[0].toUpperCase() + role.substring(1),
            style: const TextStyle(fontFamily: 'Inter', color: Colors.black),
          ),
        ),
      ],
    );
  }

  Widget _buildSignUpButton() {
    return Container(
      width: 308,
      height: 43,
      decoration: BoxDecoration(
        color: const Color(0xFFB11000),
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.5),
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          padding: EdgeInsets.zero,
        ),
        onPressed: () async {
          if (_formKey.currentState!.validate()) {
            final roleToSend = _selectedRole ?? 'user';
            bool success = await _signupWithFirebase(
              _fullNameController.text.trim(),
              _emailController.text.trim(),
              _phoneController.text.trim(),
              _passwordController.text,
              roleToSend,
            );
            if (success) {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const AuthWrapper()),
              );
            }
          }
        },
        child: const Text(
          'Sign Up',
          style: TextStyle(
            fontFamily: 'Inter',
            color: Colors.white,
            fontSize: 16,
          ),
        ),
      ),
    );
  }

  Widget _buildSocialIcons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildSocialIcon('assets/google.png', 'Google signup coming soon'),
        _buildSocialIcon('assets/facebook.png', 'Facebook signup coming soon'),
        _buildSocialIcon('assets/x.png', 'X signup coming soon'),
      ],
    );
  }

  Widget _buildSocialIcon(String assetPath, String message) {
    return IconButton(
      icon: Image.asset(assetPath, width: 32, height: 32),
      onPressed: () {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(message)));
      },
    );
  }
}
