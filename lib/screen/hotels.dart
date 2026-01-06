import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

class Hotel {
  final String name;
  final String address;
  final String imageUrl;
  final double price;
  final String phoneNum;
  final double lat;
  final double lng;

  Hotel({
    required this.name,
    required this.address,
    required this.imageUrl,
    required this.price,
    required this.phoneNum,
    required this.lat,
    required this.lng,
  });

  factory Hotel.fromMap(Map<String, dynamic> map) {
    return Hotel(
      name: map['name'] ?? '',
      address: map['address'] ?? '',
      imageUrl: map['imageurl'] ?? '',
      price: map['price'] != null ? map['price'].toDouble() : 0,
      phoneNum: map['phonenum'] ?? '',
      lat: map['lat'] != null ? map['lat'].toDouble() : 0,
      lng: map['lan'] != null ? map['lan'].toDouble() : 0,
    );
  }
}

class HotelsPage extends StatefulWidget {
  @override
  _HotelsPageState createState() => _HotelsPageState();
}

class _HotelsPageState extends State<HotelsPage> {
  final SupabaseClient supabase = Supabase.instance.client;
  List<Hotel> hotels = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchHotels();
  }

  Future<void> fetchHotels() async {
    try {
      final data =
          await supabase.from('hotel').select().order('id', ascending: true)
              as List<dynamic>; // cast as list

      setState(() {
        hotels = data.map((e) => Hotel.fromMap(e)).toList();
        isLoading = false;
      });
    } catch (error) {
      print('Error fetching hotels: $error');
      setState(() => isLoading = false);
    }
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
      appBar: AppBar(title: Text('Hotels')),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: hotels.length,
              itemBuilder: (context, index) {
                final hotel = hotels[index];
                return Card(
                  margin: EdgeInsets.all(8),
                  child: ListTile(
                    leading: hotel.imageUrl.isNotEmpty
                        ? Image.network(
                            hotel.imageUrl,
                            width: 80,
                            height: 80,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              // If image fails to load, show icon
                              return Container(
                                width: 80,
                                height: 80,
                                color: Colors.grey[300],
                                child: Icon(
                                  Icons.image,
                                  size: 40,
                                  color: Colors.grey[600],
                                ),
                              );
                            },
                          )
                        : Container(
                            width: 80,
                            height: 80,
                            color: Colors.grey[300],
                            child: Icon(
                              Icons.image,
                              size: 40,
                              color: Colors.grey[600],
                            ),
                          ),

                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(hotel.address),
                        Text('Price: ₹${hotel.price.toStringAsFixed(2)}'),
                        Text('Phone: ${hotel.phoneNum}'),
                      ],
                    ),
                    isThreeLine: true,
                    trailing: TextButton(
                      child: Text('View on Map'),
                      onPressed: () => openGoogleMaps(hotel.lat, hotel.lng),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
