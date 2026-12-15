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
  String get sectionSyncBackup => 'Copia Offline y Datos';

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
  String get rememberMerchantCheckbox =>
      'Recordar categoría y nombre para este comercio';

  @override
  String get rememberMerchantEditSubtitle =>
      'Actualiza todos los gastos pasados y futuros con el mismo nombre';

  @override
  String get editBalanceTitle => 'Ajustar Saldo';

  @override
  String get realBalanceToday => 'Saldo Real Hoy';

  @override
  String get initialBalanceLabel => 'Saldo Inicial';

  @override
  String get catHomeRent => 'Casa y Alquiler';

  @override
  String get catUtilitiesBills => 'Suministros y Facturas';

  @override
  String get catGroceriesFood => 'Supermercado y Comida';

  @override
  String get catDiningBars => 'Restaurantes y Bares';

  @override
  String get catTransportCar => 'Transporte y Coche';

  @override
  String get catSubscriptionsTech => 'Suscripciones y Tech';

  @override
  String get catHealthSport => 'Salud y Deporte';

  @override
  String get catShopping => 'Compras';

  @override
  String get catSalaryIncome => 'Salario e Ingresos';

  @override
  String get catRefundsBonus => 'Reembolsos y Bonos';

  @override
  String get catSavingsTransfer => 'Traspaso a Hucha';

  @override
  String get catOther => 'Otros';

  @override
  String get defaultMainAccountName => 'Cuenta Principal';

  @override
  String get dailyAvgLabel => 'Media / día';

  @override
  String get dailyExpensesSubtitle => 'Gastos diarios';

  @override
  String fixedAmountPct(Object amount, Object pct) {
    return 'Fijos: $amount ($pct%)';
  }

  @override
  String variableAmountPct(Object amount, Object pct) {
    return 'Variables: $amount ($pct%)';
  }

  @override
  String get budgetEmptyHint =>
      'Establece un presupuesto mensual para categorías variables (ej. Restaurantes, Compras, Ocio) y recibe un aviso visual en Inicio al 80%.';

  @override
  String budgetOverBy(Object amount) {
    return 'Excedido en $amount';
  }

  @override
  String budgetRemaining(Object amount) {
    return 'Restante: $amount';
  }

  @override
  String get noExpensesThisMonth => 'No hay gastos registrados este mes';

  @override
  String categoryStatDetails(Object pct, Object dailyAvg, Object monthlyAvg) {
    return '$pct% • Media $dailyAvg/día • Media 6M $monthlyAvg/mes';
  }

  @override
  String get topMerchantsOfMonthTitle => 'Principales Comercios del Mes';

  @override
  String get noMerchantsThisMonth => 'Sin comercios este mes';

  @override
  String merchantTxCountSingle(Object category) {
    return '1 movimiento • $category';
  }

  @override
  String merchantTxCountPlural(Object count, Object category) {
    return '$count movimientos • $category';
  }

  @override
  String get allAccountsPlusSavings => 'Todas las cuentas + Huchas';

  @override
  String get mainAccountPlusSavings => 'Cuenta principal + Huchas';

  @override
  String get manageBudgetsSheetTitle => 'Presupuestos Mensuales por Categoría';

  @override
  String get manageBudgetsSheetSubtitle =>
      'Solo cuenta los gastos variables del mes (excluye gastos fijos y traspasos).';

  @override
  String budgetLimitPerMonth(Object amount) {
    return 'Límite: $amount / mes';
  }

  @override
  String get noBudgetSet => 'Sin presupuesto definido';

  @override
  String budgetDialogTitle(Object category) {
    return 'Presupuesto $category';
  }

  @override
  String budgetDialogDescription(Object category) {
    return 'Establece el límite mensual para gastos variables en \"$category\". Déjalo vacío para quitar el presupuesto.';
  }

  @override
  String monthlyBudgetField(Object symbol) {
    return 'Presupuesto mensual ($symbol)';
  }

  @override
  String get budgetHintExample => 'Ej. 250.00';

  @override
  String get removeBtn => 'Quitar';

  @override
  String get vsPrevMonthEmpty => 'vs mes ant. —';

  @override
  String get noDataShort => 'Sin datos';

  @override
  String cashFlowBarSemantics(Object month, Object income, Object expenses) {
    return '$month: Ingresos $income, Gastos $expenses';
  }

  @override
  String get totalExpensesLabel => 'Total Gastos';

  @override
  String get insufficientData => 'Datos insuficientes';

  @override
  String netWorthRangeSemantics(Object start, Object end) {
    return 'Patrimonio de $start a $end';
  }

  @override
  String get dueSoonCountSingle => '1 gasto próximo en los siguientes días';

  @override
  String dueSoonCountPlural(Object count) {
    return '$count gastos próximos en los siguientes días';
  }

  @override
  String remainingInstallmentsLabel(Object count, Object unit, Object amount) {
    return 'Restante: $count $unit ($amount)';
  }

  @override
  String completedPlanSummary(
    Object paid,
    Object total,
    Object unit,
    Object amount,
  ) {
    return 'Completado ($paid/$total $unit • Total $amount)';
  }

  @override
  String get reserveAllTooltipOn =>
      'Reservando todas las cuotas restantes (toca para descontar solo el mes)';

  @override
  String get reserveAllTooltipOff =>
      'Descontando solo el mes (toca para reservar todas las cuotas restantes)';

  @override
  String get installmentExpenseNameLabel => 'Nombre del pago a cuotas *';

  @override
  String get fixedExpenseNameLabel => 'Nombre del gasto fijo *';

  @override
  String get installmentExpenseNameHint =>
      'Ej. PayPal 3 cuotas, Financiación Coche';

  @override
  String get periodicExpenseNameHint => 'Ej. Seguro Coche, IBI, Luz';

  @override
  String get monthlyExpenseNameHint => 'Ej. Alquiler, Gimnasio, Netflix';

  @override
  String planTotalSummary(Object total, Object count, Object single) {
    return 'Total del plan: $total ($count × $single)';
  }

  @override
  String alreadyLoggedInAppCount(Object count) {
    return 'Ya registradas en la app: $count';
  }

  @override
  String get reserveAllSubtitleOn =>
      'Descuenta de inmediato todo el importe restante del Disponible (ideal para 3–6 cuotas)';

  @override
  String get reserveAllSubtitleOff =>
      'Solo descuenta la cuota del mes actual (ideal para préstamos largos)';

  @override
  String get bankKeywordDedupHint => 'Ej. netflix, klarna, paypal, alquiler';

  @override
  String get decreaseTooltip => 'Disminuir';

  @override
  String get increaseTooltip => 'Aumentar';

  @override
  String csvAllDuplicatesSnack(Object count) {
    return '¡Los $count movimientos ya están importados!';
  }

  @override
  String get csvNoValidRowsSnack =>
      'No se encontraron movimientos válidos en el archivo CSV.';

  @override
  String csvConfirmContent(Object newCount, Object duplicates, Object skipped) {
    return 'Se encontraron $newCount nuevos movimientos para importar.\nDuplicados omitidos: $duplicates\nFilas ignoradas: $skipped';
  }

  @override
  String csvImportedSuccessSnack(Object count) {
    return '¡$count movimientos importados con éxito!';
  }

  @override
  String accountTransferInfoDialog(Object date) {
    return 'Traspaso entre cuentas del $date.\nSi lo eliminas, los saldos de ambas cuentas se actualizarán automáticamente.';
  }

  @override
  String savingsTransferInfoDialog(Object date) {
    return 'Traspaso de hucha del $date.\nSi lo eliminas, el saldo de la hucha se restaurará automáticamente.';
  }

  @override
  String get savingsHeroHint =>
      'Cada ingreso mueve dinero de tu cuenta a la hucha sin contar como gasto en las estadísticas.';

  @override
  String get noSavingsSubtitle =>
      'Crea huchas separadas (ej. Fondo de Emergencia, Viajes, Vacaciones) y mueve fondos con un toque.';

  @override
  String goalAmountLabel(Object amount) {
    return 'Objetivo: $amount';
  }

  @override
  String percentReachedLabel(Object pct) {
    return '$pct% alcanzado';
  }

  @override
  String depositToPotTitle(Object pot) {
    return 'Ingresar en $pot';
  }

  @override
  String withdrawFromPotTitle(Object pot) {
    return 'Retirar de $pot';
  }

  @override
  String depositTransferDesc(Object account, Object pot) {
    return 'El dinero se moverá de $account a $pot.';
  }

  @override
  String withdrawTransferDesc(Object pot, Object account) {
    return 'El dinero volverá de $pot a $account.';
  }

  @override
  String get editPotTitle => 'Editar Hucha';

  @override
  String get nameRequiredLabel => 'Nombre *';

  @override
  String get potNameHint => 'Ej. Fondo de Emergencia, Ahorros';

  @override
  String currentBalanceWithSymbol(Object symbol) {
    return 'Saldo actual ($symbol)';
  }

  @override
  String optionalGoalWithSymbol(Object symbol) {
    return 'Objetivo opcional ($symbol)';
  }

  @override
  String get leaveEmptyIfNotNeeded => 'Déjalo vacío si no es necesario';

  @override
  String get iconLabel => 'Icono';

  @override
  String get colorLabel => 'Color';

  @override
  String get deletePotTitle => 'Eliminar hucha';

  @override
  String deletePotConfirm(Object name) {
    return '¿Eliminar \"$name\"?';
  }

  @override
  String singleInstallmentAmountWithSymbol(Object symbol) {
    return 'Importe de cada cuota ($symbol)';
  }

  @override
  String get transferExplanation =>
      'El traspaso mueve fondos entre tus cuentas sin alterar gastos, ingresos ni presupuestos.';

  @override
  String get expenseTitleHint => 'Ej. Supermercado, Alquiler, PayPal 3 cuotas';

  @override
  String get incomeTitleHint => 'Ej. Salario, Reembolso';

  @override
  String get enterTitleError => 'Introduce un título';

  @override
  String get fixedSwitchEditSubtitle => 'Marcar como gasto fijo';

  @override
  String get fixedSwitchNewSubtitle =>
      'Recurrente periódicamente o dividida en N cuotas';

  @override
  String get futureReminderTitle => 'Recordatorio de gasto futuro';

  @override
  String get futureReminderDisabledSubtitle =>
      'Sin aviso antes de la fecha elegida';

  @override
  String futureReminderScheduledSubtitle(Object date, Object time) {
    return 'Notificación el $date a las $time + aviso en Inicio';
  }

  @override
  String get futureReminderHomeOnlySubtitle =>
      'Aviso visible en la pantalla de Inicio';

  @override
  String get reminderLeadTimeShort => 'Aviso anticipado';

  @override
  String get totalInstallmentsShort => 'Número total de cuotas';

  @override
  String installmentTotalClosedSummary(
    Object total,
    Object count,
    Object unit,
    Object single,
  ) {
    return 'Total: $total ($count $unit de $single). Se cierra automáticamente tras la última cuota.';
  }

  @override
  String get installmentDurationSummarySingle =>
      'Dura exactamente 1 mes y se cierra sola al finalizar.';

  @override
  String installmentDurationSummaryPlural(Object count) {
    return 'Dura exactamente $count meses y se cierra sola al finalizar.';
  }

  @override
  String get reserveAllShortSubtitleOn =>
      'Reserva de inmediato todas las cuotas restantes del saldo disponible';

  @override
  String get reserveAllShortSubtitleOff =>
      'Solo descuenta la cuota del mes actual';

  @override
  String repeatsPeriodicSummary(Object unit, Object date) {
    return 'Se repetirá $unit ($date)';
  }

  @override
  String repeatsMonthlyDaySummary(Object day) {
    return 'Se repetirá cada mes el día $day hasta que la desactives.';
  }

  @override
  String get alreadyPaidSubtitleYes =>
      'Registra el pago en tu cuenta de inmediato';

  @override
  String get alreadyPaidSubtitleNo =>
      'La deja pendiente en la pestaña Fijos para este mes';

  @override
  String get realBalanceHelper =>
      'Introduce la cifra real que ves hoy en esta tarjeta/cuenta:';

  @override
  String get initialBalanceHelper =>
      'Saldo inicial histórico antes de los movimientos registrados:';

  @override
  String get newAccountDialogTitle => 'Nueva Cuenta / Tarjeta';

  @override
  String get editAccountDialogTitle => 'Editar Cuenta';

  @override
  String get accountNameRequiredLabel => 'Nombre de la cuenta *';

  @override
  String get accountNameHint => 'Ej. BBVA, Revolut, Tarjeta, Efectivo';

  @override
  String realBalanceTodayWithSymbol(Object symbol) {
    return 'Saldo real hoy ($symbol)';
  }

  @override
  String get defaultAccountTitle => 'Cuenta predeterminada';

  @override
  String get defaultAccountSubtitle =>
      'Usada por defecto para notificaciones bancarias y nuevos gastos';

  @override
  String get deleteAccountTitle => 'Eliminar cuenta';

  @override
  String deleteAccountConfirm(Object name) {
    return '¿Eliminar \"$name\"?\nLos movimientos y gastos fijos asociados se moverán a la cuenta predeterminada.';
  }

  @override
  String get transferDialogDesc =>
      'Mueve dinero entre dos cuentas sin contarlo como gasto o ingreso en las estadísticas.';

  @override
  String get transferBtn => 'Transferir';

  @override
  String currentBalanceColon(Object amount) {
    return 'Saldo actual: $amount';
  }

  @override
  String get setBalanceTooltip => 'Ajustar saldo';

  @override
  String get addAccountSubtitle =>
      'Gestiona varias cuentas bancarias, tarjetas o efectivo';

  @override
  String get transferAccountsSubtitle =>
      'Mueve fondos entre cuentas sin contarlos como gasto';

  @override
  String get sectionApplePay => 'Automatización Apple Pay y Reglas';

  @override
  String get applePayAutomationTitle => 'Automatización Apple Pay (Atajos)';

  @override
  String get applePayAutomationSubtitle =>
      'Registra automáticamente cada pago con Apple Pay en segundo plano, 100% offline (iOS 16+)';

  @override
  String get learnedMerchantRulesTitle => 'Reglas de comercios aprendidas';

  @override
  String learnedRulesApplePaySubtitle(Object count) {
    return '$count reglas usadas para Apple Pay e importación CSV';
  }

  @override
  String learnedRulesAutoSubtitle(Object count) {
    return '$count reglas usadas para categorizar notificaciones y CSV';
  }

  @override
  String get sectionBankSyncFull =>
      'Sincronización de Notificaciones Bancarias (Universal)';

  @override
  String get bankPermissionNotGrantedTitle =>
      'Permiso de notificaciones bancarias inactivo';

  @override
  String get bankPermissionGrantedTitle =>
      'Acceso a notificaciones Android activo';

  @override
  String get bankPermissionNotGrantedSubtitle =>
      'Toca para activar BankTracker en los ajustes de Android.';

  @override
  String get bankPermissionGrantedSubtitle =>
      'BankTracker escucha localmente las notificaciones de las apps seleccionadas.';

  @override
  String get bankListenerDisconnectedSubtitle =>
      'Permiso activo pero Android/MIUI desconectó el servicio. Toca Reconectar y activa Inicio automático.';

  @override
  String get enableBtn => 'Activar';

  @override
  String get autostartBatterySubtitle =>
      'En Xiaomi/MIUI activa Inicio automático y pon Ahorro de batería en \"Sin restricciones\"';

  @override
  String get publicEditionTitle => 'Edición Pública';

  @override
  String get publicEditionSubtitle =>
      'Esta edición no requiere permiso sensible de lectura de notificaciones (se instala sin bloqueos de Play Protect). Puedes usar Importar CSV, Copia JSON y el Simulador.';

  @override
  String get autoCaptureBankNotifTitle =>
      'Captura automática de notificaciones bancarias';

  @override
  String get autoCaptureBankNotifSubtitle =>
      'Reconoce tanto pagos (gastos) como ingresos/transferencias de cualquier banco o cartera';

  @override
  String get monitoredAppsTitle => 'Apps bancarias y carteras monitorizadas';

  @override
  String monitoredAppsSubtitle(Object count) {
    return '$count apps seleccionadas (Revolut, BBVA, PayPal, Wallet...)';
  }

  @override
  String get simulateNotifTitle => 'Simular / Probar lectura de notificación';

  @override
  String get simulateNotifSubtitle =>
      'Pega el texto de una notificación de tu banco para probar su reconocimiento';

  @override
  String categoriesActiveSubtitle(Object count) {
    return '$count categorías activas (crear, editar o eliminar)';
  }

  @override
  String get exportBackupSubtitle =>
      'Guarda todo para transferir o restaurar datos en Android y iPhone';

  @override
  String backupSavedSnack(Object path) {
    return 'Copia guardada: $path';
  }

  @override
  String get restoreBackupSubtitle =>
      'Reemplaza los datos actuales con un archivo de copia de BankTracker';

  @override
  String get backupRestoredSnack => '¡Copia restaurada con éxito!';

  @override
  String get noValidBackupSelectedSnack =>
      'No se seleccionó ninguna copia válida.';

  @override
  String get exportCsvSubtitle => 'Compatible con Excel y LibreOffice Calc';

  @override
  String csvExportedSnack(Object path) {
    return 'CSV exportado: $path';
  }

  @override
  String get loadDemoSubtitle =>
      'Rellena cuentas, gastos fijos, huchas y gráficos de prueba';

  @override
  String get demoDataLoadedSnack => '¡Datos de demostración cargados!';

  @override
  String get offlinePrivateFooter => 'BankTracker • 100% Offline y Privado';

  @override
  String get applePayGuideTitle => 'Automatización Apple Pay (iOS 16+)';

  @override
  String get applePayGuideIntro =>
      'iOS no permite leer notificaciones bancarias, pero puedes registrar automáticamente cada pago con Apple Pay (iPhone y Apple Watch) en 30 segundos con Atajos:';

  @override
  String get applePayGuideStep1 =>
      'Abre la app Atajos en iPhone → pestaña Automatización → toca + → elige Transacción.';

  @override
  String get applePayGuideStep2 =>
      'Selecciona las tarjetas de Apple Wallet a monitorizar, elige Ejecutar inmediatamente y pulsa Siguiente.';

  @override
  String get applePayGuideStep3 =>
      'Toca Nueva automatización vacía → busca BankTracker → añade la acción Registrar gasto Apple Pay.';

  @override
  String get applePayGuideStep4 =>
      'Vincula los 3 campos a la entrada de Transacción: Importe → Importe, Comercio → Comercio, Tarjeta → Tarjeta o pase, y pulsa OK.';

  @override
  String get applePayGuideHowItWorks =>
      'Cómo funciona: cada gasto se guarda al instante y en silencio en segundo plano. Si el nombre de la tarjeta coincide con una de tus cuentas (ej. Revolut), BankTracker la selecciona automáticamente; si editas el nombre o la categoría de un gasto puedes guardar la regla para las próximas veces.';

  @override
  String get gotItBtn => 'Entendido';

  @override
  String get notifSimulatorTitle => 'Simulador de Notificación Bancaria';

  @override
  String get notifTitleField => 'Título de la notificación';

  @override
  String get notifBodyField => 'Texto de la notificación';

  @override
  String get processNowBtn => 'Procesar ahora';

  @override
  String get notifAutoLoggedSnack =>
      '¡Reconocida y registrada automáticamente!';

  @override
  String get notifNoValidAmountSnack =>
      'No se reconoció ningún importe válido en la notificación.';

  @override
  String get resetAllConfirmTitle => '¿Restablecer todos los datos?';

  @override
  String get resetAllConfirmContent =>
      'Se eliminarán permanentemente movimientos, gastos fijos, huchas y reglas. Haz primero una copia JSON si quieres conservarlos.';

  @override
  String get resetAllBtn => 'Restablecer todo';

  @override
  String get monitoredAppsPageTitle => 'Apps Bancarias Monitorizadas';

  @override
  String get searchBankAppHint => 'Buscar banco, cartera o app...';

  @override
  String get loadInstalledAppsBtn =>
      'Cargar todas las apps instaladas en el teléfono';

  @override
  String get preconfiguredBanksHeader => 'Bancos y Carteras preconfigurados';

  @override
  String get otherInstalledAppsHeader => 'Otras apps instaladas';

  @override
  String get merchantRulesPageTitle => 'Reglas de Comercios';

  @override
  String get merchantRulesEmptyHint =>
      'Cuando editas el nombre o la categoría de un gasto automático y marcas \"Recordar\", BankTracker guarda el comercio aquí para categorizarlo automáticamente la próxima vez.';

  @override
  String merchantRuleSubtitle(Object pattern, Object category) {
    return 'Coincidencia: \"$pattern\" → $category';
  }

  @override
  String get categoriesPageTitle => 'Categorías';

  @override
  String get newCategoryBtn => 'Nueva Categoría';

  @override
  String get editCategoryTitle => 'Editar Categoría';

  @override
  String categoryBudgetSubtitle(Object expense, Object amount) {
    return '$expense • Presupuesto variables: $amount/mes';
  }

  @override
  String categoryNoBudgetSubtitle(Object expense) {
    return '$expense • Sin presupuesto';
  }

  @override
  String get incomeCategorySwitch => 'Categoría de ingreso';

  @override
  String variableMonthlyBudgetField(Object symbol) {
    return 'Presupuesto mensual variables ($symbol, opcional)';
  }

  @override
  String get variableBudgetHelper =>
      'Solo cuenta gastos variables (excluye fijos)';

  @override
  String get monthlyBudgetTitle => 'Presupuesto Mensual Máximo';

  @override
  String get monthlyBudgetCardTitle => 'Presupuesto Mensual';

  @override
  String get monthlyBudgetRemainingLabel => 'Disponible del presupuesto';

  @override
  String monthlyBudgetOverspentLabel(Object amount) {
    return 'Excedido en $amount';
  }

  @override
  String monthlyBudgetSpentOf(Object spent, Object budget) {
    return 'Gastado $spent / $budget';
  }

  @override
  String monthlyBudgetDailyAllowance(Object amount) {
    return '$amount/día';
  }

  @override
  String get monthlyBudgetModeAllTag => 'Incl. fijos';

  @override
  String get monthlyBudgetModeVariableTag => 'Solo variables';

  @override
  String get monthlyBudgetNotSetSubtitle =>
      'No configurado · Toca para fijar un tope mensual en Inicio';

  @override
  String monthlyBudgetActiveSubtitle(Object amount, Object mode) {
    return '$amount/mes • $mode';
  }

  @override
  String monthlyBudgetAmountField(Object symbol) {
    return 'Presupuesto máximo mensual ($symbol)';
  }

  @override
  String get monthlyBudgetIncludeFixedTitle => 'Incluir gastos fijos';

  @override
  String get monthlyBudgetIncludeFixedOnSubtitle =>
      'Cuenta gastos variables + fijos pagados este mes';

  @override
  String get monthlyBudgetIncludeFixedOffSubtitle =>
      'Cuenta solo los gastos variables de este mes';

  @override
  String get monthlyBudgetAlertsSwitchTitle => 'Avisos de umbral (80% y 100%)';

  @override
  String get monthlyBudgetAlertsSwitchSubtitle =>
      'Notificación emergente y aviso en la app una vez por umbral al mes';

  @override
  String get monthlyBudgetRemoveBtn => 'Desactivar';

  @override
  String monthlyBudgetWarningBanner(
    Object pct,
    Object spent,
    Object budget,
    Object remaining,
  ) {
    return 'Presupuesto al $pct%: gastado $spent de $budget (quedan $remaining)';
  }

  @override
  String monthlyBudgetExceededBanner(Object pct, Object overspent) {
    return 'Presupuesto superado ($pct%): excedido en $overspent';
  }

  @override
  String get notifDiagnosticsTitle => 'Diagnóstico de notificaciones';

  @override
  String get notifDiagnosticsSubtitle =>
      'Últimas notificaciones bancarias/wallet vistas por el teléfono (solo local)';

  @override
  String get notifDiagnosticsEmpty =>
      'Aún no se recibieron notificaciones bancarias o de wallet. En Samsung One UI, pon Batería en \"Sin restricciones\" y comprueba el acceso a notificaciones.';

  @override
  String get notifDiagRedactedBadge => 'Oculta por Android 15';

  @override
  String get notifDiagUnmonitoredBadge => 'No supervisada';

  @override
  String get notifDiagParsedOkBadge => 'Reconocida';

  @override
  String get notifDiagParserRejectedBadge => 'Descartada';

  @override
  String get notifDiagRedactedHint =>
      'Android 15 / Samsung One UI 7 está ocultando el texto sensible a apps externas. Puedes desbloquearlo vía adb (RECEIVE_SENSITIVE_NOTIFICATIONS) o usar Google Wallet / CSV.';

  @override
  String get notifDiagEnableAppBtn => 'Supervisar esta app';

  @override
  String get promptMissingAmountTitle => 'Avisar si falta el importe';

  @override
  String get promptMissingAmountSubtitle =>
      'Envía un aviso con respuesta rápida cuando una notificación de pago no incluye el importe';

  @override
  String get notifDiagAmountlessPromptBadge => 'Sin importe (aviso)';
}
