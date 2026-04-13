import 'package:flutter/material.dart';
import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:openfoodfacts/openfoodfacts.dart';

import 'providers/app_provider.dart';
import 'providers/auth_provider.dart';
import 'screens/splash_screen.dart';
import 'screens/scan/scan_screen.dart';
import 'screens/community/community_screen.dart';
import 'screens/lists/lists_screen.dart';

import 'services/local_database.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await LocalDatabase.init();

  await Hive.openBox('user_settings');

  OpenFoodAPIConfiguration.userAgent = UserAgent(
    name: 'SmartFoodScannerApp',
    version: '1.0.0',
    system: 'Flutter',
    url: 'https://github.com/your-username/smart_food_scanner',
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
      ],
      child: const FoodFactsApp(),
    ),
  );
}

class FoodFactsApp extends StatelessWidget {
  const FoodFactsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Food Facts',
      theme: FlexThemeData.light(
        scheme: FlexScheme.mandyRed,
        colorScheme: const ColorScheme.light(
          primary: Color(0xFF2E7D32),
          secondary: Color(0xFFFF8A65),
        ),
        useMaterial3: true,
      ),
      darkTheme: FlexThemeData.dark(
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF81C784),
          secondary: Color(0xFFFFAB91),
        ),
        useMaterial3: true,
      ),
      home: const SplashScreen(),
    );
  }
}

class MainNavigator extends StatefulWidget {
  const MainNavigator({super.key});

  @override
  State<MainNavigator> createState() => _MainNavigatorState();
}

class _MainNavigatorState extends State<MainNavigator> {
  int _currentIndex = 1;

  final List<Widget> _screens = [
    const CommunityScreen(),
    const ScanScreen(),
    const ListsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.people), label: 'Community'),
          NavigationDestination(icon: Icon(Icons.document_scanner), label: 'Scan'),
          NavigationDestination(icon: Icon(Icons.history), label: 'Lists'),
        ],
      ),
    );
  }
}