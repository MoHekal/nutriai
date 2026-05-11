import 'package:supabase_flutter/supabase_flutter.dart';

/// Provides access to the singleton [SupabaseClient] instance.
///
/// Usage:
/// ```dart
/// final client = supabaseClient;
/// final response = await client.from('meals').select();
/// ```
SupabaseClient get supabaseClient => Supabase.instance.client;
