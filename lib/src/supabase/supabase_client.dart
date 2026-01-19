import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseClientConfig {
  static String? _url;
  static String? _anonKey;

  static void configure({
    required String url,
    required String anonKey,
  }) {
    _url = url;
    _anonKey = anonKey;
  }

  static Future<void> initialize() async {
    if (_url == null || _anonKey == null) {
      throw Exception('Supabase not configured. Call configure() first.');
    }
    
    await Supabase.initialize(
      url: _url!,
      anonKey: _anonKey!,
    );
  }

  static SupabaseClient get client => Supabase.instance.client;
  
  static GoTrueClient get auth => client.auth;
}
