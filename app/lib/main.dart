import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/backend/backend.dart';
import 'core/backend/supabase_backend.dart';
import 'core/config/env.dart';
import 'core/location/maps_loader.dart';
import 'core/settings/settings_controller.dart';
import 'features/location/location_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final mapsReady = await loadGoogleMaps(Env.mapsApiKey);

  Backend? backend;
  if (Env.hasBackend) {
    await Supabase.initialize(
      url: Env.supabaseUrl,
      publishableKey: Env.supabasePublishableKey,
    );
    backend = SupabaseBackend(
      Supabase.instance.client,
      smsIsDemo: Env.smsIsDemo,
    );
  }

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        mapsAvailableProvider.overrideWithValue(mapsReady),
        if (backend != null) backendProvider.overrideWithValue(backend),
      ],
      child: const BabushkaApp(),
    ),
  );
}
