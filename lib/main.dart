import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'screen/heritage.dart';
import 'screen/plants.dart';
import 'screen/hotels.dart';
import 'screen/attractions.dart';
import 'screen/map.dart';
import 'screen/chat_screen.dart';
import 'supabase_client.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Supabase
  await initSupabase();

  // Run app
  runApp(const IncredibleIndiaApp());
}

class IncredibleIndiaApp extends StatelessWidget {
  const IncredibleIndiaApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Incredible India',
      theme: ThemeData(
        primaryColor: const Color(0xFF800000),
        fontFamily: 'Georgia',
        scaffoldBackgroundColor: const Color(0xFFF5F1E7),
      ),
      initialRoute: '/', // Root route
      routes: {
        '/': (context) => const IncredibleIndiaScreen(),
        '/heritage': (context) => HeritagePage(),
        '/plants': (context) => PlantsPage(),
        '/hotels': (context) => HotelsPage(),
        '/attractions': (context) => AttractionsPage(),
        '/map': (context) => MapPage(),
        '/aichat': (context) => ChatScreen(),
      },
    );
  }
}

class IncredibleIndiaScreen extends StatefulWidget {
  const IncredibleIndiaScreen({Key? key}) : super(key: key);

  @override
  State<IncredibleIndiaScreen> createState() => _IncredibleIndiaScreenState();
}

class _IncredibleIndiaScreenState extends State<IncredibleIndiaScreen> {
  bool isLoading = true;

  @override
  void initState() {
    super.initState();

    // Simulate loading (or you can fetch Supabase data here)
    Future.delayed(const Duration(seconds: 2), () {
      setState(() {
        isLoading = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('IND Turist Guid'),
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFB22222), Color(0xFF800000)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        backgroundColor: const Color(0xFF800000),

        actions: [
          IconButton(
            onPressed: () {
              Navigator.pushNamed(context, '/aichat');
            },
            icon: Icon(Icons.chat_outlined),
            color: Colors.white,
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: ListView(
                children: [
                  const Text(
                    'Explore Incredible India 🇮🇳',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,

                      color: Color(0xFF800000),
                    ),
                  ),
                  const SizedBox(height: 20),
                  _buildMenuButton(context, 'Heritage', '/heritage'),
                  _buildMenuButton(context, 'Plants', '/plants'),
                  _buildMenuButton(context, 'Hotels', '/hotels'),
                  _buildMenuButton(context, 'Attractions', '/attractions'),
                  _buildMenuButton(context, 'Map', '/map'),
                  _buildMenuButton(context, 'Chat Help', '/aichat'),
                ],
              ),
            ),
    );
  }

  Widget _buildMenuButton(BuildContext context, String title, String route) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFFB22222),
              Color(0xFF800000),
              Color(0xFFB22222),
            ], // Maroon to Firebrick
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onPressed: () {
            Navigator.pushNamed(context, route);
          },
          child: Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              letterSpacing: 1,
            ),
          ),
        ),
      ),
    );
  }
}
