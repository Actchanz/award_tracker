import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'providers/award_provider.dart';
import 'screens/splash_screen.dart';
import 'screens/award_list_screen.dart';
import 'screens/add_edit_award_screen.dart';
import 'screens/dashboard_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  
  final awardProvider = AwardProvider();
  await awardProvider.initDB();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: awardProvider),
      ],
      child: const MyApp(),
    ),
  );  
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Award Tracker',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        textTheme: GoogleFonts.openSansTextTheme(),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(),
        '/awards': (context) => const AwardListScreen(),
        '/add': (context) => const AddEditAwardScreen(),
        '/dashboard': (context) => const DashboardScreen(),
      }, 
    );
  }
}
