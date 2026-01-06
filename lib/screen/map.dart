import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  final supabase = Supabase.instance.client;

  Future<List<Map<String, dynamic>>> fetchMaps() async {
    final response = await supabase.from('maps').select();
    return (response as List).map((e) => e as Map<String, dynamic>).toList();
  }

  Future<void> openGoogleMaps(double lat, double lon) async {
    final url = Uri.parse(
      "https://www.google.com/maps/search/?api=1&query=$lat,$lon",
    );
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      throw 'Could not launch $url';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Map Places')),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: fetchMaps(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }

          final places = snapshot.data ?? [];

          if (places.isEmpty) {
            return const Center(child: Text("No places found"));
          }

          return ListView.builder(
            itemCount: places.length,
            itemBuilder: (context, index) {
              final place = places[index];
              final placeName = place['place_name'] ?? '';
              final location = place['location'] ?? '';
              final lat = place['lat']?.toDouble();
              final lon = place['lon']?.toDouble();

              return Card(
                margin: const EdgeInsets.all(10),
                child: ListTile(
                  title: Text(placeName),
                  subtitle: Text(location),
                  trailing: (lat != null && lon != null)
                      ? TextButton(
                          onPressed: () => openGoogleMaps(lat, lon),
                          child: const Text("Open in Maps"),
                        )
                      : const Text("No Location"),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
