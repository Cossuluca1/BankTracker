import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../l10n/l10n_ext.dart';
import '../models/app_locale_config.dart';
import '../models/bank_source_app.dart';
import '../models/category_item.dart';
import '../models/icon_catalog.dart';
import '../models/merchant_rule.dart';
import '../providers/bank_tracker_provider.dart';
import '../services/bank_notification_parser.dart';
import '../services/native_bridge_service.dart';
import '../services/notification_service.dart';
import '../theme/app_theme.dart';
import '../widgets/balance_edit_dialog.dart';
import '../widgets/monthly_budget_dialog.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = context.watch<BankTrackerProvider>();
    final l10n = context.l10n;
    final isIOS = provider.supportsApplePayShortcuts;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 48),
            children: [
              // 1. ACCOUNTS & CARDS
              _SectionHeader(l10n.sectionAccounts),
              Card(
                child: Column(
                  children: [
                    for (int i = 0; i < provider.accounts.length; i++) ...[
                      if (i > 0) const Divider(height: 1),
                      Builder(
                        builder: (context) {
                          final acc = provider.accounts[i];
                          final accBal = provider.balanceForAccount(acc.id);
                          return ListTile(
                            leading: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: acc.color.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(acc.icon, color: acc.color, size: 20),
                            ),
                            title: Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    l10n.localizedAccountName(acc),
                                    style: const TextStyle(fontWeight: FontWeight.w700),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (acc.isDefault) ...[
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.emerald.withValues(alpha: 0.14),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      l10n.defaultBadge,
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.emerald,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            subtitle: Text(
                              l10n.currentBalanceColon(
                                MoneyFormatter.format(accBal, discreet: provider.discreetMode),
                              ),
                              style: const TextStyle(fontSize: 12),
                            ),
                            trailing: IconButton(
                              tooltip: l10n.setBalanceTooltip,
                              icon: const Icon(Icons.account_balance_wallet_outlined, size: 20),
                              onPressed: () => showDialog(
                                context: context,
                                builder: (_) => BalanceEditDialog(accountId: acc.id),
                              ),
                            ),
                            onTap: () => showAccountFormDialog(context, initial: acc),
                          );
                        },
                      ),
                    ],
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.add_card_rounded, color: AppColors.emerald),
                      title: Text(
                        l10n.addAccountCard,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        l10n.addAccountSubtitle,
                        style: const TextStyle(fontSize: 12),
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => showAccountFormDialog(context),
                    ),
                    if (provider.accounts.length >= 2) ...[
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.swap_horiz_rounded, color: AppColors.info),
                        title: Text(
                          l10n.transferBetweenAccountsItem,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          l10n.transferAccountsSubtitle,
                          style: const TextStyle(fontSize: 12),
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => showAccountTransferDialog(context),
                      ),
                    ],
                    const Divider(height: 1),
                    ListTile(
                      leading: Icon(
                        Icons.track_changes_rounded,
                        color: provider.currentMonthBudgetStatus?.isExceeded == true
                            ? AppColors.expense
                            : (provider.currentMonthBudgetStatus?.isWarning == true
                                ? AppColors.warning
                                : AppColors.emerald),
                      ),
                      title: Text(
                        l10n.monthlyBudgetTitle,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        provider.hasMonthlySpendingBudget
                            ? l10n.monthlyBudgetActiveSubtitle(
                                MoneyFormatter.format(
                                  provider.monthlySpendingBudget!,
                                  discreet: provider.discreetMode,
                                ),
                                provider.monthlyBudgetIncludeFixed
                                    ? l10n.monthlyBudgetModeAllTag
                                    : l10n.monthlyBudgetModeVariableTag,
                              )
                            : l10n.monthlyBudgetNotSetSubtitle,
                        style: const TextStyle(fontSize: 12),
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => showMonthlyBudgetDialog(context),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // 2. UNIVERSAL BANK NOTIFICATION SYNC (Android) or APPLE PAY AUTOMATION (iOS)
              if (isIOS) ...[
                _SectionHeader(l10n.sectionApplePay),
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.contactless_rounded, color: AppColors.emerald),
                        title: Text(
                          l10n.applePayAutomationTitle,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          l10n.applePayAutomationSubtitle,
                          style: const TextStyle(fontSize: 12),
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => _showApplePayAutomationGuide(context),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.auto_awesome_outlined),
                        title: Text(l10n.learnedMerchantRulesTitle),
                        subtitle: Text(
                          l10n.learnedRulesApplePaySubtitle(provider.merchantRules.length),
                          style: const TextStyle(fontSize: 12),
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const _MerchantRulesScreen()),
                        ),
                      ),
                    ],
                  ),
                ),
              ] else ...[
                _SectionHeader(l10n.sectionBankSyncFull),
                Card(
                  child: Column(
                    children: [
                      if (provider.supportsAndroidBankSync) ...[
                        ListTile(
                          leading: Icon(
                            (provider.androidListenerGranted &&
                                    provider.androidListenerConnected)
                                ? Icons.verified_user_rounded
                                : Icons.warning_amber_rounded,
                            color: (provider.androidListenerGranted &&
                                    provider.androidListenerConnected)
                                ? AppColors.emerald
                                : AppColors.warning,
                          ),
                          title: Text(
                            !provider.androidListenerGranted
                                ? l10n.bankPermissionNotGrantedTitle
                                : (provider.androidListenerConnected
                                    ? l10n.bankPermissionGrantedTitle
                                    : l10n.listenerDisconnectedWarning),
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          subtitle: Text(
                            !provider.androidListenerGranted
                                ? l10n.bankPermissionNotGrantedSubtitle
                                : (provider.androidListenerConnected
                                    ? l10n.bankPermissionGrantedSubtitle
                                    : l10n.bankListenerDisconnectedSubtitle),
                            style: const TextStyle(fontSize: 12),
                          ),
                          trailing: FilledButton.tonal(
                            onPressed: () async {
                              if (!provider.androidListenerGranted) {
                                await provider.openNotificationListenerSettings();
                              } else if (!provider.androidListenerConnected) {
                                await provider.rebindAndroidNotificationListener();
                              } else {
                                await provider.openNotificationListenerSettings();
                              }
                            },
                            child: Text(
                              !provider.androidListenerGranted
                                  ? l10n.enableBtn
                                  : (provider.androidListenerConnected
                                      ? l10n.manage
                                      : l10n.reconnectBtn),
                            ),
                          ),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.battery_saver_rounded),
                          title: Text(l10n.autostartBatteryBtn),
                          subtitle: Text(
                            l10n.autostartBatterySubtitle,
                            style: const TextStyle(fontSize: 12),
                          ),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => provider.openAutostartOrAppSettings(),
                        ),
                      ] else
                        ListTile(
                          leading: const Icon(Icons.verified_outlined, color: AppColors.info),
                          title: Text(l10n.publicEditionTitle, style: const TextStyle(fontWeight: FontWeight.w700)),
                          subtitle: Text(
                            l10n.publicEditionSubtitle,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                      const Divider(height: 1),
                      SwitchListTile(
                        title: Text(l10n.autoCaptureBankNotifTitle),
                        subtitle: Text(
                          l10n.autoCaptureBankNotifSubtitle,
                          style: const TextStyle(fontSize: 12),
                        ),
                        value: provider.bankSyncEnabled,
                        onChanged: provider.setBankSyncEnabled,
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        title: Text(l10n.promptMissingAmountTitle),
                        subtitle: Text(
                          l10n.promptMissingAmountSubtitle,
                          style: const TextStyle(fontSize: 12),
                        ),
                        value: provider.promptWhenAmountMissing,
                        onChanged: provider.bankSyncEnabled
                            ? provider.setPromptWhenAmountMissing
                            : null,
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.apps_rounded),
                        title: Text(l10n.monitoredAppsTitle),
                        subtitle: Text(
                          l10n.monitoredAppsSubtitle(provider.monitoredPackages.length),
                          style: const TextStyle(fontSize: 12),
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const _MonitoredAppsScreen()),
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.auto_awesome_outlined),
                        title: Text(l10n.learnedMerchantRulesTitle),
                        subtitle: Text(
                          l10n.learnedRulesAutoSubtitle(provider.merchantRules.length),
                          style: const TextStyle(fontSize: 12),
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const _MerchantRulesScreen()),
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.science_outlined, color: AppColors.emerald),
                        title: Text(l10n.simulateNotifTitle),
                        subtitle: Text(
                          l10n.simulateNotifSubtitle,
                          style: const TextStyle(fontSize: 12),
                        ),
                        trailing: const Icon(Icons.play_arrow_rounded),
                        onTap: () => _openNotificationSimulator(context),
                      ),
                      if (provider.supportsAndroidBankSync) ...[
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.bug_report_outlined),
                          title: Text(l10n.notifDiagnosticsTitle),
                          subtitle: Text(
                            l10n.notifDiagnosticsSubtitle,
                            style: const TextStyle(fontSize: 12),
                          ),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const _NotificationDiagnosticsScreen(),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 16),

              // 3. CUSTOM CATEGORIES
              _SectionHeader(l10n.sectionCategories),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.category_outlined),
                  title: Text(l10n.manageCategoriesTitle),
                  subtitle: Text(
                    l10n.categoriesActiveSubtitle(provider.categories.length),
                    style: const TextStyle(fontSize: 12),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const _CategoriesScreen()),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // 4. APPEARANCE, LANGUAGE, CURRENCY & PRIVACY
              _SectionHeader(l10n.sectionAppearance),
              Card(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l10n.appThemeLabel, style: const TextStyle(fontWeight: FontWeight.w700)),
                          const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            child: SegmentedButton<ThemeMode>(
                              segments: [
                                ButtonSegment(value: ThemeMode.system, label: Text(l10n.system)),
                                ButtonSegment(value: ThemeMode.light, label: Text(l10n.light)),
                                ButtonSegment(value: ThemeMode.dark, label: Text(l10n.dark)),
                              ],
                              selected: {provider.themeMode},
                              onSelectionChanged: (s) => provider.setThemeMode(s.first),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.language_rounded, size: 18),
                              const SizedBox(width: 8),
                              Text(l10n.languageLabel, style: const TextStyle(fontWeight: FontWeight.w700)),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            l10n.languageSystemSubtitle,
                            style: TextStyle(fontSize: 11.5, color: theme.colorScheme.onSurfaceVariant),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              ChoiceChip(
                                label: Text(l10n.system),
                                selected: provider.languagePreference == AppLocaleConfig.systemCode,
                                visualDensity: VisualDensity.compact,
                                onSelected: (_) =>
                                    provider.setLanguagePreference(AppLocaleConfig.systemCode),
                              ),
                              ...AppLocaleConfig.supportedLanguageCodes.map((code) {
                                return ChoiceChip(
                                  label: Text(AppLocaleConfig.nativeLanguageName(code)),
                                  selected: provider.languagePreference == code,
                                  visualDensity: VisualDensity.compact,
                                  onSelected: (_) => provider.setLanguagePreference(code),
                                );
                              }),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.currency_exchange_rounded, size: 18),
                              const SizedBox(width: 8),
                              Text(l10n.currencyLabel, style: const TextStyle(fontWeight: FontWeight.w700)),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            l10n.currencySubtitle,
                            style: TextStyle(fontSize: 11.5, color: theme.colorScheme.onSurfaceVariant),
                          ),
                          const SizedBox(height: 8),
                          SizedBox(
                            width: double.infinity,
                            child: SegmentedButton<AppCurrency>(
                              segments: AppCurrency.values.map((c) {
                                return ButtonSegment<AppCurrency>(
                                  value: c,
                                  label: Text(
                                    c == AppCurrency.chf ? 'CHF' : '${c.symbol} ${c.code}',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                );
                              }).toList(),
                              selected: {provider.currency},
                              onSelectionChanged: (sel) => provider.setCurrency(sel.first),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      title: Text(l10n.discreetModeTitle),
                      subtitle: Text(
                        l10n.discreetModeSubtitle(provider.currency.symbol),
                        style: const TextStyle(fontSize: 12),
                      ),
                      value: provider.discreetMode,
                      onChanged: (_) => provider.toggleDiscreetMode(),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.schedule_rounded),
                      title: Text(l10n.reminderTimeTitle),
                      subtitle: Text(
                        l10n.reminderTimeSubtitle(
                          '${provider.reminderHour.toString().padLeft(2, '0')}:${provider.reminderMinute.toString().padLeft(2, '0')}',
                        ),
                        style: const TextStyle(fontSize: 12),
                      ),
                      trailing: const Icon(Icons.edit_outlined, size: 18),
                      onTap: () async {
                        final picked = await showTimePicker(
                          context: context,
                          initialTime: provider.reminderTime,
                        );
                        if (picked != null) {
                          await provider.setReminderTime(picked);
                        }
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.notifications_active_outlined),
                      title: Text(l10n.sendTestNotification),
                      onTap: () async {
                        await NotificationService.instance.showTestNotification();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(l10n.testNotificationSent),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        }
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // 5. OFFLINE BACKUP, EXPORT & DATA
              _SectionHeader(l10n.sectionSyncBackup),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.backup_outlined, color: AppColors.emerald),
                      title: Text(l10n.exportBackupJson),
                      subtitle: Text(
                        l10n.exportBackupSubtitle,
                        style: const TextStyle(fontSize: 12),
                      ),
                      onTap: () async {
                        final saved = await provider.exportJsonBackupFile();
                        if (context.mounted && saved != null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(l10n.backupSavedSnack(saved)),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        }
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.restore_rounded, color: AppColors.info),
                      title: Text(l10n.restoreBackupJson),
                      subtitle: Text(
                        l10n.restoreBackupSubtitle,
                        style: const TextStyle(fontSize: 12),
                      ),
                      onTap: () async {
                        final ok = await provider.pickAndRestoreJsonBackup();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                ok
                                    ? l10n.backupRestoredSnack
                                    : l10n.noValidBackupSelectedSnack,
                              ),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        }
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.table_view_outlined),
                      title: Text(l10n.exportCsv),
                      subtitle: Text(l10n.exportCsvSubtitle, style: const TextStyle(fontSize: 12)),
                      onTap: () async {
                        final saved = await provider.exportCsvFile();
                        if (context.mounted && saved != null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(l10n.csvExportedSnack(saved)),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        }
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.auto_fix_high_outlined),
                      title: Text(l10n.loadDemoData),
                      subtitle: Text(l10n.loadDemoSubtitle, style: const TextStyle(fontSize: 12)),
                      onTap: () async {
                        await provider.loadDemoData();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(l10n.demoDataLoadedSnack),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        }
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.delete_forever_outlined, color: AppColors.expense),
                      title: Text(
                        l10n.resetAllData,
                        style: const TextStyle(color: AppColors.expense, fontWeight: FontWeight.w700),
                      ),
                      onTap: () => _confirmReset(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: Text(
                  l10n.offlinePrivateFooter,
                  style: TextStyle(fontSize: 12, color: theme.colorScheme.onSurfaceVariant),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showApplePayAutomationGuide(BuildContext context) async {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.outlineVariant,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Icon(Icons.contactless_rounded, color: AppColors.emerald),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      l10n.applePayGuideTitle,
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                l10n.applePayGuideIntro,
                style: TextStyle(
                  fontSize: 13,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 14),
              _GuideStepRow(step: '1', text: l10n.applePayGuideStep1),
              _GuideStepRow(step: '2', text: l10n.applePayGuideStep2),
              _GuideStepRow(step: '3', text: l10n.applePayGuideStep3),
              _GuideStepRow(step: '4', text: l10n.applePayGuideStep4),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.emerald.withValues(alpha: 0.09),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  l10n.applePayGuideHowItWorks,
                  style: const TextStyle(fontSize: 12),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(l10n.gotItBtn),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openNotificationSimulator(BuildContext context) async {
    final l10n = context.l10n;
    final titleCtrl = TextEditingController(text: 'BPER Banca');
    final bodyCtrl = TextEditingController(
      text: 'Pagamento autorizzato di € 24,90 presso CONAD SUPERSTORE con carta ****1234',
    );
    String pkg = 'it.gruppobper.ams.android.bper';

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(l10n.notifSimulatorTitle),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    ActionChip(
                      label: const Text('BPER', style: TextStyle(fontSize: 11)),
                      onPressed: () => setState(() {
                        pkg = 'it.gruppobper.ams.android.bper';
                        titleCtrl.text = 'BPER Banca';
                        bodyCtrl.text =
                            'Pagamento autorizzato di € 24,90 presso CONAD SUPERSTORE con carta ****1234';
                      }),
                    ),
                    ActionChip(
                      label: const Text('Revolut', style: TextStyle(fontSize: 11)),
                      onPressed: () => setState(() {
                        pkg = 'com.revolut.revolut';
                        titleCtrl.text = 'Amazon.it';
                        bodyCtrl.text = 'Hai speso €39,99 presso Amazon.it';
                      }),
                    ),
                    ActionChip(
                      label: Text(l10n.incomeLabel, style: const TextStyle(fontSize: 11)),
                      onPressed: () => setState(() {
                        pkg = 'com.latuabancaperandroid';
                        titleCtrl.text = 'Intesa Sanpaolo';
                        bodyCtrl.text = 'Bonifico ricevuto di +1.950,00 EUR da Azienda SRL';
                      }),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: titleCtrl,
                  decoration: InputDecoration(labelText: l10n.notifTitleField, isDense: true),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: bodyCtrl,
                  maxLines: 3,
                  decoration: InputDecoration(labelText: l10n.notifBodyField, isDense: true),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: Text(l10n.close)),
            FilledButton(
              onPressed: () async {
                final provider = context.read<BankTrackerProvider>();
                final ok = await provider.ingestRawBankNotification(
                  RawBankNotification(
                    packageName: pkg,
                    appName: BankSourceApp.resolveAppName(pkg),
                    title: titleCtrl.text.trim(),
                    body: bodyCtrl.text.trim(),
                    timestamp: DateTime.now(),
                  ),
                );
                if (!ctx.mounted) return;
                Navigator.of(ctx).pop();
                if (ok && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(l10n.notifAutoLoggedSnack),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                } else if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(l10n.notifNoValidAmountSnack),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              },
              child: Text(l10n.processNowBtn),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmReset(BuildContext context) async {
    final l10n = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.resetAllConfirmTitle),
        content: Text(l10n.resetAllConfirmContent),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(l10n.cancel)),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.expense),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.resetAllBtn),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      await context.read<BankTrackerProvider>().resetAllData();
    }
  }
}

