import 'package:flutter/material.dart';
import 'package:recoginzation_app/recognization_screen.dart';
import 'package:recoginzation_app/registered_faces.dart';
import 'package:recoginzation_app/registration_screen.dart';



class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1f4037), Color(0xFF99f2c8)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                const SizedBox(height: 30),

                const Text(
                  'Face ID App',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                const Text(
                  'Secure • Fast • Accurate',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),

                const SizedBox(height: 20),

                Expanded(
                  child: Center(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: Image.asset(
                        'images/logo.png',
                        width: size.width * 0.55,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),

                Column(
                  children: [
                    _button(
                      context,
                      icon: Icons.person_add_alt_1,
                      text: "Register Face",
                      page: const RegistrationScreen(),
                    ),

                    const SizedBox(height: 16),

                    _button(
                      context,
                      icon: Icons.face_retouching_natural,
                      text: "Recognize Face",
                      page: const RecognitionScreen(),
                    ),

                    const SizedBox(height: 16),

                    _button(
                      context,
                      icon: Icons.people,
                      text: "Registered Faces",
                      page: const RegisteredFacesScreen(),
                    ),

                    const SizedBox(height: 30),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _button(
    BuildContext context, {
    required IconData icon,
    required String text,
    Widget? page,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton.icon(
        onPressed: () {
          if (page != null) {
            Navigator.push(context, MaterialPageRoute(builder: (_) => page));
          } else {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(const SnackBar(content: Text("Coming soon 🚀")));
          }
        },
        icon: Icon(icon),
        label: Text(
          text,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black87,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 6,
        ),
      ),
    );
  }
}
