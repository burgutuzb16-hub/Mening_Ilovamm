import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: 'https://imdjzrfhqrwgoysenzbb.supabase.co',
    anonKey: 'sb_publishable_0aUDxuj2b7i8KOMBK8iyXw_d42olr9o',
  );
  runApp(const BiznesNazoratApp());
}

class BiznesNazoratApp extends StatelessWidget {
  const BiznesNazoratApp({super.key});

  @override
  Widget build(BuildContext context) {
    final session = Supabase.instance.client.auth.currentSession;
    return MaterialApp(
      title: 'BIZNES NAZORAT',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true).copyWith(
        scaffoldBackgroundColor: const Color(0xFF020617),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2563EB),
          brightness: Brightness.dark,
        ),
      ),
      home: session == null ? const LoginScreen() : const HomeScreen(),
    );
  }
}

