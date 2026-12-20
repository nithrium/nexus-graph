import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/config/app_config.dart';
import 'core/theme/nexus_theme.dart';
import 'features/visualizer/nexus_dashboard_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (AppConfig.isSupabaseConfigured) {
    await Supabase.initialize(
      url: AppConfig.supabaseUrl,
      publishableKey: AppConfig.supabaseAnonKey,
    );
  }

  runApp(const NexusGraphApp());
}

class NexusGraphApp extends StatelessWidget {
  const NexusGraphApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Nexus Graph — Social Network Friend Suggestion',
      debugShowCheckedModeBanner: false,
      theme: NexusTheme.dark(),
      home: const NexusDashboardPage(),
    );
  }
}
