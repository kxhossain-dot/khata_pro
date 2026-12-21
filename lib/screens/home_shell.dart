import 'package:flutter/material.dart';

import '../services/khata_store.dart';
import '../theme/app_theme.dart';
import '../widgets/calculator_sheet.dart';
import '../widgets/common_widgets.dart';
import 'analytics_screen.dart';
import 'baki_screen.dart';
import 'home_dashboard_screen.dart';
import 'payouts_screen.dart';
import 'settings_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  void _goToTab(int i) => setState(() => _index = i);

  @override
  Widget build(BuildContext context) {
    final store = KhataScope.of(context);
    final screens = [
      HomeDashboardScreen(onNavigateTab: _goToTab),
      const PayoutsScreen(),
      const BakiScreen(),
      const AnalyticsScreen(),
      const SettingsScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            Flexible(
              child: Text(
                store.t('appTitle'),
                overflow: TextOverflow.ellipsis,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
            ),
            const SizedBox(width: 8),
            CloudStatusPill(onTap: () => _goToTab(4)),
          ],
        ),
        actions: [
          IconButton(
            tooltip: store.t('quickCalc'),
            onPressed: () => showCalculatorSheet(context),
            icon: const Icon(Icons.calculate_rounded),
          ),
          TextButton(
            onPressed: () => store.updateSettings(
              store.settings.copyWith(
                lang: store.settings.lang == 'en' ? 'bn' : 'en',
              ),
            ),
            child: Text(
              store.settings.lang == 'en' ? 'বাংলা' : 'EN',
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: IndexedStack(index: _index, children: screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _goToTab,
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home_rounded),
            label: store.t('navHome'),
          ),
          NavigationDestination(
            icon: Badge(
              label: const Text('NEW', style: TextStyle(fontSize: 8)),
              backgroundColor: AppTheme.payoutAmber,
              textColor: Colors.black,
              child: const Icon(Icons.groups_outlined),
            ),
            selectedIcon: const Icon(Icons.groups_rounded),
            label: store.t('navPayouts'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.menu_book_outlined),
            selectedIcon: const Icon(Icons.menu_book_rounded),
            label: store.t('navBaki'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.pie_chart_outline_rounded),
            selectedIcon: const Icon(Icons.pie_chart_rounded),
            label: store.t('navAnalytics'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings_rounded),
            label: store.t('navMore'),
          ),
        ],
      ),
    );
  }
}
