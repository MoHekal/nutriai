import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/config/env.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load(fileName: '.env');

  // Only initialize Supabase if real credentials are provided
  final supabaseUrl = Env.supabaseUrl;
  final supabaseKey = Env.supabaseAnonKey;
  final hasValidConfig = supabaseUrl.isNotEmpty &&
      supabaseKey.isNotEmpty &&
      !supabaseUrl.contains('your-project') &&
      !supabaseKey.contains('your-anon');

  if (hasValidConfig) {
    try {
      await Supabase.initialize(
        url: supabaseUrl,
        anonKey: supabaseKey,
      );
    } catch (e) {
      debugPrint('Supabase init failed: $e — running in demo mode');
    }
  } else {
    debugPrint('Supabase not configured — running in demo mode');
  }

  runApp(
    const ProviderScope(
      child: NutriAIApp(),
    ),
  );
}
