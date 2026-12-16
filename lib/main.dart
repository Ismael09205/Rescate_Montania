import 'package:flutter/material.dart';

import 'app/app.dart';
import 'app/config_error_app.dart';
import 'app/dependencies.dart';
import 'core/config/env.dart';
import 'core/network/supabase_initializer.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (!Env.isConfigured) {
    runApp(const ConfigErrorApp());
    return;
  }

  final dependencies = AppDependencies(await initializeSupabase());
  dependencies.startBackgroundRetries();
  dependencies.sessionCubit.restore();

  runApp(
    App(
      sessionCubit: dependencies.sessionCubit,
      dependencies: dependencies,
      clock: dependencies.clock,
    ),
  );
}
