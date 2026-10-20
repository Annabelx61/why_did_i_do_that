import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

// This is the main entry point of the application.
import 'pages/home_page.dart';
import 'pages/stat_page.dart';
import 'pages/feedback_page.dart';
import 'pages/settings_page.dart';

// Firebase
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Starts the app
  runApp(const WhyDidIDoThatApp());
}


class WhyDidIDoThatApp extends StatelessWidget {
  const WhyDidIDoThatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Why did I do that?',
      theme: ThemeData(
        useMaterial3: true,
      ),
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int selectedPage = 0;

  final List<Widget> pages = [
    const HomePage(),
    const StatPage(),
    const FeedbackPage(),
    const SettingsPage()
  ];

  @override
  Widget build(BuildContext context) {

    var scaffold = Scaffold(

        backgroundColor: const Color.fromARGB(255, 219, 216, 234),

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
            icon: Icon(Icons.auto_awesome_outlined),
            selectedIcon: Icon(Icons.auto_awesome),
            label: 'Feedback',
          ),
 
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
    return scaffold;
  }
}
