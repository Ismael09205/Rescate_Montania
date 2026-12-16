import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/env.dart';

/// Inicializa Supabase con la clave pública de `env.json`.
Future<SupabaseClient> initializeSupabase() async {
  final supabase = await Supabase.initialize(
    url: Env.supabaseUrl,
    publishableKey: Env.supabasePublishableKey,
  );
  return supabase.client;
}
