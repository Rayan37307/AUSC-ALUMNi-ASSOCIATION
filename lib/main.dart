import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/router.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/alumni_repository.dart';
import 'data/sources/local/local_cache_source.dart';
import 'data/sources/remote/remote_data_source.dart';
import 'data/sources/remote/school_api.dart';
import 'presentation/providers/alumni_list_provider.dart';
import 'presentation/providers/alumni_detail_provider.dart';
import 'presentation/providers/auth_provider.dart';
import 'presentation/providers/teachers_provider.dart';
import 'data/services/version_gate_service.dart';
import 'presentation/screens/update_required/update_required_screen.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load environment variables. A missing .env must not crash the app;
  // the configuration error is shown on the Connection Error screen instead.
  try {
    await dotenv.load(fileName: '.env', isOptional: true);
  } catch (e) {
    debugPrint('Could not load .env: $e');
  }

  // Initialize Supabase
  await _initializeSupabase();

  // Initialize SharedPreferences
  final prefs = await SharedPreferences.getInstance();

  // Created once so the router and the widget tree share the same session.
  final auth = AuthProvider();
  final router = createRouter(auth);

  // Gate old builds before the first frame. A failed check never blocks:
  // the service falls back to its baked-in minimum.
  if (_supabaseInitialized) {
    await VersionGateService.instance.check();
  }

  runApp(MyApp(
    prefs: prefs,
    auth: auth,
    router: router,
    supabaseInitialized: _supabaseInitialized,
  ));
}

bool _supabaseInitialized = false;

Future<void> _initializeSupabase() async {
  final url = dotenv.env['SUPABASE_URL'] ?? '';
  final key =
      dotenv.env['SUPABASE_ANON_KEY'] ??
      dotenv.env['SUPABASE_PUBLISHABLE_KEY'] ??
      '';

  if (url.isEmpty || key.isEmpty) {
    debugPrint('Supabase configuration missing: SUPABASE_URL or SUPABASE_ANON_KEY not set in .env');
    return;
  }

  try {
    await Supabase.initialize(
      url: url,
      publishableKey: key,
    );
    _supabaseInitialized = true;
  } catch (e) {
    debugPrint('Supabase initialization error: $e');
  }
}

class MyApp extends StatelessWidget {
  final SharedPreferences prefs;
  final AuthProvider auth;
  final GoRouter router;
  final bool supabaseInitialized;

  const MyApp({
    super.key,
    required this.prefs,
    required this.auth,
    required this.router,
    required this.supabaseInitialized,
  });

  @override
  Widget build(BuildContext context) {
    // Create repository instances
    final remoteDataSource = RemoteDataSource();
    final localCacheSource = LocalCacheSource(prefs);
    final repository = AlumniRepository(
      remoteDataSource: remoteDataSource,
      localCacheSource: localCacheSource,
    );

    if (!supabaseInitialized) {
      return MaterialApp(
        title: 'AUSC Alumni Association',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.cloud_off_rounded, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  Text(
                    'Connection Error',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Unable to connect to the server. Please check your configuration and restart the app.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    if (VersionGateService.instance.blocked) {
      return MaterialApp(
        title: 'AUSC Alumni Association',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const UpdateRequiredScreen(),
      );
    }

    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: auth),
        // Teacher directory from ausc.edu.bd
        ChangeNotifierProvider(
          create: (_) => TeachersProvider(SchoolApi(), prefs),
        ),
        // Alumni list provider
        ChangeNotifierProvider(
          create: (_) => AlumniListProvider(repository),
        ),
        // Alumni detail provider (created on demand)
        ChangeNotifierProvider(
          create: (_) => AlumniDetailProvider(repository),
          lazy: true,
        ),
      ],
      // Dark theme only, so no ThemeProvider wrapper is needed here.
      // changes is not needed. Keep this column aligned with any future
      // provider that does need a builder.
      child: MaterialApp.router(
        title: 'AUSC Alumni Association',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.dark,
        routerConfig: router,
        // Keep a phone-width column on wide screens (web/desktop).
        builder: (context, child) => ColoredBox(
          color: Theme.of(context).scaffoldBackgroundColor,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
