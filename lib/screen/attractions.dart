import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:indiad/screen/ParkDetailPage.dart';
import 'package:url_launcher/url_launcher.dart';

class AttractionsPage extends StatefulWidget {
  @override
  _AttractionsPageState createState() => _AttractionsPageState();
}

class _AttractionsPageState extends State<AttractionsPage> {
  Position? _currentPosition;
  List<dynamic> _places = [];
  bool _loading = true;

  // Supabase details
  final String supabaseUrl =
      "https://wrpnfgedgooawtfrwpue.supabase.co/rest/v1/parks";
  final String supabaseKey =
      "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6IndycG5mZ2VkZ29vYXd0ZnJ3cHVlIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTkxNjAyOTgsImV4cCI6MjA3NDczNjI5OH0.cBLuBOeFCjw5d--0tt9vZki0Z7_6ZYGsoFOUqaZotv0";

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      setState(() => _loading = false);
      return;
    }
    Future<void> openGoogleMaps(double latitude, double longitude) async {
      final url = Uri.parse(
        "https://www.google.com/maps/search/?api=1&query=$latitude,$longitude",
      );
      if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
        throw 'Could not launch $url';
      }
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        setState(() => _loading = false);
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      setState(() => _loading = false);
      return;
    }

    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    setState(() {
      _currentPosition = position;
    });

    // Fetch both OSM attractions and parks from Supabase
    await Future.wait([
      _fetchNearbyAttractions(position.latitude, position.longitude),
      _fetchParksFromSupabase(),
    ]);
  }

  Future<void> _fetchNearbyAttractions(double lat, double lon) async {
    final query =
        """
      [out:json];
      (
        node["tourism"="attraction"](around:2000,$lat,$lon);
        way["tourism"="attraction"](around:2000,$lat,$lon);
        relation["tourism"="attraction"](around:2000,$lat,$lon);
      );
      out center;
    """;

    final url = Uri.parse("https://overpass-api.de/api/interpreter");
    final response = await http.post(url, body: {"data": query});

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      setState(() {
        _places.addAll(
          data["elements"].map((place) {
            final lat = place["lat"] ?? place["center"]?["lat"];
            final lon = place["lon"] ?? place["center"]?["lon"];
            return {
              "name": place["tags"]?["name"] ?? "Unnamed Attraction",
              "lat": lat,
              "lon": lon,
              "source": "OSM",
              "image_url": null,
              "description": place["tags"]?["description"] ?? "",
            };
          }),
        );
        _loading = false;
      });
    }
  }

  Future<void> _fetchParksFromSupabase() async {
    final url = Uri.parse(supabaseUrl);
    final response = await http.get(
      url,
      headers: {'apikey': supabaseKey, 'Authorization': 'Bearer $supabaseKey'},
    );

    if (response.statusCode == 200) {
      final List<dynamic> parks = jsonDecode(response.body);
      setState(() {
        _places.addAll(
          parks.map(
            (park) => {
              "name": park["park_name"],
              "lat": park["latitude"],
              "lon": park["longitude"],
              "source": "Park",
              "image_url": park["image_url"],
              "description": park["description"],
            },
          ),
        );
      });
    }
  }

  void _openMap(double lat, double lon) async {
    final url = 'https://www.google.com/maps/search/?api=1&query=$lat,$lon';
    if (await canLaunch(url)) {
      await launch(url);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Nearby Attractions & Parks")),
      body: _loading
          ? Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: TextButton(
                    onPressed: () {
                      if (_currentPosition != null) {
                        _openMap(
                          _currentPosition!.latitude,
                          _currentPosition!.longitude,
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Location not available"),
                          ),
                        );
                      }
                    },
                    child: const Text('Check your location'),
                  ),
                ),

                Expanded(
                  child: _places.isEmpty
                      ? Center(child: Text("No attractions found."))
                      : ListView.builder(
                          itemCount: _places.length,
                          itemBuilder: (context, index) {
                            final place = _places[index];
                            final lat = place["lat"];
                            final lon = place["lon"];
                            final dis = place["description"];
                            return ListTile(
                              leading:
                                  (place["image_url"] != null &&
                                      place["image_url"].toString().isNotEmpty)
                                  ? Image.network(
                                      place["image_url"],
                                      width: 50,
                                      height: 50,
                                      fit: BoxFit.cover,
                                      errorBuilder:
                                          (context, error, stackTrace) {
                                            return Container(
                                              width: 50,
                                              height: 50,
                                              color: Colors.grey[200],
                                              child: Icon(
                                                Icons.image_not_supported,
                                                color: Colors.grey,
                                              ),
                                            );
                                          },
                                    )
                                  : Container(
                                      width: 50,
                                      height: 50,
                                      color: Colors.grey[200],
                                      child: Icon(
                                        Icons.image,
                                        color: Colors.grey,
                                      ),
                                    ),
                              title: Text(place["name"]),
                              subtitle: Text(
                                "${place["source"]} - Lat: $lat, Lng: $lon\n${place["description"] ?? ""} $dis",
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              trailing: TextButton(
                                child: Text("Open Map"),
                                onPressed: () {
                                  if (lat != null && lon != null) {
                                    _openMap(lat, lon);
                                  }
                                },
                              ),
                              onTap: () {
                                if (place["source"] == "Park") {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          ParkDetailPage(park: place),
                                    ),
                                  );
                                }
                              },
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}
