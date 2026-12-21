import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/question.dart';
import '../providers/navigation_provider.dart';
import '../providers/practice_provider.dart';
import '../widgets/floating_nav_bar.dart';
import 'history_screen.dart';
import 'home_screen.dart';
import 'practice_screen.dart';
import 'question_bank_screen.dart';
import 'settings_screen.dart';

/// Kerangka utama dengan bottom navigation melayang dan lima halaman tab.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  static const List<NavDestination> _destinations = <NavDestination>[
    NavDestination(
      label: 'Beranda',
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
    ),
    NavDestination(
      label: 'Bank Soal',
      icon: Icons.quiz_outlined,
      activeIcon: Icons.quiz_rounded,
    ),
    NavDestination(
      label: 'Latihan',
      icon: Icons.school_outlined,
      activeIcon: Icons.school_rounded,
    ),
    NavDestination(
      label: 'Riwayat',
      icon: Icons.history_rounded,
      activeIcon: Icons.history_rounded,
    ),
    NavDestination(
      label: 'Pengaturan',
      icon: Icons.settings_outlined,
      activeIcon: Icons.settings_rounded,
    ),
  ];

  final GlobalKey<QuestionBankScreenState> _questionBankKey =
      GlobalKey<QuestionBankScreenState>();
  final GlobalKey<PracticeScreenState> _practiceKey =
      GlobalKey<PracticeScreenState>();

  void _selectTab(int index) {
    FocusManager.instance.primaryFocus?.unfocus();
    context.read<NavigationProvider>().select(index);
  }

  void _openBank([QuestionCategory? category]) {
    _questionBankKey.currentState?.selectCategory(category);
    _selectTab(NavigationProvider.questionBankTab);
  }

  @override
  Widget build(BuildContext context) {
    final navigation = context.watch<NavigationProvider>();
    final practice = context.watch<PracticeProvider>();
    final index = navigation.index;
    final practiceActive = practice.category != null;
    final hideNav = index == NavigationProvider.practiceTab && practiceActive;

    return PopScope(
      canPop: index == NavigationProvider.homeTab && !practiceActive,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (index == NavigationProvider.practiceTab && practiceActive) {
          _practiceKey.currentState?.handleBack();
          return;
        }
        if (index != NavigationProvider.homeTab) {
          _selectTab(NavigationProvider.homeTab);
        }
      },
      child: Scaffold(
        body: IndexedStack(
          index: index,
          sizing: StackFit.expand,
          children: <Widget>[
            HomeScreen(
              onOpenBank: _openBank,
              onOpenPractice: () => _selectTab(NavigationProvider.practiceTab),
              onOpenHistory: () => _selectTab(NavigationProvider.historyTab),
              onOpenSettings: () => _selectTab(NavigationProvider.settingsTab),
            ),
            QuestionBankScreen(key: _questionBankKey, embedded: true),
            PracticeScreen(key: _practiceKey, embedded: true),
            const HistoryScreen(embedded: true),
            const SettingsScreen(embedded: true),
          ],
        ),
        bottomNavigationBar: hideNav
            ? null
            : SafeArea(
                top: false,
                minimum: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: FloatingNavBar(
                  destinations: _destinations,
                  selectedIndex: index,
                  onSelect: _selectTab,
                ),
              ),
      ),
    );
  }
}
