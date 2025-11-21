import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseConfig {
  // Hardcoded values as fallback (for production builds)
  static const String _fallbackUrl = 'https://rwgkxhsevpshmrmhnlil.supabase.co';
  static const String _fallbackAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InJ3Z2t4aHNldnBzaG1ybWhubGlsIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjI5MDQ5NjUsImV4cCI6MjA3ODQ4MDk2NX0.HcsD784n2OFq_ugG_5sP-kbTNxg5LyjHfwbq_TY4rvA';

  static Future<void> initialize() async {
    String supabaseUrl = _fallbackUrl;
    String supabaseAnonKey = _fallbackAnonKey;

    try {
      // Try to load from .env file (for development)
      await dotenv.load(fileName: '.env');
      supabaseUrl = dotenv.env['SUPABASE_URL'] ?? _fallbackUrl;
      supabaseAnonKey = dotenv.env['SUPABASE_ANON_KEY'] ?? _fallbackAnonKey;
    } catch (e) {
      // .env file not found, use fallback values
      print('Using fallback Supabase configuration');
    }

    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseAnonKey,
    );
  }

  static SupabaseClient get client => Supabase.instance.client;
}
