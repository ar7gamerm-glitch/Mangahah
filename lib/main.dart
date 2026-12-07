import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: MangahahApp()));
}

class MangahahApp extends StatefulWidget {
  const MangahahApp({super.key});

  @override
  State<MangahahApp> createState() => _MangahahAppState();
}

class _MangahahAppState extends State<MangahahApp> {
  Locale _locale = const Locale('ar');
  int _currentIndex = 0;

  void _toggleLanguage() {
    setState(() {
      _locale = _locale.languageCode == 'ar'
          ? const Locale('en')
          : const Locale('ar');
    });
  }

  @override
  Widget build(BuildContext context) {
    final isAr = _locale.languageCode == 'ar';

    final pages = [
      _PlaceholderTab(
        title: isAr ? 'المكتبة' : 'Library',
        subtitle: isAr
            ? 'أعمال المانجا والمانهوا المحفوظة وتقييماتك'
            : 'Saved manga & manhwa and your ratings',
        icon: Icons.collections_bookmark,
      ),
      _PlaceholderTab(
        title: isAr ? 'المصادر والتصفح' : 'Browse & Sources',
        subtitle: isAr
            ? 'البحث، الفلترة، وإدارة قوالب المصادر'
            : 'Search, filter, and manage source templates',
        icon: Icons.explore,
      ),
      _PlaceholderTab(
        title: isAr ? 'السجل' : 'History',
        subtitle: isAr
            ? 'آخر الفصول والصفحات التي قرأتها'
            : 'Recently read chapters and pages',
        icon: Icons.history,
      ),
      _PlaceholderTab(
        title: isAr ? 'الإعدادات' : 'Settings',
        subtitle: isAr
            ? 'اللغة (عربي/إنجليزي)، المظهر، وإعدادات القارئ'
            : 'Language (AR/EN), theme, and reader settings',
        icon: Icons.settings,
      ),
    ];

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Mangahah',
      locale: _locale,
      builder: (context, child) {
        return Directionality(
          textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
          child: child ?? const SizedBox.shrink(),
        );
      },
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: Scaffold(
        appBar: AppBar(
          title: Text(isAr ? 'مانجاهه — Mangahah' : 'Mangahah'),
          actions: [
            TextButton.icon(
              onPressed: _toggleLanguage,
              icon: const Icon(Icons.language),
              label: Text(isAr ? 'EN' : 'عربي'),
            ),
          ],
        ),
        body: pages[_currentIndex],
        bottomNavigationBar: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: (idx) => setState(() => _currentIndex = idx),
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.collections_bookmark_outlined),
              selectedIcon: const Icon(Icons.collections_bookmark),
              label: isAr ? 'المكتبة' : 'Library',
            ),
            NavigationDestination(
              icon: const Icon(Icons.explore_outlined),
              selectedIcon: const Icon(Icons.explore),
              label: isAr ? 'التصفح' : 'Browse',
            ),
            NavigationDestination(
              icon: const Icon(Icons.history_outlined),
              selectedIcon: const Icon(Icons.history),
              label: isAr ? 'السجل' : 'History',
            ),
            NavigationDestination(
              icon: const Icon(Icons.settings_outlined),
              selectedIcon: const Icon(Icons.settings),
              label: isAr ? 'الإعدادات' : 'Settings',
            ),
          ],
        ),
      ),
    );
  }
}

class _PlaceholderTab extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const _PlaceholderTab({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64),
            const SizedBox(height: 16),
            Text(title, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(subtitle, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

