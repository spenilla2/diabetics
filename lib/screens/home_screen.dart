import 'package:flutter/material.dart';
import 'package:diabetes_app/screens/glucose_screen.dart';
import 'package:diabetes_app/screens/food_analysis_screen.dart';
import 'package:diabetes_app/screens/activity_screen.dart';
import 'package:diabetes_app/screens/profile_screen.dart';
import 'package:diabetes_app/services/auth_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  final _auth = AuthService();

  final _screens = const [
    GlucoseScreen(),
    FoodAnalysisScreen(),
    ActivityScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Diabetes App'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _auth.signOut(),
          ),
        ],
      ),
      body: _screens[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (i) => setState(() => _currentIndex = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.bloodtype), label: 'Glucosa'),
          NavigationDestination(icon: Icon(Icons.camera_alt), label: 'Alimentos'),
          NavigationDestination(icon: Icon(Icons.fitness_center), label: 'Actividad'),
          NavigationDestination(icon: Icon(Icons.person), label: 'Perfil'),
        ],
      ),
    );
  }
}
