// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'RevenueWatch';

  @override
  String get tabRevenueCat => 'RevenueCat';

  @override
  String get tabAdMob => 'AdMob';

  @override
  String get tabTransactions => 'Transacciones';

  @override
  String get tabSettings => 'Ajustes';

  @override
  String get demoBadge => 'DEMO';

  @override
  String get demoBanner => 'Modo demo – datos sintéticos';

  @override
  String notConnectedTitle(Object source) {
    return '$source no conectado';
  }

  @override
  String notConnectedBody(Object source) {
    return 'Conecta $source para ver tus cifras aquí.';
  }

  @override
  String get connect => 'Conectar';

  @override
  String get retry => 'Reintentar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get save => 'Guardar';

  @override
  String get delete => 'Eliminar';

  @override
  String get close => 'Cerrar';

  @override
  String get next => 'Siguiente';

  @override
  String get skip => 'Omitir';

  @override
  String get done => 'Listo';

  @override
  String asOf(Object time) {
    return 'Estado: $time';
  }

  @override
  String get staleHint => 'Error al actualizar – se muestran los últimos datos guardados';

  @override
  String get never => 'nunca';

  @override
  String get loading => 'Cargando …';

  @override
  String get notAvailable => 'no disponible';

  @override
  String get unknownValue => 'desconocido';

  @override
  String get provisional => 'provisional';

  @override
  String get incomplete => 'incompleto';

  @override
  String get noData => 'No hay datos para este periodo';

  @override
  String get periodLabel => 'Periodo';

  @override
  String get resolutionLabel => 'Resolución';

  @override
  String get periodCurrentMonth => 'Este mes hasta ayer';

  @override
  String get periodLastMonth => 'Mes pasado';

  @override
  String get periodDays30 => 'Últimos 30 días';

  @override
  String get periodDays90 => 'Últimos 90 días';

  @override
  String periodMonths(int count) {
    return 'Últimos $count meses';
  }

  @override
  String get resolutionDay => 'Día';

  @override
  String get resolutionWeek => 'Semana';

  @override
  String get resolutionMonth => 'Mes';

  @override
  String dateRange(Object end, Object start) {
    return '$start – $end';
  }

  @override
  String get metricGross => 'Ingresos brutos';

  @override
  String get metricNet => 'Neto (modelo)';

  @override
  String get metricNewCustomers => 'Clientes nuevos';

  @override
  String get metricActiveCustomers => 'Clientes activos';

  @override
  String get metricMrr => 'Ingresos recurrentes mensuales (MRR)';

  @override
  String get metricArr => 'Ingresos recurrentes anuales (ARR)';

  @override
  String get metricSubscriptions => 'Suscripciones de pago activas';

  @override
  String get metricChurn => 'Tasa de cancelación';

  @override
  String get metricArpu => 'Ingresos por usuario';

  @override
  String get descGross =>
      'Ingresos por suscripciones y compras tras reembolsos, en la moneda del informe, según RevenueCat.';

  @override
  String get descNet =>
      'Estimación: bruto ÷ (1 + IVA) × (1 − comisión de la tienda) con tus porcentajes guardados. No es un pago ni asesoramiento fiscal.';

  @override
  String get descNewCustomers =>
      'Clientes de RevenueCat registrados por primera vez, por fecha de cohorte. No son instalaciones ni solo usuarios de pago.';

  @override
  String get descActiveCustomers =>
      'Clientes únicos con actividad del SDK de RevenueCat por día, independientemente de las compras. Solo los últimos 28 días completos están disponibles de forma fiable.';

  @override
  String get descMrr =>
      'Ingresos recurrentes por suscripciones al final de cada periodo, normalizados a un mes: una suscripción anual cuenta como una doceava parte. No incluye compras únicas. Bruto, antes de descontar el IVA y la comisión de la tienda. Valor de saldo: nunca se suma entre periodos.';

  @override
  String get descArr =>
      'MRR × 12: extrapola a un año los ingresos recurrentes mensuales actuales. Es una extrapolación, no un pronóstico. Bruto, antes de descontar el IVA y la comisión de la tienda. Valor de saldo: nunca se suma entre periodos.';

  @override
  String get descSubscriptions =>
      'Suscripciones de pago activas al final de cada periodo. Valor de saldo; las suscripciones canceladas siguen activas hasta que termina el acceso.';

  @override
  String get descChurn =>
      'Pérdida neta de suscripciones de pago ÷ suscripciones activas al inicio del periodo × 100. Tasa nativa de RevenueCat por día, semana o mes: nunca una media de tasas diarias.';

  @override
  String get descArpu =>
      'ARPU a 30 días por cohorte de clientes nuevos: ingresos de los días 0–30 por cliente nuevo. Se excluyen las cohortes no maduras.';

  @override
  String get metricAdRevenue => 'Ingresos publicitarios';

  @override
  String get metricEcpm => 'eCPM';

  @override
  String get metricImpressions => 'Impresiones';

  @override
  String get metricRequests => 'Solicitudes de anuncios';

  @override
  String get metricMatchRate => 'Porcentaje de coincidencias';

  @override
  String get metricShowRate => 'Porcentaje de visualización';

  @override
  String get metricCtr => 'CTR';

  @override
  String get metricAndroidRevenue => 'Ingresos Android';

  @override
  String get metricIosRevenue => 'Ingresos iOS';

  @override
  String get descAdRevenue =>
      'Ganancias estimadas de AdMob de las apps seleccionadas. Sin deducción de comisiones ni de IVA.';

  @override
  String get descEcpm =>
      'Ganancias por cada 1000 impresiones, calculadas a partir de los totales del periodo (ponderadas por impresiones).';

  @override
  String get descImpressions => 'Impresiones de anuncios realmente servidas.';

  @override
  String get descRequests => 'Número de solicitudes de anuncios.';

  @override
  String get descMatchRate =>
      'Solicitudes atendidas ÷ solicitudes de anuncios × 100, calculado a partir de los totales: nunca una media de porcentajes.';

  @override
  String get descShowRate => 'Impresiones ÷ solicitudes atendidas × 100.';

  @override
  String get descCtr => 'Clics ÷ impresiones × 100.';

  @override
  String get descAndroidRevenue => 'Ganancias estimadas de AdMob de las apps Android seleccionadas.';

  @override
  String get descIosRevenue => 'Ganancias estimadas de AdMob de las apps iOS seleccionadas.';

  @override
  String get metricInfo => 'Acerca de esta métrica';

  @override
  String get window28 => 'Ventana de 28 días';

  @override
  String excludedPoints(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count periodos incompletos excluidos',
      one: '1 periodo incompleto excluido',
    );
    return '$_temp0';
  }

  @override
  String get chartError => 'No se pudo cargar el gráfico.';

  @override
  String chartSemantics(Object end, Object last, Object max, Object metric, Object min, Object start) {
    return '$metric, del $start al $end. Mínimo $min, máximo $max, último $last.';
  }

  @override
  String get exportCsv => 'Exportar CSV';

  @override
  String netModelLabel(Object fee, Object vat) {
    return 'Modelo · IVA $vat % · comisión $fee %';
  }

  @override
  String get netModelDisclaimer => 'Estimación: no es un pago ni asesoramiento fiscal.';

  @override
  String appsIncluded(Object selected, Object total) {
    return '$selected de $total apps';
  }

  @override
  String get admobDelay => 'Los datos de AdMob llegan con unas horas de retraso; los últimos días son provisionales.';

  @override
  String admobTimezone(Object tz) {
    return 'Días del informe en $tz';
  }

  @override
  String backfillProgress(Object percent) {
    return 'Cargando historial … $percent %';
  }

  @override
  String lastCompleteDay(Object date) {
    return 'Último día completo: $date';
  }

  @override
  String currencyMismatch(Object currency) {
    return 'AdMob entregó importes en $currency en lugar de la moneda del informe.';
  }

  @override
  String get newAppsHint => 'Las apps nuevas de tu cuenta de AdMob aún no están incluidas.';

  @override
  String historyUnavailable(Object date) {
    return 'No hay datos disponibles antes del $date';
  }

  @override
  String get mixedBasisHint =>
      'Total = ingresos por suscripciones contabilizados + ingresos publicitarios estimados. Base mixta, no es un pago.';

  @override
  String tzHint(Object tz) {
    return 'Días de AdMob en $tz, días de RevenueCat en UTC';
  }

  @override
  String currencyDiffers(Object adCurrency, Object rcCurrency) {
    return 'Los importes de AdMob están en $adCurrency y las suscripciones en $rcCurrency: no se calcula un total.';
  }

  @override
  String get basisGross => 'Bruto';

  @override
  String get basisNet => 'Modelo neto';

  @override
  String get firstLoad => 'Cargando tus datos por primera vez …';

  @override
  String txCoverageComplete(Object time) {
    return 'Totalmente comprobado · $time';
  }

  @override
  String get txCoveragePartial => 'Historial aún no comprobado por completo – se completa en segundo plano';

  @override
  String txScanProgress(Object count) {
    return 'Completando el historial en segundo plano · $count clientes comprobados';
  }

  @override
  String txScanProgressPayers(Object count) {
    return 'Completando el historial en segundo plano · $count clientes de pago comprobados';
  }

  @override
  String txPayersProgress(Object done, Object total) {
    return 'Actualizando clientes de pago · $done de $total';
  }

  @override
  String get txTodayProgress => 'Cargando las compras de hoy';

  @override
  String get syncRunning => 'Sincronizando …';

  @override
  String get filterToday => 'Hoy';

  @override
  String get filter7 => '7 días';

  @override
  String get filter30 => '30 días';

  @override
  String get filterAllStores => 'Todas las tiendas';

  @override
  String get filterAllTypes => 'Todos los tipos';

  @override
  String get filterAllCountries => 'Todos los países';

  @override
  String get searchHint => 'Producto, cliente o ID de transacción';

  @override
  String dayHeader(int count, String sum) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count pagos', one: '1 pago');
    return '$_temp0 · $sum';
  }

  @override
  String totalHeader(int count, String sum) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count pagos', one: '1 pago');
    return '$_temp0 en total · $sum';
  }

  @override
  String otherCurrencyPlus(Object amount) {
    return '+ $amount';
  }

  @override
  String get noTransactions => 'No hay transacciones para este filtro';

  @override
  String get loadMore => 'Cargar más';

  @override
  String get eventRenewal => 'Renovación';

  @override
  String get eventInitial => 'Primera compra';

  @override
  String get eventOneTime => 'Compra única';

  @override
  String get eventChange => 'Cambio de producto';

  @override
  String get eventRefund => 'Reembolso';

  @override
  String get eventUnknown => 'Desconocido';

  @override
  String get statusPaid => 'Pagado';

  @override
  String get statusRefunded => 'Reembolsado';

  @override
  String get statusUnknown => 'Estado desconocido';

  @override
  String get storeApple => 'App Store';

  @override
  String get storeGoogle => 'Google Play';

  @override
  String get storeOther => 'Otra tienda';

  @override
  String get txDetailTitle => 'Transacción';

  @override
  String get txIdentifiers => 'Identificadores';

  @override
  String get txId => 'ID de transacción';

  @override
  String get txCustomer => 'Cliente (seudonimizado)';

  @override
  String get txProduct => 'Producto';

  @override
  String get txSubscription => 'ID de suscripción';

  @override
  String get txPurchasedAt => 'Comprado';

  @override
  String get txExpiresAt => 'Caduca';

  @override
  String get txCountry => 'País';

  @override
  String get txComponents => 'Importes del proveedor (moneda original)';

  @override
  String get txGross => 'Bruto';

  @override
  String get txTax => 'Impuestos';

  @override
  String get txCommission => 'Comisión';

  @override
  String get txProceeds => 'Ingresos netos';

  @override
  String get txNetModel => 'Modelo neto';

  @override
  String get txNetModelUnavailable => 'Solo para importes en la moneda del informe';

  @override
  String get txSubscriptionState => 'Suscripción (estado actual)';

  @override
  String get txSubStatus => 'Estado';

  @override
  String get txAutoRenew => 'Renovación automática';

  @override
  String get txAccess => 'Concede acceso';

  @override
  String get yes => 'Sí';

  @override
  String get no => 'No';

  @override
  String txIndexAsOf(Object time) {
    return 'Índice a $time';
  }

  @override
  String get settingsAbout => 'Información';

  @override
  String get rcConnectTitle => 'Conectar RevenueCat';

  @override
  String get rcKeyLabel => 'Clave API secreta (v2)';

  @override
  String get rcGuide =>
      'En RevenueCat abre Project settings → API keys y crea una nueva clave secreta (API v2) con acceso de solo lectura a Charts & metrics, Customer information, Audiences y Project configuration. La clave se guarda solo en el almacenamiento seguro de tu dispositivo y solo se envía a api.revenuecat.com. Una clave pertenece a un solo proyecto: crea una clave propia para cada proyecto adicional.';

  @override
  String get rcKeyEmpty => 'Introduce una clave.';

  @override
  String get rcKeyPublic => 'Esta es una clave pública del SDK. RevenueWatch necesita una clave API secreta (v2).';

  @override
  String get rcKeyFormat => 'Esto no parece una clave API secreta (v2).';

  @override
  String get rcKeyInvalid => 'Clave no válida o sin permiso';

  @override
  String get rcNoProjects => 'Esta clave no tiene acceso a ningún proyecto.';

  @override
  String get rcChooseProject => 'Elegir proyecto';

  @override
  String get rcAudienceHint =>
      'A esta clave le falta el acceso de lectura a Audiences. Las transacciones se completan igualmente, pero mucho más rápido con acceso de lectura a Audiences.';

  @override
  String get txAudienceHint =>
      'Con acceso de lectura a Audiences en la clave de RevenueCat, el historial se completaría mucho más rápido.';

  @override
  String get rcCheck => 'Comprobar clave';

  @override
  String get rcDisconnect => 'Desconectar RevenueCat';

  @override
  String get rcDisconnectBody =>
      'Se eliminarán las claves de todos los proyectos. ¿Conservar los datos de RevenueCat en caché y el índice de transacciones de todos los proyectos como datos históricos?';

  @override
  String get disconnectKeep => 'Conservar datos';

  @override
  String get disconnectDelete => 'Eliminar datos';

  @override
  String get historicalBadge => 'Desconectado – datos históricos';

  @override
  String get rcReauth => 'Clave no válida – vuelve a conectar';

  @override
  String get reconnect => 'Volver a conectar';

  @override
  String get project => 'Proyecto';

  @override
  String get apiKey => 'Clave API';

  @override
  String get reportCurrency => 'Moneda del informe';

  @override
  String get admobConnectTitle => 'Conectar AdMob';

  @override
  String get admobConnectBody =>
      'Inicia sesión con Google y permite el acceso de solo lectura a los informes de AdMob. No se introduce ninguna contraseña en RevenueWatch.';

  @override
  String get admobScopeDenied => 'Se necesita acceso a los informes de AdMob para mostrar tus ingresos publicitarios.';

  @override
  String get admobNoAccount => 'No se encontró ninguna cuenta de AdMob para esta cuenta de Google';

  @override
  String admobConfirm(Object currency, Object id, Object tz) {
    return 'Editor $id · $currency · $tz';
  }

  @override
  String get admobChooseApps => 'Apps que incluir';

  @override
  String get admobMinOneApp => 'Selecciona al menos una app';

  @override
  String get admobPermissionMissing => 'Falta el permiso';

  @override
  String get admobReauth => 'Acceso a AdMob caducado – vuelve a conectar';

  @override
  String admobAccountSwitch(Object id) {
    return 'Esta cuenta de Google pertenece a otra cuenta de AdMob ($id). ¿Sustituir los datos de AdMob existentes?';
  }

  @override
  String get admobReplace => 'Sustituir datos';

  @override
  String get admobLocalDisconnect => 'Desconectado localmente – revocación en Google no confirmada';

  @override
  String get googlePermissions => 'Abrir permisos de la cuenta de Google';

  @override
  String get admobDisconnect => 'Desconectar AdMob';

  @override
  String get admobDisconnectBody =>
      'Se revocará el acceso en Google. ¿Conservar los datos de AdMob en caché como datos históricos?';

  @override
  String get publisherId => 'ID de editor';

  @override
  String get currency => 'Moneda';

  @override
  String get timezone => 'Zona horaria';

  @override
  String get lastFetch => 'Última consulta';

  @override
  String lastError(Object kind, Object time) {
    return 'Último error: $kind, $time';
  }

  @override
  String get statusConnected => 'Conectado';

  @override
  String get statusNotConnected => 'No conectado';

  @override
  String get errAuth => 'Autorización';

  @override
  String get errForbidden => 'Permiso';

  @override
  String get errRateLimit => 'Demasiadas solicitudes por ahora';

  @override
  String get errNetwork => 'Red';

  @override
  String get errServer => 'Servidor';

  @override
  String get errInvalid => 'Respuesta no válida';

  @override
  String get errUnknown => 'Desconocido';

  @override
  String get netModelTitle => 'Modelo neto';

  @override
  String get vatLabel => 'IVA (%)';

  @override
  String get feeLabel => 'Comisión de la tienda (%)';

  @override
  String get invalidPercent => 'Introduce un valor entre 0 y 100';

  @override
  String get language => 'Idioma';

  @override
  String get systemLanguage => 'Idioma del sistema';

  @override
  String get backgroundRefresh => 'Actualización en segundo plano';

  @override
  String get appLock => 'Bloqueo de la app';

  @override
  String get privacyPolicy => 'Política de privacidad';

  @override
  String get terms => 'Condiciones de uso';

  @override
  String get deleteAll => 'Eliminar todos los datos locales';

  @override
  String get deleteAllBody =>
      'Elimina los datos en caché, el índice de transacciones, los estados de sincronización y todas las claves de acceso. Premium sigue activo.';

  @override
  String get demoStart => 'Ver demo';

  @override
  String get demoEnd => 'Conectar datos reales';

  @override
  String get demoActive => 'El modo demo está activo';

  @override
  String get premium => 'Premium';

  @override
  String get removeAds => 'Quitar anuncios';

  @override
  String get rateApp => 'Valorar la app';

  @override
  String get sendFeedback => 'Enviar comentarios';

  @override
  String get adPrivacyOptions => 'Opciones de privacidad de anuncios';

  @override
  String get welcomeTitle => 'Todos los ingresos de tus apps de un vistazo';

  @override
  String get welcomeBody =>
      'Suscripciones de RevenueCat e ingresos publicitarios de AdMob: combinados, de solo lectura y disponibles sin conexión.';

  @override
  String get noBackend => 'Sin servidor propio: tus datos se quedan en tu dispositivo.';

  @override
  String get onboardingRcBody => 'Conecta tu proyecto de RevenueCat con una clave secreta de solo lectura.';

  @override
  String get onboardingAdBody => 'Conecta tu cuenta de AdMob con el inicio de sesión de Google.';

  @override
  String get onboardingNeedOne => 'Conecta al menos una fuente o mira la demo.';

  @override
  String get premiumTitle => 'RevenueWatch Premium';

  @override
  String get premiumBody =>
      'Compra única, válida para siempre. Elimina todos los anuncios y apoya el desarrollo. Todas las funciones siguen siendo gratuitas.';

  @override
  String buy(Object price) {
    return 'Comprar por $price';
  }

  @override
  String get restorePurchases => 'Restaurar compras';

  @override
  String get purchasePending => 'Compra pendiente';

  @override
  String get purchaseThanks => '¡Gracias! Premium está activo.';

  @override
  String get nothingToRestore => 'No se encontró ninguna compra';

  @override
  String get purchaseError => 'No se pudo completar la compra. Inténtalo de nuevo más tarde.';

  @override
  String get premiumActive => 'Premium activo: ¡gracias!';

  @override
  String get priceUnavailable => 'Precio no disponible en este momento';

  @override
  String get lockedTitle => 'RevenueWatch está bloqueado';

  @override
  String get unlock => 'Desbloquear';

  @override
  String get unlockReason => 'Desbloquea para ver tus ingresos';

  @override
  String get feedbackSubject => 'Comentarios sobre RevenueWatch';

  @override
  String get networkError => 'No hay conexión con el servidor. Inténtalo de nuevo.';

  @override
  String get showKey => 'Mostrar clave';

  @override
  String get hideKey => 'Ocultar clave';

  @override
  String get paste => 'Pegar';

  @override
  String rcConnectedTo(String project) {
    return 'Conectado a $project';
  }

  @override
  String get confirm => 'Confirmar';

  @override
  String get admobSignIn => 'Iniciar sesión con Google';

  @override
  String get admobChooseAccount => 'Cuenta de AdMob';

  @override
  String get admobNoApps => 'Todavía no hay apps en esta cuenta de AdMob.';

  @override
  String get admobAuthFailed => 'Error al iniciar sesión con Google. Inténtalo de nuevo.';

  @override
  String get admobFirstReport => 'Cargando el primer informe …';

  @override
  String get admobPermissionMissingBody =>
      'El inicio de sesión con Google funcionó, pero AdMob denegó el acceso a los informes. Comprueba que esta cuenta de Google tiene acceso a la cuenta de AdMob.';

  @override
  String get admobSettingsTitle => 'AdMob';

  @override
  String get rcSettingsTitle => 'RevenueCat';

  @override
  String get includedApps => 'Apps incluidas';

  @override
  String get lastCompleteDayLabel => 'Último día completo';

  @override
  String get newBadge => 'Nueva';

  @override
  String get disconnected => 'Desconectado';

  @override
  String get googleNotConfigured =>
      'El inicio de sesión con Google no está configurado en esta versión (falta el ID de cliente).';

  @override
  String get saved => 'Guardado';

  @override
  String get filterCurrentMonth => 'Este mes';

  @override
  String get txNotFound => 'Esta transacción ya no está en el índice.';

  @override
  String get txStore => 'Tienda';

  @override
  String get txType => 'Tipo de evento';

  @override
  String get txPaymentStatus => 'Estado del pago';

  @override
  String get txAmount => 'Importe';

  @override
  String get txReportAmount => 'Importe en la moneda del informe';

  @override
  String get appearance => 'Apariencia';

  @override
  String get appearanceSystem => 'Sistema';

  @override
  String get appearanceLight => 'Claro';

  @override
  String get appearanceDark => 'Oscuro';

  @override
  String deltaUp(String value) {
    return 'Subida de $value';
  }

  @override
  String deltaDown(String value) {
    return 'Bajada de $value';
  }

  @override
  String deltaFlat(String value) {
    return 'Sin cambios ($value)';
  }

  @override
  String get deltaNoBase => 'Sin valor de comparación';

  @override
  String splitSemantics(String rc, String ad) {
    return 'RevenueCat $rc, AdMob $ad';
  }

  @override
  String get comparisonUnavailable => 'Comparación no disponible';

  @override
  String get periodDays7 => 'Últimos 7 días';

  @override
  String get tabOverview => 'Resumen';

  @override
  String metaUpdated(String time) {
    return 'Actualizado $time';
  }

  @override
  String metaStale(String time) {
    return 'Desactualizado · a las $time';
  }

  @override
  String metaOffline(String time) {
    return 'Sin conexión · a las $time';
  }

  @override
  String get metaUpdating => 'Actualizando …';

  @override
  String get cardToday => 'Hoy';

  @override
  String get cardYesterday => 'Ayer';

  @override
  String get cardThisMonth => 'Este mes';

  @override
  String get cardThisYear => 'Este año';

  @override
  String get cardLastYear => 'Año pasado';

  @override
  String get cmpSameWeekday => 'vs. mismo día sem. pasada';

  @override
  String get cmpPrev7 => 'vs. 7 días anteriores';

  @override
  String get cmpPrevMonthSame => 'vs. mismo periodo mes anterior';

  @override
  String get cmpPrevMonth => 'vs. mes anterior';

  @override
  String get cmpPrevYearSame => 'vs. mismo periodo año anterior';

  @override
  String get cmpPrevYear => 'vs. año anterior';

  @override
  String get sectionPeriods => 'Periodos';

  @override
  String todayAsOf(String time) {
    return 'A las $time';
  }

  @override
  String otherCurrencyPurchases(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+ $count compras en otras monedas',
      one: '+ 1 compra en otra moneda',
    );
    return '$_temp0';
  }

  @override
  String get overviewInfoTitle => 'Sobre estas cifras';

  @override
  String todayTzShort(String tz) {
    return 'Día de AdMob en $tz';
  }

  @override
  String get kpiCurrent => 'Actual';

  @override
  String get kpiCurrentGross => 'Actual · bruto';

  @override
  String kpiDataUntil(String date) {
    return 'Datos hasta el $date';
  }

  @override
  String get windowLast28 => 'Últimos 28 días';

  @override
  String get windowArpu30 => 'ARPU 30 días';

  @override
  String get kpiLoadError => 'No se pudo cargar';

  @override
  String get legendPeriod => 'Periodo';

  @override
  String get previousPeriod => 'Periodo anterior';

  @override
  String get statSum => 'Suma';

  @override
  String statAverage(String unit) {
    return 'Media por $unit';
  }

  @override
  String get statMax => 'Máximo';

  @override
  String get statMin => 'Mínimo';

  @override
  String get statLast => 'Último valor';

  @override
  String get basisLabel => 'Base';

  @override
  String get filterLabel => 'Filtro';

  @override
  String get compareLabel => 'Comparación';

  @override
  String get filterAllProducts => 'Todos los productos';

  @override
  String filterChipValue(String name, String value) {
    return '$name: $value';
  }

  @override
  String relMinutes(int n) {
    return 'hace $n min';
  }

  @override
  String relHours(int n) {
    return 'hace $n h';
  }

  @override
  String relDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'hace $n días', one: 'hace 1 día');
    return '$_temp0';
  }

  @override
  String get txFilterStatus => 'Estado';

  @override
  String get filterAllStatuses => 'Todos los estados';

  @override
  String txRowSemantics(
    String product,
    String amount,
    String status,
    String type,
    String store,
    String country,
    String time,
  ) {
    return '$product, $amount, $status, $type, $store, país $country, $time';
  }

  @override
  String get tabAnalysis => 'Análisis';

  @override
  String adTodayProvisional(String tz) {
    return 'Provisional · hora de la cuenta $tz';
  }

  @override
  String get metricClicks => 'Clics';

  @override
  String get metricMatched => 'Solicitudes coincidentes';

  @override
  String get metricCpc => 'CPC';

  @override
  String get sectionByApp => 'Por app';

  @override
  String get filterApp => 'App';

  @override
  String get filterPlatform => 'Plataforma';

  @override
  String get filterAll => 'Todas';

  @override
  String appShareSemantics(String app, String amount, String share) {
    return '$app: $amount, $share de los ingresos';
  }

  @override
  String get settingsDataSources => 'Fuentes de datos';

  @override
  String get settingsPresentation => 'Visualización';

  @override
  String get settingsSecurity => 'Seguridad';

  @override
  String get settingsData => 'Datos';

  @override
  String get customersOpen => 'Clientes';

  @override
  String get customersTitle => 'Clientes';

  @override
  String get customerStateActive => 'Activo';

  @override
  String get customerStateCancelled => 'Cancelado – aún activo';

  @override
  String get customerStateBillingIssue => 'Problema de pago';

  @override
  String get customerStatePaused => 'En pausa';

  @override
  String get customerStateExpired => 'Vencido';

  @override
  String get customerStateOneTime => 'Solo compra única';

  @override
  String get customerTrial => 'Prueba';

  @override
  String get customerWithAccess => 'con acceso';

  @override
  String get customerWithoutAccess => 'sin acceso';

  @override
  String get customerEndingSoon => 'Termina en 7 días';

  @override
  String get customerReasonVoluntary => 'voluntario';

  @override
  String get customerReasonBillingError => 'error de pago';

  @override
  String get customerReasonUnknown => 'motivo desconocido';

  @override
  String customerExpiredReason(String reason) {
    return 'Vencido – $reason';
  }

  @override
  String customerUntil(String date) {
    return 'hasta el $date';
  }

  @override
  String customersLoading(String done, String total) {
    return 'Cargando clientes: $done de $total';
  }

  @override
  String get customersLoadingHint => 'Las cifras aparecen cuando se hayan comprobado todos los clientes de pago.';

  @override
  String get customersEmpty => 'Ningún cliente coincide con estos filtros.';

  @override
  String get customerFilterState => 'Estado';

  @override
  String get customerFilterAllStates => 'Todos los estados';

  @override
  String get customerSort => 'Orden';

  @override
  String get customerSortRevenue => 'Ingresos';

  @override
  String get customerSortActiveTime => 'Tiempo activo';

  @override
  String get customerSortLastPurchase => 'Última compra';

  @override
  String get customerSortEndsAt => 'Próximo vencimiento';

  @override
  String get customerSearchHint => 'Buscar ID de cliente';

  @override
  String customersCount(String count) {
    return '$count clientes';
  }

  @override
  String customerFilterReason(String reason) {
    return 'Finalizado: $reason';
  }

  @override
  String customerFilterActive(String range) {
    return 'Tiempo activo: $range';
  }

  @override
  String get customerFilterClear => 'Quitar filtro';

  @override
  String customerDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count días', one: '1 día');
    return '$_temp0';
  }

  @override
  String customerMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count meses', one: '1 mes');
    return '$_temp0';
  }

  @override
  String get customersReasonsTitle => 'Por qué terminaron las suscripciones';

  @override
  String get customersActiveTitle => 'Tiempo activo de los clientes';

  @override
  String get customerBucketUnder1 => '< 1 mes';

  @override
  String get customerBucket1to3 => '1–3 meses';

  @override
  String get customerBucket3to12 => '3–12 meses';

  @override
  String get customerBucketOver12 => '> 12 meses';

  @override
  String get customerWindow30 => '30 días';

  @override
  String get customerWindow90 => '90 días';

  @override
  String get customerWindow12m => '12 meses';

  @override
  String get customerDetailTitle => 'Cliente';

  @override
  String get customerIdLabel => 'ID de cliente';

  @override
  String get customerCopyId => 'Copiar ID de cliente';

  @override
  String get customerIdCopied => 'ID de cliente copiado';

  @override
  String get customerStatus => 'Estado';

  @override
  String get customerActiveTime => 'Tiempo activo';

  @override
  String get customerRevenue => 'Ingresos';

  @override
  String get customerRenewals => 'Renovaciones';

  @override
  String get customerSince => 'Cliente desde';

  @override
  String get customerEndsAt => 'Termina';

  @override
  String get customerCancelledAt => 'Cancelado el';

  @override
  String get customerTimeline => 'Cronología';

  @override
  String get customerSectionSubscription => 'Suscripción';

  @override
  String get customerSectionUsage => 'Uso';

  @override
  String get customerLastOpened => 'Última apertura';

  @override
  String get customerLastSeenCountry => 'Visto por última vez en';

  @override
  String get customerStoreCountry => 'País (tienda)';

  @override
  String get customerAppVersion => 'Versión de la app';

  @override
  String get customerUsageAsOf => 'Actualizado';

  @override
  String get customerUsageLoading => 'Cargando';

  @override
  String get customerUsageFailed => 'No se pudieron cargar los datos de uso';

  @override
  String timelineApp(String version) {
    return 'App $version';
  }

  @override
  String customerTimelinePaymentSemantics(String date, String event, String product, String amount) {
    return '$date: $event, $product, $amount';
  }

  @override
  String timelineStarted(String product) {
    return '$product iniciado';
  }

  @override
  String timelineEnded(String product) {
    return '$product finalizado';
  }

  @override
  String timelineCancelled(String reason) {
    return 'Cancelado ($reason)';
  }

  @override
  String get timelineUncancelled => 'Cancelación revertida';

  @override
  String timelineExpired(String reason) {
    return 'Vencido ($reason)';
  }

  @override
  String get timelineBillingIssue => 'Problema de pago';

  @override
  String timelineProductChange(String from, String to) {
    return 'Cambio de $from a $to';
  }

  @override
  String get timelinePaused => 'Pausado';

  @override
  String get customerOpenDashboard => 'Abrir en RevenueCat';

  @override
  String get customerDashboardDemo => 'No disponible en modo demo';

  @override
  String get customerDashboardFailed => 'No se pudo abrir el navegador';

  @override
  String get txShowCustomer => 'Ver cliente';

  @override
  String customerRowSemantics(String id, String state, String product, String store, String time, String revenue) {
    return '$id, $state, $product, $store, activo durante $time, ingresos $revenue';
  }

  @override
  String customerTileSemantics(String label, String count) {
    return '$label: $count clientes';
  }

  @override
  String customerTimelineSemantics(String date, String event) {
    return '$date: $event';
  }

  @override
  String get rcAddProject => 'Añadir proyecto';

  @override
  String get rcAddAnotherProject => 'Añadir otro proyecto';

  @override
  String get rcReplaceKey => 'Sustituir clave';

  @override
  String get rcEnterKey => 'Introducir clave';

  @override
  String get rcKeyDeveloper =>
      'Esta es una clave de desarrollador. RevenueWatch necesita una clave API secreta (v2) por proyecto.';

  @override
  String get rcKeyOtherProject => 'Esta clave pertenece a otro proyecto. No se ha guardado nada.';

  @override
  String get rcRemoveProject => 'Quitar';

  @override
  String rcRemoveProjectTitle(String project) {
    return '¿Quitar $project?';
  }

  @override
  String get rcRemoveProjectBody =>
      'La clave, el icono, las métricas, las transacciones y los clientes de este proyecto se eliminarán de este dispositivo. Los demás proyectos no cambian.';

  @override
  String rcProjectCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count proyectos', one: '1 proyecto');
    return '$_temp0';
  }

  @override
  String get filterAllProjects => 'Todos los proyectos';

  @override
  String get perProject => 'por proyecto';

  @override
  String withoutProjects(String projects) {
    return 'sin el proyecto $projects';
  }

  @override
  String staleProjects(String projects) {
    return 'Desactualizado: $projects';
  }

  @override
  String txProjectsPending(String projects) {
    return 'Aún en revisión: $projects';
  }

  @override
  String get filterNeedsProject => 'Tienda, país y producto solo se pueden filtrar para un único proyecto.';

  @override
  String approxValue(String value) {
    return 'aprox. $value';
  }

  @override
  String get deltaUnchanged => 'sin cambios';

  @override
  String get cmpSameTime => 'vs. semana pasada, misma hora';

  @override
  String deltaApproxSemantics(String change, String comparison) {
    return '$change, aproximado, $comparison';
  }

  @override
  String get todayApproxHint =>
      'La comparación de hoy es una aproximación: se refiere al mismo día de la semana pasada hasta la hora del valor mostrado.';

  @override
  String get todayApproxAdHint =>
      'El valor de comparación de AdMob se calcula de forma proporcional a la hora, porque AdMob no ofrece valores por hora.';

  @override
  String get overviewBasis => 'Ingresos en el resumen';

  @override
  String overviewBasisInfo(String basis) {
    return 'Parte de RevenueCat: $basis';
  }

  @override
  String lastWeekUntil(String time) {
    return 'Semana pasada hasta las $time';
  }

  @override
  String get lastWeekFullDay => 'Semana pasada, día completo';

  @override
  String get comparisonValue => 'Valor de comparación';

  @override
  String get sectionFromIndex => 'Según el índice de transacciones';

  @override
  String get indexIncompleteHint => 'incompleto: el historial de transacciones aún no se ha comprobado por completo';

  @override
  String get countNewPurchases => 'Compras nuevas';

  @override
  String get countRenewals => 'Renovaciones';

  @override
  String get countOneTime => 'Compras únicas';

  @override
  String get countOther => 'Otras compras';

  @override
  String get countRefunded => 'Reembolsadas';

  @override
  String get sectionTopProducts => 'Productos con más ingresos';

  @override
  String get sectionByProject => 'Por proyecto';

  @override
  String get sectionLatestPurchases => 'Últimas compras de hoy';

  @override
  String get noPurchasesToday => 'Aún no hay compras hoy';
}
