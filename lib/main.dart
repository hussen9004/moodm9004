import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'models/router_models.dart';
import 'screens/ai_assistant_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/devices_screen.dart';
import 'screens/diagnostics_screen.dart';
import 'screens/login_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/tower_bands_screen.dart';
import 'services/gemini_service.dart';
import 'services/router_service.dart';

void main() {
  runApp(const NajmModemApp());
}

class NajmModemApp extends StatelessWidget {
  const NajmModemApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'مودم نجم',
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0EA5E9),
          brightness: Brightness.dark,
        ),
      ),
      home: const _RootShell(),
    );
  }
}

class _RootShell extends StatefulWidget {
  const _RootShell();

  @override
  State<_RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<_RootShell> {
  final RouterService _routerService = RouterService();
  final GeminiService _geminiService = GeminiService();
  bool _loggedIn = false;
  int _tabIndex = 0;
  SpeedTestResult? _lastSpeed;

  @override
  Widget build(BuildContext context) {
    if (!_loggedIn) {
      return LoginScreen(
        routerService: _routerService,
        onLoginSuccess: () => setState(() => _loggedIn = true),
      );
    }

    final pages = [
      DashboardScreen(
        routerService: _routerService,
        onNavigateTab: (idx) => setState(() => _tabIndex = idx),
      ),
      DiagnosticsScreen(
        routerService: _routerService,
        onSpeedTestComplete: (res) => setState(() => _lastSpeed = res),
      ),
      DevicesScreen(routerService: _routerService),
      TowerBandsScreen(routerService: _routerService),
      AiAssistantScreen(
        routerService: _routerService,
        geminiService: _geminiService,
        lastSpeedTest: _lastSpeed,
      ),
      SettingsScreen(
        routerService: _routerService,
        geminiService: _geminiService,
        onLogout: () => setState(() {
          _loggedIn = false;
          _tabIndex = 0;
        }),
      ),
    ];

    const titles = [
      'مودم نجم',
      'فحص الشبكة والسرعة',
      'الأجهزة المتصلة',
      'البرج والترددات',
      'المساعد الذكي Gemini',
      'الإعدادات ووضع المطور',
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(titles[_tabIndex]),
        centerTitle: true,
      ),
      body: pages[_tabIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), label: 'الرئيسية'),
          NavigationDestination(icon: Icon(Icons.speed_outlined), label: 'السرعة'),
          NavigationDestination(icon: Icon(Icons.devices_outlined), label: 'الأجهزة'),
          NavigationDestination(icon: Icon(Icons.cell_tower), label: 'البرج'),
          NavigationDestination(icon: Icon(Icons.auto_awesome), label: 'الذكاء'),
          NavigationDestination(icon: Icon(Icons.settings_outlined), label: 'الإعدادات'),
        ],
      ),
    );
  }
}
