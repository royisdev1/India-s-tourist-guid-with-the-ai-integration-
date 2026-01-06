import 'package:supabase_flutter/supabase_flutter.dart';
import 'models/place.dart';

// Supabase client instance
final supabase = Supabase.instance.client;

// Initialize Supabase
Future<void> initSupabase() async {
  await Supabase.initialize(
    url: 'https://iwnkuxmozuejrfffxamr.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Iml3bmt1eG1venVlanJmZmZ4YW1yIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTkzMTg2MTIsImV4cCI6MjA3NDg5NDYxMn0.u3g_sZR5uzC7qMtwOMqFxk-P87EpwzKiJ0ULF2fiLcc',
  );
}

// Fetch all places from Supabase
Future<List<Place>> fetchPlaces() async {
  final response = await supabase.from('places').select();
  return (response as List).map((e) => Place.fromMap(e)).toList();
}
