import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'l10n/l10n_ext.dart';
import 'models/analytics_models.dart';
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
  StreamSubscription<MonthlyBudgetAlertEvent>? _budgetAlertSub;
  bool _isAddScreenOpenFromWidget = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _widgetActionSub = NativeBridgeService.instance.widgetActions.listen(
      _handleWidgetAction,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final provider = context.read<BankTrackerProvider>();
      _budgetAlertSub = provider.budgetAlertEvents.listen(_showBudgetAlertBanner);
      final pendingAlert = provider.consumePendingInAppBudgetAlert();
      if (pendingAlert != null) {
        _showBudgetAlertBanner(pendingAlert);
      }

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
    _budgetAlertSub?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _showBudgetAlertBanner(MonthlyBudgetAlertEvent event) {
    if (!mounted) return;
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    final provider = context.read<BankTrackerProvider>();
    // Clear pending slot so it is not re-displayed
    provider.consumePendingInAppBudgetAlert();

    final l10n = context.l10n;
    final discreet = provider.discreetMode;
    final isExceeded = event.threshold == MonthlyBudgetThreshold.exceeded100;
    final pct = (event.status.ratio * 100).round();
    final accent = isExceeded ? AppColors.expense : AppColors.warning;
    final message = isExceeded
        ? l10n.monthlyBudgetExceededBanner(
            pct,
            MoneyFormatter.format(event.status.overspent, discreet: discreet),
          )
        : l10n.monthlyBudgetWarningBanner(
            pct,
            MoneyFormatter.format(event.status.spent, discreet: discreet),
            MoneyFormatter.format(event.status.budget, discreet: discreet),
            MoneyFormatter.format(event.status.remaining, discreet: discreet),
          );

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 5),
          backgroundColor: accent,
          content: Row(
            children: [
              Icon(
                isExceeded
                    ? Icons.warning_rounded
                    : Icons.track_changes_rounded,
                color: Colors.white,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          action: SnackBarAction(
            label: l10n.ok,
            textColor: Colors.white,
            onPressed: () {},
          ),
        ),
      );
  }

  Future<void> _handleWidgetAction(String action) async {
    if (!mounted) return;
    final quickEntry = QuickEntryPayload.tryParseAction(action);
    if (quickEntry != null) {
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => AddTransactionScreen(
            initialIsExpense: quickEntry.isExpense,
            initialTitle: quickEntry.title,
            initialNotes: quickEntry.notes,
            initialDate: quickEntry.timestamp,
            autofocusAmount: true,
          ),
        ),
      );
      return;
    }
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
      (Icons.dashboard_outlined, Icons.dashboard_rounded, l10n.navHome),
      (Icons.repeat_rounded, Icons.repeat_on_rounded, l10n.navFixed),
      (Icons.receipt_long_outlined, Icons.receipt_long_rounded, l10n.navTransactions),
      (Icons.savings_outlined, Icons.savings_rounded, l10n.navSavings),
      (Icons.insights_outlined, Icons.insights_rounded, l10n.navAnalytics),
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
                  icon: Icon(item.$1),
                  selectedIcon: Icon(item.$2),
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
              icon: Icon(item.$1),
              selectedIcon: Icon(item.$2),
              label: item.$3,
            );
          }).toList(),
        ),
      ),
    );
  }
}
