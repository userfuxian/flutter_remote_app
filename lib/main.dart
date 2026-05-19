import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'screens/home_screen.dart';
import 'screens/steam_link_screen.dart';
import 'screens/rs_remote_screen.dart';
import 'screens/settings_screen.dart';
import 'providers/streaming_provider.dart';
import 'package:flutter/services.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  runApp(const RemoteGamingApp());
}

class RemoteGamingApp extends StatelessWidget {
  const RemoteGamingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => StreamingProvider(),
      child: MaterialApp(
        title: 'Remote Gaming',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.dark(
            primary: Colors.blue.shade600,
            secondary: Colors.cyanAccent,
            surface: const Color(0xFF1E1E2E),
          ),
          scaffoldBackgroundColor: const Color(0xFF0F0F1A),
          useMaterial3: true,
          fontFamily: 'Roboto',
        ),
        home: const HomeScreen(),
        routes: {
          '/steam': (context) => const SteamLinkScreen(),
          '/rs': (context) => const RSRemoteScreen(),
          '/settings': (context) => const SettingsScreen(),
        },
      ),
    );
  }
}
