import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'core/routing/app_router.dart';
import 'core/theme/app_theme.dart';
import 'data/models/journal_entry.dart';
import 'data/models/session_state.dart';
import 'features/player/player_controller.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Hive
  await Hive.initFlutter();
  Hive.registerAdapter(JournalEntryAdapter());
  Hive.registerAdapter(SessionStateModelAdapter());
  
  await Hive.openBox<JournalEntry>('journals');
  await Hive.openBox<SessionStateModel>('sessions');

  // Initialize Date formatting
  await initializeDateFormatting('en_US', null);

  runApp(
    const ProviderScope(
      child: ArvyaxApp(),
    ),
  );
}

class ArvyaxApp extends ConsumerStatefulWidget {
  const ArvyaxApp({super.key});

  @override
  ConsumerState<ArvyaxApp> createState() => _ArvyaxAppState();
}

class _ArvyaxAppState extends ConsumerState<ArvyaxApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.detached) {
      // Pause player if active when app goes to background
      final playerState = ref.read(playerProvider);
      if (playerState.isPlaying) {
        ref.read(playerProvider.notifier).pauseSession();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'ArvyaX Experience',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system, // Dark mode support with theme tokens
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}
