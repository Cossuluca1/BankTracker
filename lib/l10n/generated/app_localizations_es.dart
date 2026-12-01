// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'BankTracker';

  @override
  String get navHome => 'Inicio';

  @override
  String get navFixed => 'Fijos';

  @override
  String get navTransactions => 'Movimientos';

  @override
  String get navSavings => 'Ahorros';

  @override
  String get navAnalytics => 'Análisis';

  @override
  String get tooltipWifiSync => 'Sincronización Wi-Fi Local (Android ↔ Linux)';

  @override
  String get tooltipShowAmounts => 'Mostrar importes';

  @override
  String get tooltipHideAmounts => 'Ocultar importes';

  @override
  String get tooltipSettings => 'Ajustes';

  @override
  String get cancel => 'Cancelar';

  @override
  String get save => 'Guardar';

  @override
  String get saveChanges => 'Guardar cambios';

  @override
  String get delete => 'Eliminar';

  @override
  String get close => 'Cerrar';

  @override
  String get confirm => 'Confirmar';

  @override
  String get ignore => 'Ignorar';

  @override
  String get edit => 'Editar';

  @override
  String get ok => 'OK';

  @override
  String get today => 'Hoy';

  @override
  String get yesterday => 'Ayer';

  @override
  String get all => 'Todos';

  @override
  String get allAccounts => 'Todas las cuentas';

  @override
  String get system => 'Sistema';

  @override
  String get light => 'Claro';

  @override
  String get dark => 'Oscuro';

  @override
  String get manage => 'Gestionar';

  @override
  String get seeAll => 'Ver todos';

  @override
  String get newLabel => 'Nuevo';

  @override
  String get defaultBadge => 'Predeterminado';

  @override
  String get notesOptional => 'Notas (opcional)';

  @override
  String get category => 'Categoría';

  @override
  String get accountCard => 'Cuenta / Tarjeta';

  @override
  String amountWithSymbol(Object symbol) {
    return 'Importe ($symbol)';
  }

  @override
  String get enterValidAmount => 'Introduce un importe válido > 0';

  @override
  String get enterName => 'Introduce un nombre';

  @override
  String get previousMonth => 'Mes anterior';

  @override
  String get nextMonth => 'Mes siguiente';

  @override
  String get newExpense => 'Nuevo Gasto';

  @override
  String get realSpendableBalance => 'Saldo Disponible Real';

  @override
  String get availableStatus => 'Disponible';

  @override
  String get underReserveStatus => 'Bajo reserva';

  @override
  String get monthIncome => 'Ingresos mes';

  @override
  String get monthExpenses => 'Gastos mes';

  @override
  String get monthSurplus => 'Balance mes';

  @override
  String get transfer => 'Traspaso';

  @override
  String get newAccount => 'Nueva cuenta';

  @override
  String get totalNetWorth => 'Patrimonio Total';

  @override
  String get savingsPotsTitle => 'Huchas';

  @override
  String get dueSoonTitle => 'Vence pronto';

  @override
  String get markPaid => 'Marcar pagado';

  @override
  String get plannedSuffix => 'Programado';

  @override
  String get monthlyBudgetAlertTitle => 'Aviso de Presupuesto Mensual';

  @override
  String get budgetExceededShort => 'Superado';

  @override
  String get budgetNearLimitShort => 'Cerca del límite';

  @override
  String pendingBankNotificationsTitle(Object count) {
    return '$count notificaciones bancarias por confirmar';
  }

  @override
  String get pendingBankNotificationsSubtitle =>
      'Toca para confirmar en 1 toque y aprender la regla';

  @override
  String get upcomingFixedTitle => 'Próximos Gastos Fijos';

  @override
  String get noFixedConfiguredHint =>
      'No hay gastos fijos configurados. Añádelos en Fijos para proteger tu saldo real.';

  @override
  String get allFixedPaidThisMonth =>
      '¡Todos los gastos fijos de este mes ya están pagados!';

  @override
  String dueOnDate(Object date) {
    return 'Vence $date';
  }

  @override
  String get markPaidNowTooltip => 'Marcar como pagado ahora';

  @override
  String get recentTransactions => 'Últimos Movimientos';

  @override
  String get noTransactionsYet => 'Aún no hay movimientos';

  @override
  String get noTransactionsHint =>
      'Añade tu primer gasto o activa la sincronización de notificaciones bancarias en Ajustes.';

  @override
  String spendableNetOnlyPending(Object amount) {
    return 'Neto de gastos fijos pendientes este mes ($amount)';
  }

  @override
  String spendableNetPrefix(Object parts) {
    return 'Neto de $parts';
  }

  @override
  String spendablePartPending(Object amount) {
    return 'fijos pendientes ($amount)';
  }

  @override
  String spendablePartInstallments(Object amount) {
    return 'cuotas futuras ($amount)';
  }

  @override
  String spendablePartPeriodic(Object amount) {
    return 'periódicos ≤40d ($amount)';
  }

  @override
  String spendablePartFuture(Object amount) {
    return 'gastos futuros ≤40d ($amount)';
  }

  @override
  String get fixedAndInstallmentsTitle => 'Fijos y Cuotas';

  @override
  String get newFixed => 'Nuevo Fijo';

  @override
  String get monthlyFixedCommitment => 'Compromiso Fijo Mensual';

  @override
  String activeCountBadge(Object count) {
    return '$count activos';
  }

  @override
  String get dueThisMonthPill => 'Pendiente mes';

  @override
  String get periodicReservePill => 'Periódicos ≤40d';

  @override
  String get installmentsAndPeriodicPill => 'Cuotas + Periód.';

  @override
  String get futureInstallmentsReservePill => 'Reserva cuotas';

  @override
  String totalReservedOnSpendable(Object amount) {
    return 'Total reservado del Saldo Disponible: $amount';
  }

  @override
  String get noFixedEmptyTitle => 'Sin gastos fijos';

  @override
  String get noFixedEmptySubtitle =>
      'Añade gastos recurrentes (mensuales, bimestrales, trimestrales, semestrales o anuales) o planes a cuotas para proteger tu saldo real.';

  @override
  String upcomingPeriodicSection(Object count) {
    return 'Próximos vencimientos periódicos ($count)';
  }

  @override
  String completedInstallmentsTitle(Object count) {
    return 'Cuotas Completadas ($count)';
  }

  @override
  String get completedInstallmentsSubtitle =>
      'Planes finalizados — ya no afectan al saldo';

  @override
  String get freqMonthly => 'Mensual';

  @override
  String get freqBimonthly => 'Bimestral';

  @override
  String get freqQuarterly => 'Trimestral';

  @override
  String get freqSemiannual => 'Semestral';

  @override
  String get freqAnnual => 'Anual';

  @override
  String get unitMonthly => 'cada mes';

  @override
  String get unitBimonthly => 'cada 2 meses';

  @override
  String get unitQuarterly => 'cada 3 meses';

  @override
  String get unitSemiannual => 'cada 6 meses';

  @override
  String get unitAnnual => 'cada año';

  @override
  String get unitPerMonthInstallment => 'al mes';

  @override
  String dayNumber(Object day) {
    return 'Día $day';
  }

  @override
  String installmentPlanProgress(Object paid, Object total) {
    return 'Plan a Cuotas ($paid/$total pagadas)';
  }

  @override
  String get recurringMonthlyTitle => 'Recurrente mensual';

  @override
  String get recurringMonthlySubtitle => 'Se repite cada mes sin fecha fin';

  @override
  String periodicWithin40Subtitle(Object days) {
    return 'En $days días — ya reservado del Disponible (≤40d)';
  }

  @override
  String periodicFarSubtitle(Object unit) {
    return 'Se repite $unit • no afecta al Disponible hasta ≤40d';
  }

  @override
  String periodicDueThisMonthSubtitle(Object unit) {
    return 'Vence este mes ($unit)';
  }

  @override
  String get switchToInstallments => 'Pasar a cuotas';

  @override
  String get paidEarlyTag => 'Pagado por adelantado';

  @override
  String get paidThisMonthTag => 'Pagado este mes';

  @override
  String reservedTag(Object date) {
    return 'Reservado • $date';
  }

  @override
  String expectedOnTag(Object date) {
    return 'Previsto $date';
  }

  @override
  String get autoTag => 'Auto';

  @override
  String get remindSameDayTag => 'Aviso el mismo día';

  @override
  String remindDaysBeforeTag(Object days) {
    return 'Aviso -${days}d';
  }

  @override
  String registerInstallmentBtn(Object next, Object total) {
    return 'Registrar $next/$total';
  }

  @override
  String get registerEarlyBtn => 'Registrar antes';

  @override
  String get registerNowBtn => 'Registrar ahora';

  @override
  String get deleteFixedTitle => 'Eliminar gasto fijo';

  @override
  String deleteFixedContent(Object title) {
    return '¿Eliminar \"$title\"?\nLas transacciones ya registradas permanecerán en el historial.';
  }

  @override
  String get installmentWordSingular => 'cuota';

  @override
  String get installmentWordPlural => 'cuotas';

  @override
  String get editFixedTitle => 'Editar Gasto Fijo';

  @override
  String get newFixedTitle => 'Nuevo Gasto Fijo';

  @override
  String get recurringModeLabel => 'Recurrente';

  @override
  String get installmentsModeLabel => 'A Cuotas';

  @override
  String get frequencyLabel => 'Frecuencia';

  @override
  String get periodicNoSinkingInfo =>
      'Sin provisión mensual: descuenta del Disponible en el mes de vencimiento o hasta 40 días antes.';

  @override
  String get nextDueDateLabel => 'Próxima fecha de vencimiento';

  @override
  String get monthlyChargeDay => 'Día de cargo mensual';

  @override
  String get chargeAccount => 'Cuenta de cargo';

  @override
  String get totalInstallmentsLabel => 'Número total de cuotas';

  @override
  String get alreadyPaidBeforeToday => 'Cuotas pagadas antes de hoy';

  @override
  String get reserveAllRemainingTitle =>
      'Reservar todas las cuotas restantes del Disponible';

  @override
  String get autoInsertTitle => 'Auto-registro al vencer';

  @override
  String get autoInsertSubtitle =>
      'Evita duplicados si llega antes la notificación bancaria';

  @override
  String get reminderNotifTitle => 'Notificación recordatorio';

  @override
  String get reminderAdvanceLabel => 'Aviso anticipado';

  @override
  String get advSameDay => 'El mismo día';

  @override
  String get advOneDay => '1 día antes';

  @override
  String advDaysBefore(Object days) {
    return '$days días antes';
  }

  @override
  String get bankKeywordDedup =>
      'Palabra clave bancaria para deduplicar (opcional)';

  @override
  String get expenseLabel => 'Gasto';

  @override
  String get incomeLabel => 'Ingreso';

  @override
  String get editExpenseTitle => 'Editar Gasto';

  @override
  String get editIncomeTitle => 'Editar Ingreso';

  @override
  String get newIncomeTitle => 'Nuevo Ingreso';

  @override
  String get transferBetweenAccountsTitle => 'Traspaso entre Cuentas';

  @override
  String get fromAccount => 'Desde cuenta';

  @override
  String get toAccount => 'A cuenta';

  @override
  String get saveExpenseBtn => 'Guardar Gasto';

  @override
  String get saveIncomeBtn => 'Guardar Ingreso';

  @override
  String get confirmTransferBtn => 'Confirmar Traspaso';

  @override
  String get fixedExpenseSwitch => 'Gasto Fijo / Recurrente';

  @override
  String get alreadyPaidThisMonth => 'Ya pagado este mes';

  @override
  String get firstInstallmentAlreadyPaid => '1ª cuota ya pagada este mes';

  @override
  String get deleteTransactionTitle => 'Eliminar movimiento';

  @override
  String deleteTransactionConfirm(Object title) {
    return '¿Eliminar \"$title\"?';
  }

  @override
  String get merchantTitleLabel => 'Título / Comercio *';

  @override
  String get dateLabel => 'Fecha';

  @override
  String get searchMerchantHint => 'Buscar comercio o categoría...';

  @override
  String get filterExpenses => 'Gastos';

  @override
  String get filterVariable => 'Variables';

  @override
  String get filterFixed => 'Fijos';

  @override
  String get filterIncome => 'Ingresos';

  @override
  String get filterSavings => 'Ahorros';

  @override
  String netLabel(Object amount) {
    return 'Neto: $amount';
  }

  @override
  String txCountLabel(Object count) {
    return '$count movimientos';
  }

  @override
  String get noTxThisMonth => 'Sin movimientos este mes';

  @override
  String get importCsvTooltip => 'Importar extracto CSV';

  @override
  String get inboxTooltip => 'Bandeja notificaciones';

  @override
  String get confirmCsvTitle => 'Confirmar Importación CSV';

  @override
  String get importBtn => 'Importar';

  @override
  String get fixedBadge => 'Fijo';

  @override
  String get reminderBadge => 'Recordatorio';

  @override
  String deletedSnack(Object title) {
    return '\"$title\" eliminado';
  }

  @override
  String get savingsTitle => 'Huchas y Ahorros';

  @override
  String get newPotBtn => 'Nueva Hucha';

  @override
  String get totalSavingsLabel => 'Total Ahorros';

  @override
  String get depositBtn => 'Ingresar';

  @override
  String get withdrawBtn => 'Retirar';

  @override
  String get noSavingsTitle => 'Sin huchas aún';

  @override
  String get analyticsTitle => 'Análisis y Estadísticas';

  @override
  String get incomeVsExpenses => 'Ingresos vs Gastos';

  @override
  String get fixedVsVariable => 'Fijos vs Variables';

  @override
  String get monthlyBudgetsTitle => 'Presupuestos Mensuales (Variables)';

  @override
  String get categoriesBreakdown => 'Gastos por Categoría';

  @override
  String get topMerchantsTitle => 'Principales Comercios';

  @override
  String get netWorthTrendTitle => 'Evolución Patrimonio Total';

  @override
  String get noDataThisMonth => 'Sin datos para este mes';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get sectionAccounts => 'Cuentas y Tarjetas';

  @override
  String get sectionBankSync => 'Notificaciones Bancarias Android';

  @override
  String get sectionCategories => 'Categorías y Presupuestos';

  @override
  String get sectionAppearance =>
      'Apariencia, Idioma, Privacidad y Recordatorios';

  @override
  String get sectionSyncBackup => 'Sync Wi-Fi Local y Copia Offline';

  @override
  String get sectionData => 'Datos y Demo';

  @override
  String get appThemeLabel => 'Tema de la app';

  @override
  String get languageLabel => 'Idioma';

  @override
  String get languageSystemSubtitle => 'Sigue el idioma del dispositivo';

  @override
  String get currencyLabel => 'Moneda';

  @override
  String get currencySubtitle =>
      'Solo visualización, sin conversión de divisas';

  @override
  String get discreetModeTitle => 'Modo discreto';

  @override
  String discreetModeSubtitle(Object symbol) {
    return 'Oculta los importes en $symbol en toda la app';
  }

  @override
  String get reminderTimeTitle => 'Hora de notificaciones';

  @override
  String reminderTimeSubtitle(Object time) {
    return 'Gastos fijos y futuros a las $time';
  }

  @override
  String get sendTestNotification => 'Enviar notificación de prueba';

  @override
  String get testNotificationSent => '¡Notificación de prueba enviada!';

  @override
  String get addAccountCard => 'Añadir cuenta / tarjeta';

  @override
  String get transferBetweenAccountsItem => 'Traspaso entre cuentas';

  @override
  String get manageCategoriesTitle => 'Gestionar categorías y presupuestos';

  @override
  String get wifiSyncTitle =>
      'Sincronizar por Wi-Fi Local (iOS / Android ↔ Linux)';

  @override
  String get wifiSyncSubtitle =>
      'Conecta teléfono y PC en el mismo Wi-Fi con PIN de 6 dígitos (0 nube)';

  @override
  String get exportBackupJson => 'Exportar Copia Completa (JSON)';

  @override
  String get restoreBackupJson => 'Restaurar Copia (JSON)';

  @override
  String get exportCsv => 'Exportar Movimientos (CSV)';

  @override
  String get loadDemoData => 'Cargar datos de demostración';

  @override
  String get resetAllData => 'Restablecer todos los datos';

  @override
  String get listenerDisconnectedWarning =>
      'Servicio de notificaciones desconectado';

  @override
  String get reconnectBtn => 'Reconectar';

  @override
  String get autostartBatteryBtn => 'Inicio automático / Batería';

  @override
  String get inboxTitle => 'Notificaciones por Confirmar';

  @override
  String get inboxSubtitle =>
      'Al confirmar enseñas a la app a registrarlas automáticamente la próxima vez';

  @override
  String get inboxAllSynced => '¡Todo sincronizado!';

  @override
  String get inboxEmpty => 'No hay notificaciones bancarias pendientes.';

  @override
  String get merchantTitleField => 'Comercio / Título';

  @override
  String get rememberMerchantCheckbox =>
      'Recordar comercio (auto-guardar próxima vez)';

  @override
  String get wifiSyncScreenTitle => 'Sync Wi-Fi Local';

  @override
  String get hostModeTab => 'Anfitrión (Recibir)';

  @override
  String get clientModeTab => 'Cliente (Conectar)';

  @override
  String get startServerBtn => 'Iniciar Servidor Sync';

  @override
  String get stopServerBtn => 'Detener Servidor';

  @override
  String get syncNowBtn => 'Sincronizar Ahora';

  @override
  String get editBalanceTitle => 'Ajustar Saldo';

  @override
  String get realBalanceToday => 'Saldo Real Hoy';

  @override
  String get initialBalanceLabel => 'Saldo Inicial';
}
