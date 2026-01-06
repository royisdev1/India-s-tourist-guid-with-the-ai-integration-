import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/place.dart';

Future<List<Place>> fetchPlaces() async {
  final response = await Supabase.instance.client
      .from('places')
      .select()
      .order('created_at', ascending: false);

  return (response as List)
      .map((e) => Place.fromMap(e as Map<String, dynamic>))
      .toList();
}
