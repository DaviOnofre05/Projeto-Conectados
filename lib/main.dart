import 'package:app_conectados/widgets/app_navigation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: 'https://vaonmkfwfocmewbkizuv.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InZhb25ta2Z3Zm9jbWV3YmtpenV2Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTY1MTkzODksImV4cCI6MjA3MjA5NTM4OX0._i842j3VLakO45oQDfk1Nt02zKXVUD4YcDIF9I4bnK8',
  );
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