class _GuideStepRow extends StatelessWidget {
  final String step;
  final String text;

  const _GuideStepRow({required this.step, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 12,
            backgroundColor: AppColors.emerald.withValues(alpha: 0.16),
            child: Text(
              step,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: AppColors.emerald,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text, style: const TextStyle(fontSize: 13)),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w800,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}

// --- SUB-SCREEN: MONITORED BANK & WALLET APPS ---

class _MonitoredAppsScreen extends StatefulWidget {
  const _MonitoredAppsScreen();

  @override
  State<_MonitoredAppsScreen> createState() => _MonitoredAppsScreenState();
}

class _MonitoredAppsScreenState extends State<_MonitoredAppsScreen> {
  String _search = '';
  List<InstalledAppInfo>? _installedApps;
  bool _loadingInstalled = false;

  Future<void> _loadInstalled() async {
    setState(() => _loadingInstalled = true);
    final apps = await context.read<BankTrackerProvider>().loadInstalledAndroidApps();
    if (mounted) {
      setState(() {
        _installedApps = apps;
        _loadingInstalled = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BankTrackerProvider>();
    final l10n = context.l10n;
    final monitored = provider.monitoredPackages;
    final q = _search.toLowerCase();

    final knownFiltered = BankSourceApp.knownApps.where((a) {
      if (q.isEmpty) return true;
      return a.displayName.toLowerCase().contains(q) ||
          a.packageName.toLowerCase().contains(q);
    }).toList();

    final installedFiltered = (_installedApps ?? []).where((a) {
      if (BankSourceApp.knownApps.any((k) => k.packageName == a.packageName)) {
        return false;
      }
      if (q.isEmpty) return true;
      return a.appName.toLowerCase().contains(q) ||
          a.packageName.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.monitoredAppsPageTitle)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              decoration: InputDecoration(
                hintText: l10n.searchBankAppHint,
                prefixIcon: const Icon(Icons.search_rounded, size: 20),
                isDense: true,
              ),
              onChanged: (v) => setState(() => _search = v),
            ),
          ),
          if (provider.supportsAndroidBankSync && _installedApps == null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: OutlinedButton.icon(
                onPressed: _loadingInstalled ? null : _loadInstalled,
                icon: _loadingInstalled
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.phone_android_rounded),
                label: Text(l10n.loadInstalledAppsBtn),
              ),
            ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
              children: [
                _SectionHeader(l10n.preconfiguredBanksHeader),
                Card(
                  child: Column(
                    children: knownFiltered.map((app) {
                      final enabled = monitored.contains(app.packageName);
                      return SwitchListTile(
                        title: Text(app.displayName, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                        subtitle: Text('${app.group} • ${app.packageName}', style: const TextStyle(fontSize: 11)),
                        value: enabled,
                        onChanged: (v) => provider.toggleMonitoredPackage(app.packageName, v),
                      );
                    }).toList(),
                  ),
                ),
                if (installedFiltered.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  _SectionHeader(l10n.otherInstalledAppsHeader),
                  Card(
                    child: Column(
                      children: installedFiltered.map((app) {
                        final enabled = monitored.contains(app.packageName);
                        return SwitchListTile(
                          title: Text(app.appName, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                          subtitle: Text(app.packageName, style: const TextStyle(fontSize: 11)),
                          value: enabled,
                          onChanged: (v) => provider.toggleMonitoredPackage(app.packageName, v),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// --- SUB-SCREEN: NOTIFICATION DIAGNOSTICS (ANDROID) ---

class _NotificationDiagnosticsScreen extends StatefulWidget {
  const _NotificationDiagnosticsScreen();

  @override
  State<_NotificationDiagnosticsScreen> createState() =>
      _NotificationDiagnosticsScreenState();
}

class _NotificationDiagnosticsScreenState
    extends State<_NotificationDiagnosticsScreen> {
  List<NotificationDiagnosticEntry> _entries = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    setState(() => _loading = true);
    final provider = context.read<BankTrackerProvider>();
    await provider.refreshAndroidPermissionState();
    final items = await provider.loadNotificationDiagnostics();
    if (mounted) {
      setState(() {
        _entries = items;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BankTrackerProvider>();
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.notifDiagnosticsTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _reload,
          ),
          if (_entries.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep_outlined),
              onPressed: () async {
                await provider.clearNotificationDiagnostics();
                await _reload();
              },
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _entries.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      l10n.notifDiagnosticsEmpty,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: _entries.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (_, idx) {
                    final e = _entries[idx];
                    final isRedacted = e.status == 'redacted' ||
                        BankNotificationParser.isRedactedSensitiveNotification(
                          '${e.title} ${e.body}',
                        );
                    final isUnmonitored = e.status == 'unmonitored';
                    final parsed = e.status == 'captured' && !isRedacted
                        ? BankNotificationParser.parse(
                            packageName: e.packageName,
                            appName: e.appName,
                            title: e.title,
                            body: e.body,
                            receivedAt: e.timestamp,
                            rules: provider.merchantRules,
                            activeRecurring: const [],
                            paidRecurringIdsThisMonth: const {},
                          )
                        : null;

                    final String badgeText;
                    final Color finalColor;
                    if (isRedacted) {
                      badgeText = l10n.notifDiagRedactedBadge;
                      finalColor = AppColors.expense;
                    } else if (isUnmonitored) {
                      badgeText = l10n.notifDiagUnmonitoredBadge;
                      finalColor = AppColors.warning;
                    } else if (e.status == 'amountless_prompt') {
                      badgeText = l10n.notifDiagAmountlessPromptBadge;
                      finalColor = AppColors.info;
                    } else if (e.status == 'captured') {
                      if (parsed != null) {
                        badgeText =
                            '${l10n.notifDiagParsedOkBadge} (${MoneyFormatter.format(parsed.amount)})';
                        finalColor = AppColors.emerald;
                      } else {
                        badgeText = l10n.notifDiagParserRejectedBadge;
                        finalColor = AppColors.warning;
                      }
                    } else {
                      badgeText = e.status;
                      finalColor = theme.colorScheme.onSurfaceVariant;
                    }

                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    '${e.appName} • ${DateFormat('dd/MM HH:mm:ss').format(e.timestamp)}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: finalColor.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    badgeText,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      color: finalColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              e.packageName,
                              style: TextStyle(
                                fontSize: 11,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            if (e.title.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                e.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12.5,
                                ),
                              ),
                            ],
                            if (e.body.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                e.body,
                                style: const TextStyle(fontSize: 12),
                              ),
                            ],
                            if (isRedacted) ...[
                              const SizedBox(height: 6),
                              Text(
                                l10n.notifDiagRedactedHint,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: AppColors.expense,
                                ),
                              ),
                            ],
                            if (isUnmonitored &&
                                !provider.monitoredPackages.contains(e.packageName)) ...[
                              const SizedBox(height: 8),
                              Align(
                                alignment: Alignment.centerRight,
                                child: FilledButton.tonal(
                                  onPressed: () async {
                                    await provider.toggleMonitoredPackage(
                                      e.packageName,
                                      true,
                                    );
                                    await _reload();
                                  },
                                  child: Text(l10n.notifDiagEnableAppBtn),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}

// --- SUB-SCREEN: LEARNED MERCHANT RULES ---

class _MerchantRulesScreen extends StatelessWidget {
  const _MerchantRulesScreen();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BankTrackerProvider>();
    final l10n = context.l10n;
    final rules = provider.merchantRules;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.merchantRulesPageTitle)),
      body: rules.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  l10n.merchantRulesEmptyHint,
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: rules.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (_, idx) {
                final r = rules[idx];
                final cat = provider.categoryById(r.categoryId);
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: cat.color.withValues(alpha: 0.14),
                      child: Icon(cat.icon, color: cat.color, size: 18),
                    ),
                    title: Text(r.displayName, style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text(
                      l10n.merchantRuleSubtitle(
                        r.merchantPattern,
                        l10n.localizedCategoryName(cat),
                      ),
                      style: const TextStyle(fontSize: 12),
                    ),
                    onTap: () => _openEditCategoryDialog(context, r),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit_outlined, size: 20),
                          tooltip: l10n.edit,
                          onPressed: () => _openEditCategoryDialog(context, r),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            size: 20,
                            color: AppColors.expense,
                          ),
                          tooltip: l10n.delete,
                          onPressed: () => provider.deleteMerchantRule(r.id),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  Future<void> _openEditCategoryDialog(
    BuildContext context,
    MerchantRule rule,
  ) async {
    final provider = context.read<BankTrackerProvider>();
    final categories =
        rule.isExpense ? provider.expenseCategories : provider.incomeCategories;
    if (categories.isEmpty) return;

    String selectedCategoryId = categories.any((c) => c.id == rule.categoryId)
        ? rule.categoryId
        : categories.first.id;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) {
          final dlgL10n = ctx.l10n;
          final theme = Theme.of(ctx);
          return AlertDialog(
            title: Text(rule.displayName),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Match: "${rule.merchantPattern}"',
                    style: TextStyle(
                      fontSize: 12,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    dlgL10n.category,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: categories.map((cat) {
                      final selected = cat.id == selectedCategoryId;
                      return ChoiceChip(
                        avatar: Icon(
                          cat.icon,
                          size: 16,
                          color: selected ? Colors.white : cat.color,
                        ),
                        label: Text(dlgL10n.localizedCategoryName(cat)),
                        selected: selected,
                        selectedColor: cat.color,
                        labelStyle: TextStyle(
                          color: selected ? Colors.white : null,
                          fontWeight:
                              selected ? FontWeight.w700 : FontWeight.w500,
                          fontSize: 12.5,
                        ),
                        onSelected: (_) =>
                            setState(() => selectedCategoryId = cat.id),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: Text(dlgL10n.cancel),
              ),
              FilledButton(
                onPressed: () async {
                  await context.read<BankTrackerProvider>().saveMerchantRule(
                        rule.copyWith(categoryId: selectedCategoryId),
                      );
                  if (ctx.mounted) Navigator.of(ctx).pop();
                },
                child: Text(dlgL10n.save),
              ),
            ],
          );
        },
      ),
    );
  }
}

// --- SUB-SCREEN: CUSTOM CATEGORIES CRUD ---

class _CategoriesScreen extends StatelessWidget {
  const _CategoriesScreen();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BankTrackerProvider>();
    final l10n = context.l10n;
    final cats = provider.categories.where((c) => c.id != 'risparmi').toList();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.categoriesPageTitle)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openCategoryDialog(context),
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.newCategoryBtn),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
        itemCount: cats.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (_, idx) {
          final c = cats[idx];
          return Card(
            child: ListTile(
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: c.color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(c.icon, color: c.color, size: 20),
              ),
              title: Text(l10n.localizedCategoryName(c), style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text(
                c.isIncome
                    ? l10n.incomeLabel
                    : (c.hasMonthlyBudget
                        ? l10n.categoryBudgetSubtitle(
                            l10n.expenseLabel,
                            MoneyFormatter.format(c.monthlyBudget!),
                          )
                        : l10n.categoryNoBudgetSubtitle(l10n.expenseLabel)),
                style: const TextStyle(fontSize: 12),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit_outlined, size: 20),
                    onPressed: () => _openCategoryDialog(context, initial: c),
                  ),
                  if (!c.isSystem)
                    IconButton(
                      icon: const Icon(Icons.delete_outline_rounded, size: 20, color: AppColors.expense),
                      onPressed: () => provider.deleteCategory(c.id),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _openCategoryDialog(BuildContext context, {CategoryItem? initial}) async {
    final l10n = context.l10n;
    final displayedInitialName =
        initial != null ? l10n.localizedCategoryName(initial) : '';
    final nameCtrl = TextEditingController(text: displayedInitialName);
    final budgetCtrl = TextEditingController(
      text: initial?.hasMonthlyBudget == true
          ? initial!.monthlyBudget!.toStringAsFixed(2)
          : '',
    );
    String iconKey = initial?.iconKey ?? 'shopping_cart';
    int colorVal = initial?.colorValue ?? IconCatalog.palette.first;
    bool isIncome = initial?.isIncome ?? false;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) {
          final dlgL10n = ctx.l10n;
          return AlertDialog(
          title: Text(initial == null ? dlgL10n.newCategoryBtn : dlgL10n.editCategoryTitle),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: InputDecoration(labelText: dlgL10n.nameRequiredLabel, isDense: true),
                ),
                const SizedBox(height: 10),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(dlgL10n.incomeCategorySwitch, style: const TextStyle(fontSize: 13)),
                  value: isIncome,
                  onChanged: (v) => setState(() => isIncome = v),
                ),
                if (!isIncome) ...[
                  TextField(
                    controller: budgetCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'^\d*[\.,]?\d{0,2}')),
                    ],
                    decoration: InputDecoration(
                      labelText: dlgL10n.variableMonthlyBudgetField(MoneyFormatter.currencySymbol),
                      hintText: dlgL10n.budgetHintExample,
                      helperText: dlgL10n.variableBudgetHelper,
                      prefixIcon: const Icon(Icons.pie_chart_outline_rounded, size: 18),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                Text(dlgL10n.iconLabel, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: IconCatalog.icons.keys.map((k) {
                    final sel = iconKey == k;
                    return InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () => setState(() => iconKey = k),
                      child: Container(
                        padding: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          color: sel ? Color(colorVal).withValues(alpha: 0.2) : null,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: sel
                                ? Color(colorVal)
                                : Theme.of(ctx).colorScheme.outlineVariant,
                          ),
                        ),
                        child: Icon(IconCatalog.getIcon(k), size: 18, color: Color(colorVal)),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                Text(dlgL10n.colorLabel, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: IconCatalog.palette.map((c) {
                    final sel = colorVal == c;
                    return GestureDetector(
                      onTap: () => setState(() => colorVal = c),
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: Color(c),
                          shape: BoxShape.circle,
                          border: sel ? Border.all(color: Colors.white, width: 2.5) : null,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: Text(dlgL10n.cancel)),
            FilledButton(
              onPressed: () async {
                final name = nameCtrl.text.trim();
                if (name.isEmpty) return;
                final savedName = (initial != null && name == displayedInitialName)
                    ? initial.name
                    : name;
                final parsedBudget = isIncome
                    ? null
                    : double.tryParse(budgetCtrl.text.trim().replaceAll(',', '.'));
                final cat = CategoryItem(
                  id: initial?.id ?? '',
                  name: savedName,
                  iconKey: iconKey,
                  colorValue: colorVal,
                  isIncome: isIncome,
                  isSystem: initial?.isSystem ?? false,
                  sortOrder: initial?.sortOrder ?? 50,
                  monthlyBudget: (parsedBudget != null && parsedBudget > 0)
                      ? parsedBudget
                      : null,
                );
                await context.read<BankTrackerProvider>().saveCategory(
                      cat,
                      isNew: initial == null,
                    );
                if (ctx.mounted) Navigator.of(ctx).pop();
              },
              child: Text(dlgL10n.save),
            ),
          ],
        );
        },
      ),
    );
  }
}
