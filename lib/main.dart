import 'package:app_conectados/config.dart';
import 'package:app_conectados/widgets/app_navigation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  const ANONKEY = String.fromEnvironment('ANONKEY');
  const URL = String.fromEnvironment('URL');

  await Supabase.initialize(url: URL, anonKey: ANONKEY);
  setup();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: "App Conectados",
      routerConfig: router,
      theme: ThemeData(
        textTheme: GoogleFonts.rubikTextTheme(Theme.of(context).textTheme),
        textSelectionTheme: TextSelectionThemeData(
          cursorColor: const Color.fromARGB(255, 255, 255, 255),
          selectionColor: Colors.blue.shade200,
          selectionHandleColor: const Color.fromARGB(255, 255, 255, 255),
        ),
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
        ).copyWith(surface: Colors.white),
        useMaterial3: true,
      ),
    );
  }
}

class defaultSettings {
  // static String defaultUser = "";
  // static String defaultPassword = "";
  static String defaultUser = "davionofre1@gmail.com";
  static String defaultPassword = "teste123";
}
