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
  String get tabCombined => 'Total';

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
  String offlineAsOf(Object time) {
    return 'Sin conexión – estado: $time';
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
  String get noDataAvailable => 'No hay datos disponibles';

  @override
  String get periodLabel => 'Periodo';

  @override
  String get metricLabel => 'Métrica';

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
  String get metricMrr => 'MRR';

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
      'Ingresos recurrentes mensuales al final de cada periodo. Valor de saldo: nunca se suma entre periodos.';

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
  String chartPoint(Object date, Object value) {
    return '$date: $value';
  }

  @override
  String get exportCsv => 'Exportar CSV';

  @override
  String get tileGross => 'Ingresos brutos';

  @override
  String get tileNet => 'Neto (modelo)';

  @override
  String get tileMrr => 'MRR actual';

  @override
  String get tileSubscriptions => 'Suscripciones activas';

  @override
  String get tileActiveCustomers => 'Clientes activos (28 días)';

  @override
  String get tileAdRevenue => 'Ingresos publicitarios';

  @override
  String get tileEcpm => 'eCPM';

  @override
  String get tileImpressions => 'Impresiones';

  @override
  String tilePlatformSplit(Object android, Object ios) {
    return 'Android $android · iOS $ios';
  }

  @override
  String get tileTotal => 'Ingresos totales';

  @override
  String get tileSubscriptionShare => 'Suscripciones';

  @override
  String get tileAdShare => 'Publicidad';

  @override
  String get tileAdSharePercent => 'Cuota publicitaria';

  @override
  String get tileChange => 'vs. periodo anterior';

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
  String get connectAdMobHint => 'Conecta AdMob para incluir los ingresos publicitarios';

  @override
  String get connectRcHint => 'Conecta RevenueCat para incluir los ingresos por suscripciones';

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
  String get seriesSubscriptions => 'Suscripciones';

  @override
  String get seriesAds => 'Publicidad';

  @override
  String txCoverageComplete(Object time) {
    return 'Totalmente comprobado · $time';
  }

  @override
  String get txCoveragePartial => 'Posiblemente incompleto: se recomienda una sincronización completa';

  @override
  String txLastQuick(Object time) {
    return 'Última sincronización rápida: $time';
  }

  @override
  String get quickSync => 'Sincronización rápida';

  @override
  String get fullSync => 'Sincronización completa';

  @override
  String get fullSyncResume => 'Reanudar sincronización completa';

  @override
  String get fullSyncResumeHint => 'Se interrumpió una sincronización completa.';

  @override
  String syncProgress(Object done, Object total) {
    return '$done de $total clientes comprobados';
  }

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
  String get txEvent => 'Evento';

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
  String get settingsConnections => 'Conexiones';

  @override
  String get settingsDisplay => 'Visualización y cálculo';

  @override
  String get settingsPrivacy => 'Privacidad y seguridad';

  @override
  String get settingsAbout => 'Información';

  @override
  String get rcConnectTitle => 'Conectar RevenueCat';

  @override
  String get rcKeyLabel => 'Clave API secreta (v2)';

  @override
  String get rcGuide =>
      'En RevenueCat abre Project settings → API keys y crea una nueva clave secreta (API v2) con acceso de solo lectura a Charts & metrics, Customer information y Project configuration. La clave se guarda solo en el almacenamiento seguro de tu dispositivo y solo se envía a api.revenuecat.com.';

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
  String get rcProjectSwitchWarn => 'Cambiar a otro proyecto elimina todos los datos del proyecto anterior.';

  @override
  String get rcCheck => 'Comprobar clave';

  @override
  String get rcDisconnect => 'Desconectar RevenueCat';

  @override
  String get rcDisconnectBody =>
      'Se eliminará la clave. ¿Conservar los datos de RevenueCat en caché y el índice de transacciones como datos históricos?';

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
  String get reportCurrencyHint =>
      'Las cifras de RevenueCat se solicitan en esta moneda. Cambiarla las vuelve a cargar.';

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
  String get backgroundRefreshDesc => 'Aproximadamente cada hora, cuando el sistema lo permita';

  @override
  String get appLock => 'Bloqueo de la app';

  @override
  String get appLockDesc => 'Pedir Face ID, huella dactilar o código del dispositivo';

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
  String get syncStatus => 'Estado de sincronización';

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
  String get csvDemoNote => 'DEMO – datos sintéticos';

  @override
  String get unitPercent => 'Porcentaje';

  @override
  String get unitCount => 'Cantidad';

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
  String get statusLabel => 'Estado';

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
}
