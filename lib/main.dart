import 'package:admin_app/providers/user_provider.dart';
import 'package:admin_app/screens/analytics_screen.dart';
import 'package:admin_app/screens/email_designer_screen.dart';
import 'package:admin_app/screens/registered_users_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:admin_app/services/analytics_service.dart'; // Import AnalyticsService
import 'package:admin_app/services/database_service.dart'; // Import DatabaseService

void main() async {
  // -----------------------------
  // Neon DB
  // -----------------------------
  final dbService = DatabaseService(
      dbUrl:
          'postgresql://neondb_owner:npg_gb3EpQBwdz2G@ep-wild-term-a4v3zpkm-pooler.us-east-1.aws.neon.tech/neondb?sslmode=require&channel_binding=require');

  await dbService.connect();

  // -----------------------------
  // GA4
  // -----------------------------
  final analytics = AnalyticsService(
      measurementId: 'G-J609PDJW5W', apiSecret: 'YOUR_API_SECRET_HERE');

  await analytics.sendEvent('client_123', 'app_start',
      params: {'screen_name': 'AdminDashboard'});

  runApp(const MyApp());

  // Close DB connection when app is closed (or at an appropriate lifecycle event)
  // For this example, we'll close it after runApp, but in a real app,
  // you'd manage this with app lifecycle events.
  await dbService.close();
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  static final AnalyticsService analyticsService = AnalyticsService(
      measurementId: 'G-J609PDJW5W', apiSecret: 'YOUR_API_SECRET_HERE'); // Create analytics service instance with parameters

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => UserProvider(),
      child: MaterialApp(
        title: 'אפליקציית מנהל',
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF00796B), // A nice teal color
            primary: const Color(0xFF00796B),
            secondary: const Color(0xFF004D40),
            background: const Color(0xFFF5F5F5),
            surface: Colors.white,
          ),
          textTheme: GoogleFonts.assistantTextTheme(
            Theme.of(context).textTheme,
          ).apply(
            bodyColor: const Color(0xFF333333),
          ),
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFF00796B),
            foregroundColor: Colors.white,
          ),
          bottomNavigationBarTheme: const BottomNavigationBarThemeData(
            selectedItemColor: Color(0xFF00796B),
            unselectedItemColor: Colors.grey,
          ),
        ),
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [
          Locale('he', 'IL'),
        ],
        locale: const Locale('he', 'IL'),
        home: const HomeScreen(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  static const List<Widget> _widgetOptions = <Widget>[
    RegisteredUsersScreen(),
    AnalyticsScreen(),
    EmailDesignerScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
    // Log screen view event
    String screenName = '';
    switch (index) {
      case 0:
        screenName = 'RegisteredUsersScreen';
        break;
      case 1:
        screenName = 'AnalyticsScreen';
        break;
      case 2:
        screenName = 'EmailDesignerScreen';
        break;
    }
    MyApp.analyticsService.sendEvent('client_id_placeholder', 'screen_view', params: {'screen_name': screenName}); // Use sendEvent
  }
  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: Center(
          child: _widgetOptions.elementAt(_selectedIndex),
        ),
        bottomNavigationBar: BottomNavigationBar(
          items: const <BottomNavigationBarItem>[
            BottomNavigationBarItem(
              icon: Icon(Icons.people),
              label: 'לקוחות',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.analytics),
              label: 'אנליטיקס',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.email),
              label: 'שליחת מייל',
            ),
          ],
          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
        ),
      ),
    );
  }
}