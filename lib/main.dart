import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'l10n/l10n_ext.dart';
import 'models/app_locale_config.dart';
import 'providers/bank_tracker_provider.dart';
import 'screens/add_transaction_screen.dart';
import 'screens/analytics_screen.dart';
import 'screens/home_screen.dart';
import 'screens/recurring_screen.dart';
import 'screens/savings_screen.dart';
import 'screens/transactions_screen.dart';
import 'services/native_bridge_service.dart';
import 'theme/app_theme.dart';
import 'widgets/bank_tracker_logo.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  for (final code in AppLocaleConfig.supportedLanguageCodes) {
    await initializeDateFormatting(AppLocaleConfig.intlLocaleFor(code), null);
  }
  if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
    ]);
  }
  runApp(const BankTrackerApp());
}

class BankTrackerApp extends StatelessWidget {
  final BankTrackerProvider? providerOverride;

  const BankTrackerApp({super.key, this.providerOverride});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<BankTrackerProvider>(
      create: (_) => providerOverride ?? BankTrackerProvider(),
      child: Consumer<BankTrackerProvider>(
        builder: (context, provider, _) {
          return MaterialApp(
            title: 'BankTracker',
            debugShowCheckedModeBanner: false,
            locale: provider.materialAppLocale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: provider.themeMode,
            home: const BankTrackerShell(),
          );
        },
      ),
    );
  }
}

class BankTrackerShell extends StatefulWidget {
  const BankTrackerShell({super.key});

  @override
  State<BankTrackerShell> createState() => _BankTrackerShellState();
}

class _BankTrackerShellState extends State<BankTrackerShell>
    with WidgetsBindingObserver {
  int _currentIndex = 0;
  StreamSubscription<String>? _widgetActionSub;
  bool _isAddScreenOpenFromWidget = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _widgetActionSub = NativeBridgeService.instance.widgetActions.listen(
      _handleWidgetAction,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final initialAction =
          await NativeBridgeService.instance.consumeInitialWidgetAction();
      if (initialAction != null) {
        _handleWidgetAction(initialAction);
      }
    });
  }

  @override
  void dispose() {
    _widgetActionSub?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _handleWidgetAction(String action) async {
    if (!mounted) return;
    if (action == 'add_expense' && !_isAddScreenOpenFromWidget) {
      _isAddScreenOpenFromWidget = true;
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => const AddTransactionScreen(initialIsExpense: true),
        ),
      );
      _isAddScreenOpenFromWidget = false;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      context.read<BankTrackerProvider>().onAppResumed();
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BankTrackerProvider>();
    final pendingCount = provider.pendingNotifications.length;
    final isWide = MediaQuery.sizeOf(context).width >= 840;

    final screens = [
      HomeScreen(
        onGoToTab: (idx) => setState(() => _currentIndex = idx),
      ),
      const RecurringScreen(),
      const TransactionsScreen(),
      const SavingsScreen(),
      const AnalyticsScreen(),
    ];

    final l10n = context.l10n;
    final navItems = [
      (Icons.dashboard_outlined, Icons.dashboard_rounded, l10n.navHome, 0),
      (Icons.repeat_rounded, Icons.repeat_on_rounded, l10n.navFixed, 0),
      (Icons.receipt_long_outlined, Icons.receipt_long_rounded, l10n.navTransactions, pendingCount),
      (Icons.savings_outlined, Icons.savings_rounded, l10n.navSavings, 0),
      (Icons.insights_outlined, Icons.insights_rounded, l10n.navAnalytics, 0),
    ];

    if (isWide) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: _currentIndex,
              onDestinationSelected: (i) => setState(() => _currentIndex = i),
              extended: MediaQuery.sizeOf(context).width >= 1120,
              leading: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const BankTrackerLogo(size: 34),
                    if (MediaQuery.sizeOf(context).width >= 1120) ...[
                      const SizedBox(width: 10),
                      const Text(
                        'BankTracker',
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 17,
                          letterSpacing: -0.4,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              destinations: navItems.map((item) {
                return NavigationRailDestination(
                  icon: _badgedIcon(item.$1, item.$4),
                  selectedIcon: _badgedIcon(item.$2, item.$4),
                  label: Text(item.$3),
                );
              }).toList(),
            ),
            const VerticalDivider(width: 1),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 960),
                  child: IndexedStack(index: _currentIndex, children: screens),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: Theme.of(context).dividerTheme.color ??
                  Theme.of(context).colorScheme.outlineVariant,
            ),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: (idx) {
            if (idx != _currentIndex) {
              HapticFeedback.selectionClick();
              setState(() => _currentIndex = idx);
            }
          },
          destinations: navItems.map((item) {
            return NavigationDestination(
              icon: _badgedIcon(item.$1, item.$4),
              selectedIcon: _badgedIcon(item.$2, item.$4),
              label: item.$3,
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _badgedIcon(IconData icon, int count) {
    if (count <= 0) return Icon(icon);
    return Badge(
      label: Text('$count'),
      child: Icon(icon),
    );
  }
}
