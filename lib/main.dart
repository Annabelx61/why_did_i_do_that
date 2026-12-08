import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import 'pages/home_page.dart';
import 'pages/stat_page.dart';
import 'pages/history_page.dart';
import 'pages/settings_page.dart';

// Firebase
import 'Services/firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Sign in anonymously 
  if (FirebaseAuth.instance.currentUser == null) {
    await FirebaseAuth.instance.signInAnonymously();
  }

  // Start the app
  runApp(const WhyDidIDoThatApp());
}

class WhyDidIDoThatApp extends StatefulWidget {
  const WhyDidIDoThatApp({super.key});

  @override
  State<WhyDidIDoThatApp> createState() => _WhyDidIDoThatAppState();
}

class _WhyDidIDoThatAppState extends State<WhyDidIDoThatApp> {
  ThemeMode themeMode = ThemeMode.light;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Why did I do that?',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF7667A8),
          brightness: Brightness.light,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF7667A8),
          brightness: Brightness.dark,
        ),
      ),
      themeMode: themeMode,
      home: MyHomePage(
        themeMode: themeMode,
        onThemeModeChanged: (mode) => setState(() => themeMode = mode),
      ),
    );
  }
}

class MyHomePage extends StatefulWidget {
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;

  const MyHomePage({
    super.key,
    required this.themeMode,
    required this.onThemeModeChanged,
  });

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int selectedPage = 1;
  int musicOption = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomePage(
        onCheckInSaved: () {
          setState(() {
            selectedPage = 1;
          });
        },
      ),
      StatPage(
        onCheckInPressed: () {
          setState(() {
            selectedPage = 0;
          });
        },
      ),
      const HistoryPage(),
      SettingsPage(
        themeMode: widget.themeMode,
        onThemeModeChanged: widget.onThemeModeChanged,
        musicOption: musicOption,
        onMusicOptionChanged: (option) =>
            setState(() => musicOption = option),
      ),
    ];

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: pages[selectedPage],
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedPage,
        onDestinationSelected: (index) {
          setState(() {
            selectedPage = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: 'Stats',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history),
            label: 'History',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
