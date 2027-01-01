// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'RevenueWatch';

  @override
  String get tabRevenueCat => 'RevenueCat';

  @override
  String get tabAdMob => 'AdMob';

  @override
  String get tabTransactions => 'Transações';

  @override
  String get tabSettings => 'Ajustes';

  @override
  String get demoBadge => 'DEMO';

  @override
  String get demoBanner => 'Modo demo – dados sintéticos';

  @override
  String notConnectedTitle(Object source) {
    return '$source não conectado';
  }

  @override
  String notConnectedBody(Object source) {
    return 'Conecte $source para ver seus números aqui.';
  }

  @override
  String get connect => 'Conectar';

  @override
  String get retry => 'Tentar novamente';

  @override
  String get cancel => 'Cancelar';

  @override
  String get save => 'Salvar';

  @override
  String get delete => 'Excluir';

  @override
  String get close => 'Fechar';

  @override
  String get next => 'Próximo';

  @override
  String get skip => 'Pular';

  @override
  String get done => 'Concluído';

  @override
  String asOf(Object time) {
    return 'Atualizado em $time';
  }

  @override
  String get staleHint => 'Falha na atualização – exibindo os últimos dados salvos';

  @override
  String get never => 'nunca';

  @override
  String get loading => 'Carregando …';

  @override
  String get notAvailable => 'indisponível';

  @override
  String get unknownValue => 'desconhecido';

  @override
  String get provisional => 'provisório';

  @override
  String get incomplete => 'incompleto';

  @override
  String get noData => 'Sem dados para este período';

  @override
  String get periodLabel => 'Período';

  @override
  String get resolutionLabel => 'Resolução';

  @override
  String get periodCurrentMonth => 'Este mês até ontem';

  @override
  String get periodLastMonth => 'Mês passado';

  @override
  String get periodDays30 => 'Últimos 30 dias';

  @override
  String get periodDays90 => 'Últimos 90 dias';

  @override
  String periodMonths(int count) {
    return 'Últimos $count meses';
  }

  @override
  String get resolutionDay => 'Dia';

  @override
  String get resolutionWeek => 'Semana';

  @override
  String get resolutionMonth => 'Mês';

  @override
  String dateRange(Object end, Object start) {
    return '$start – $end';
  }

  @override
  String get metricGross => 'Receita bruta';

  @override
  String get metricNet => 'Líquido (modelo)';

  @override
  String get metricNewCustomers => 'Novos clientes';

  @override
  String get metricActiveCustomers => 'Clientes ativos';

  @override
  String get metricMrr => 'Receita recorrente mensal (MRR)';

  @override
  String get metricArr => 'Receita recorrente anual (ARR)';

  @override
  String get metricSubscriptions => 'Assinaturas pagas ativas';

  @override
  String get metricChurn => 'Taxa de churn';

  @override
  String get metricArpu => 'Receita por usuário';

  @override
  String get descGross =>
      'Receita de assinaturas e compras após reembolsos, na moeda do relatório, conforme informado pelo RevenueCat.';

  @override
  String get descNet =>
      'Estimativa: bruto ÷ (1 + imposto) × (1 − taxa da loja) com suas porcentagens salvas. Não é um repasse nem aconselhamento fiscal.';

  @override
  String get descNewCustomers =>
      'Clientes do RevenueCat registrados pela primeira vez, por data de coorte. Não são instalações nem apenas pagantes.';

  @override
  String get descActiveCustomers =>
      'Clientes únicos com atividade do SDK do RevenueCat por dia, independentemente de compras. Apenas os últimos 28 dias completos estão disponíveis de forma confiável.';

  @override
  String get descMrr =>
      'Receita recorrente de assinaturas no fim de cada período, normalizada para um mês: uma assinatura anual conta como um doze avos. Compras únicas não estão incluídas. Bruto, antes de descontar o imposto e a taxa da loja. Valor de estoque – nunca somado entre períodos.';

  @override
  String get descArr =>
      'MRR × 12: extrapola para um ano a receita recorrente mensal atual. É uma extrapolação, não uma previsão. Bruto, antes de descontar o imposto e a taxa da loja. Valor de estoque – nunca somado entre períodos.';

  @override
  String get descSubscriptions =>
      'Assinaturas pagas ativas no fim de cada período. Valor de estoque; assinaturas canceladas continuam ativas até o fim do acesso.';

  @override
  String get descChurn =>
      'Perda líquida de assinaturas pagas ÷ assinaturas ativas no início do período × 100. Taxa nativa do RevenueCat por dia, semana ou mês – nunca uma média de taxas diárias.';

  @override
  String get descArpu =>
      'ARPU de 30 dias por coorte de novos clientes: receita dos dias 0–30 por novo cliente. Coortes imaturas são excluídas.';

  @override
  String get metricAdRevenue => 'Receita de anúncios';

  @override
  String get metricEcpm => 'eCPM';

  @override
  String get metricImpressions => 'Impressões';

  @override
  String get metricRequests => 'Solicitações de anúncios';

  @override
  String get metricMatchRate => 'Taxa de correspondência';

  @override
  String get metricShowRate => 'Taxa de exibição';

  @override
  String get metricCtr => 'CTR';

  @override
  String get metricAndroidRevenue => 'Receita Android';

  @override
  String get metricIosRevenue => 'Receita iOS';

  @override
  String get descAdRevenue =>
      'Ganhos estimados do AdMob dos apps selecionados. Sem dedução de taxas da loja ou impostos.';

  @override
  String get descEcpm =>
      'Ganhos por 1.000 impressões, calculados a partir dos totais do período (ponderados pelas impressões).';

  @override
  String get descImpressions => 'Impressões de anúncios efetivamente exibidas.';

  @override
  String get descRequests => 'Número de solicitações de anúncios.';

  @override
  String get descMatchRate =>
      'Solicitações correspondidas ÷ solicitações de anúncios × 100, calculado a partir dos totais – nunca uma média de taxas.';

  @override
  String get descShowRate => 'Impressões ÷ solicitações correspondidas × 100.';

  @override
  String get descCtr => 'Cliques ÷ impressões × 100.';

  @override
  String get descAndroidRevenue => 'Ganhos estimados do AdMob dos apps Android selecionados.';

  @override
  String get descIosRevenue => 'Ganhos estimados do AdMob dos apps iOS selecionados.';

  @override
  String get metricInfo => 'Sobre esta métrica';

  @override
  String get window28 => 'Janela de 28 dias';

  @override
  String excludedPoints(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count períodos incompletos excluídos',
      one: '1 período incompleto excluído',
    );
    return '$_temp0';
  }

  @override
  String get chartError => 'Não foi possível carregar o gráfico.';

  @override
  String chartSemantics(Object end, Object last, Object max, Object metric, Object min, Object start) {
    return '$metric, de $start a $end. Mínimo $min, máximo $max, último $last.';
  }

  @override
  String get exportCsv => 'Exportar CSV';

  @override
  String netModelLabel(Object fee, Object vat) {
    return 'Modelo · imposto $vat % · taxa da loja $fee %';
  }

  @override
  String get netModelDisclaimer => 'Estimativa – não é um repasse nem aconselhamento fiscal.';

  @override
  String appsIncluded(Object selected, Object total) {
    return '$selected de $total apps';
  }

  @override
  String get admobDelay => 'Os dados do AdMob chegam com algumas horas de atraso; os dias recentes são provisórios.';

  @override
  String admobTimezone(Object tz) {
    return 'Dias do relatório em $tz';
  }

  @override
  String backfillProgress(Object percent) {
    return 'Carregando histórico … $percent %';
  }

  @override
  String lastCompleteDay(Object date) {
    return 'Último dia completo: $date';
  }

  @override
  String currencyMismatch(Object currency) {
    return 'O AdMob enviou valores em $currency em vez da moeda do relatório.';
  }

  @override
  String get newAppsHint => 'Novos apps da sua conta AdMob ainda não estão incluídos.';

  @override
  String historyUnavailable(Object date) {
    return 'Nenhum dado disponível antes de $date';
  }

  @override
  String get mixedBasisHint =>
      'Total = receita de assinaturas registrada + receita estimada de anúncios. Base mista, não é um repasse.';

  @override
  String tzHint(Object tz) {
    return 'Dias do AdMob em $tz, dias do RevenueCat em UTC';
  }

  @override
  String currencyDiffers(Object adCurrency, Object rcCurrency) {
    return 'Os valores do AdMob estão em $adCurrency e as assinaturas em $rcCurrency – nenhum total é calculado.';
  }

  @override
  String get basisGross => 'Bruto';

  @override
  String get basisNet => 'Modelo líquido';

  @override
  String get firstLoad => 'Carregando seus dados pela primeira vez …';

  @override
  String txCoverageComplete(Object time) {
    return 'Totalmente verificado · $time';
  }

  @override
  String get txCoveragePartial => 'Histórico ainda não totalmente verificado – sendo completado em segundo plano';

  @override
  String txScanProgress(Object count) {
    return 'Completando o histórico em segundo plano · $count clientes verificados';
  }

  @override
  String txScanProgressPayers(Object count) {
    return 'Completando o histórico em segundo plano · $count clientes pagantes verificados';
  }

  @override
  String txPayersProgress(Object done, Object total) {
    return 'Atualizando clientes pagantes · $done de $total';
  }

  @override
  String get txTodayProgress => 'Carregando as compras de hoje';

  @override
  String get syncRunning => 'Sincronizando …';

  @override
  String get filterToday => 'Hoje';

  @override
  String get filter7 => '7 dias';

  @override
  String get filter30 => '30 dias';

  @override
  String get filterAllStores => 'Todas as lojas';

  @override
  String get filterAllTypes => 'Todos os tipos';

  @override
  String get filterAllCountries => 'Todos os países';

  @override
  String get searchHint => 'Produto, cliente ou ID da transação';

  @override
  String dayHeader(int count, String sum) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count pagamentos', one: '1 pagamento');
    return '$_temp0 · $sum';
  }

  @override
  String totalHeader(int count, String sum) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count pagamentos', one: '1 pagamento');
    return '$_temp0 no total · $sum';
  }

  @override
  String otherCurrencyPlus(Object amount) {
    return '+ $amount';
  }

  @override
  String get noTransactions => 'Nenhuma transação para este filtro';

  @override
  String get loadMore => 'Carregar mais';

  @override
  String get eventRenewal => 'Renovação';

  @override
  String get eventInitial => 'Primeira compra';

  @override
  String get eventOneTime => 'Compra única';

  @override
  String get eventChange => 'Troca de produto';

  @override
  String get eventRefund => 'Reembolso';

  @override
  String get eventUnknown => 'Desconhecido';

  @override
  String get statusPaid => 'Pago';

  @override
  String get statusRefunded => 'Reembolsado';

  @override
  String get statusUnknown => 'Status desconhecido';

  @override
  String get storeApple => 'App Store';

  @override
  String get storeGoogle => 'Google Play';

  @override
  String get storeOther => 'Outra loja';

  @override
  String get txDetailTitle => 'Transação';

  @override
  String get txIdentifiers => 'Identificadores';

  @override
  String get txId => 'ID da transação';

  @override
  String get txCustomer => 'Cliente (pseudonimizado)';

  @override
  String get txProduct => 'Produto';

  @override
  String get txSubscription => 'ID da assinatura';

  @override
  String get txPurchasedAt => 'Comprado em';

  @override
  String get txExpiresAt => 'Expira em';

  @override
  String get txCountry => 'País';

  @override
  String get txComponents => 'Valores do provedor (moeda original)';

  @override
  String get txGross => 'Bruto';

  @override
  String get txTax => 'Imposto';

  @override
  String get txCommission => 'Comissão';

  @override
  String get txProceeds => 'Receita líquida';

  @override
  String get txNetModel => 'Modelo líquido';

  @override
  String get txNetModelUnavailable => 'Somente para valores na moeda do relatório';

  @override
  String get txSubscriptionState => 'Assinatura (estado atual)';

  @override
  String get txSubStatus => 'Status';

  @override
  String get txAutoRenew => 'Renovação automática';

  @override
  String get txAccess => 'Concede acesso';

  @override
  String get yes => 'Sim';

  @override
  String get no => 'Não';

  @override
  String txIndexAsOf(Object time) {
    return 'Índice em $time';
  }

  @override
  String get settingsAbout => 'Sobre';

  @override
  String get rcConnectTitle => 'Conectar RevenueCat';

  @override
  String get rcKeyLabel => 'Chave de API secreta (v2)';

  @override
  String get rcGuide =>
      'No RevenueCat, abra Project settings → API keys e crie uma nova chave secreta (API v2) com acesso somente leitura a Charts & metrics, Customer information, Audiences e Project configuration. A chave fica apenas no armazenamento seguro do seu dispositivo e é enviada somente para api.revenuecat.com. Uma chave pertence a um único projeto: crie uma chave própria para cada projeto adicional.';

  @override
  String get rcKeyEmpty => 'Insira uma chave.';

  @override
  String get rcKeyPublic => 'Esta é uma chave pública do SDK. O RevenueWatch precisa de uma chave de API secreta (v2).';

  @override
  String get rcKeyFormat => 'Isto não parece uma chave de API secreta (v2).';

  @override
  String get rcKeyInvalid => 'Chave inválida ou sem permissão';

  @override
  String get rcNoProjects => 'Esta chave não tem acesso a nenhum projeto.';

  @override
  String get rcChooseProject => 'Escolher projeto';

  @override
  String get rcAudienceHint =>
      'Esta chave não tem acesso de leitura a Audiences. As transações são completadas mesmo assim, mas muito mais rápido com acesso de leitura a Audiences.';

  @override
  String get txAudienceHint =>
      'Com acesso de leitura a Audiences na chave do RevenueCat, o histórico seria completado muito mais rápido.';

  @override
  String get rcCheck => 'Verificar chave';

  @override
  String get rcDisconnect => 'Desconectar RevenueCat';

  @override
  String get rcDisconnectBody =>
      'As chaves de todos os projetos serão removidas. Manter os dados do RevenueCat em cache e o índice de transações de todos os projetos como dados históricos?';

  @override
  String get disconnectKeep => 'Manter dados';

  @override
  String get disconnectDelete => 'Excluir dados';

  @override
  String get historicalBadge => 'Desconectado – dados históricos';

  @override
  String get rcReauth => 'Chave inválida – reconecte';

  @override
  String get reconnect => 'Reconectar';

  @override
  String get project => 'Projeto';

  @override
  String get apiKey => 'Chave de API';

  @override
  String get reportCurrency => 'Moeda do relatório';

  @override
  String get admobConnectTitle => 'Conectar AdMob';

  @override
  String get admobConnectBody =>
      'Entre com o Google e permita acesso somente leitura aos relatórios do AdMob. Nenhuma senha é digitada no RevenueWatch.';

  @override
  String get admobScopeDenied => 'O acesso aos relatórios do AdMob é necessário para mostrar sua receita de anúncios.';

  @override
  String get admobNoAccount => 'Nenhuma conta AdMob encontrada para esta conta Google';

  @override
  String admobConfirm(Object currency, Object id, Object tz) {
    return 'Editor $id · $currency · $tz';
  }

  @override
  String get admobChooseApps => 'Apps a incluir';

  @override
  String get admobMinOneApp => 'Selecione pelo menos um app';

  @override
  String get admobPermissionMissing => 'Permissão ausente';

  @override
  String get admobReauth => 'Acesso ao AdMob expirado – reconecte';

  @override
  String admobAccountSwitch(Object id) {
    return 'Esta conta Google pertence a outra conta AdMob ($id). Substituir os dados do AdMob existentes?';
  }

  @override
  String get admobReplace => 'Substituir dados';

  @override
  String get admobLocalDisconnect => 'Desconectado localmente – revogação no Google não confirmada';

  @override
  String get googlePermissions => 'Abrir permissões da conta Google';

  @override
  String get admobDisconnect => 'Desconectar AdMob';

  @override
  String get admobDisconnectBody =>
      'O acesso será revogado no Google. Manter os dados do AdMob em cache como dados históricos?';

  @override
  String get publisherId => 'ID do editor';

  @override
  String get currency => 'Moeda';

  @override
  String get timezone => 'Fuso horário';

  @override
  String get lastFetch => 'Última consulta';

  @override
  String lastError(Object kind, Object time) {
    return 'Último erro: $kind, $time';
  }

  @override
  String get statusConnected => 'Conectado';

  @override
  String get statusNotConnected => 'Não conectado';

  @override
  String get errAuth => 'Autorização';

  @override
  String get errForbidden => 'Permissão';

  @override
  String get errRateLimit => 'Muitas solicitações no momento';

  @override
  String get errNetwork => 'Rede';

  @override
  String get errServer => 'Servidor';

  @override
  String get errInvalid => 'Resposta inválida';

  @override
  String get errUnknown => 'Desconhecido';

  @override
  String get netModelTitle => 'Modelo líquido';

  @override
  String get vatLabel => 'Imposto (%)';

  @override
  String get feeLabel => 'Taxa da loja (%)';

  @override
  String get invalidPercent => 'Insira um valor entre 0 e 100';

  @override
  String get language => 'Idioma';

  @override
  String get systemLanguage => 'Idioma do sistema';

  @override
  String get backgroundRefresh => 'Atualização em segundo plano';

  @override
  String get appLock => 'Bloqueio do app';

  @override
  String get privacyPolicy => 'Política de privacidade';

  @override
  String get terms => 'Termos de uso';

  @override
  String get deleteAll => 'Excluir todos os dados locais';

  @override
  String get deleteAllBody =>
      'Remove dados em cache, o índice de transações, os estados de sincronização e todas as chaves de acesso. O Premium continua ativo.';

  @override
  String get demoStart => 'Ver demo';

  @override
  String get demoEnd => 'Conectar dados reais';

  @override
  String get demoActive => 'O modo demo está ativo';

  @override
  String get premium => 'Premium';

  @override
  String get removeAds => 'Remover anúncios';

  @override
  String get rateApp => 'Avaliar o app';

  @override
  String get sendFeedback => 'Enviar feedback';

  @override
  String get adPrivacyOptions => 'Opções de privacidade de anúncios';

  @override
  String get welcomeTitle => 'Toda a receita dos seus apps em um só lugar';

  @override
  String get welcomeBody =>
      'Assinaturas do RevenueCat e receita de anúncios do AdMob – combinadas, somente leitura e disponíveis offline.';

  @override
  String get noBackend => 'Sem servidor próprio – seus dados ficam no seu dispositivo.';

  @override
  String get onboardingRcBody => 'Conecte seu projeto RevenueCat com uma chave secreta somente leitura.';

  @override
  String get onboardingAdBody => 'Conecte sua conta AdMob pelo login do Google.';

  @override
  String get onboardingNeedOne => 'Conecte pelo menos uma fonte ou veja a demo.';

  @override
  String get premiumTitle => 'RevenueWatch Premium';

  @override
  String get premiumBody =>
      'Compra única, válida para sempre. Remove todos os anúncios e apoia o desenvolvimento. Todos os recursos continuam gratuitos.';

  @override
  String buy(Object price) {
    return 'Comprar por $price';
  }

  @override
  String get restorePurchases => 'Restaurar compras';

  @override
  String get purchasePending => 'Compra pendente';

  @override
  String get purchaseThanks => 'Obrigado! O Premium está ativo.';

  @override
  String get nothingToRestore => 'Nenhuma compra encontrada';

  @override
  String get purchaseError => 'Não foi possível concluir a compra. Tente novamente mais tarde.';

  @override
  String get premiumActive => 'Premium ativo – obrigado!';

  @override
  String get priceUnavailable => 'Preço indisponível no momento';

  @override
  String get lockedTitle => 'O RevenueWatch está bloqueado';

  @override
  String get unlock => 'Desbloquear';

  @override
  String get unlockReason => 'Desbloqueie para ver sua receita';

  @override
  String get feedbackSubject => 'Feedback do RevenueWatch';

  @override
  String get networkError => 'Sem conexão com o servidor. Tente novamente.';

  @override
  String get showKey => 'Mostrar chave';

  @override
  String get hideKey => 'Ocultar chave';

  @override
  String get paste => 'Colar';

  @override
  String rcConnectedTo(String project) {
    return 'Conectado a $project';
  }

  @override
  String get confirm => 'Confirmar';

  @override
  String get admobSignIn => 'Entrar com o Google';

  @override
  String get admobChooseAccount => 'Conta AdMob';

  @override
  String get admobNoApps => 'Ainda não há apps nesta conta AdMob.';

  @override
  String get admobAuthFailed => 'Falha no login do Google. Tente novamente.';

  @override
  String get admobFirstReport => 'Carregando o primeiro relatório …';

  @override
  String get admobPermissionMissingBody =>
      'O login do Google funcionou, mas o AdMob recusou o acesso aos relatórios. Verifique se esta conta Google tem acesso à conta AdMob.';

  @override
  String get admobSettingsTitle => 'AdMob';

  @override
  String get rcSettingsTitle => 'RevenueCat';

  @override
  String get includedApps => 'Apps incluídos';

  @override
  String get lastCompleteDayLabel => 'Último dia completo';

  @override
  String get newBadge => 'Novo';

  @override
  String get disconnected => 'Desconectado';

  @override
  String get googleNotConfigured => 'O login do Google não está configurado nesta versão (ID do cliente ausente).';

  @override
  String get saved => 'Salvo';

  @override
  String get filterCurrentMonth => 'Este mês';

  @override
  String get txNotFound => 'Esta transação não está mais no índice.';

  @override
  String get txStore => 'Loja';

  @override
  String get txType => 'Tipo de evento';

  @override
  String get txPaymentStatus => 'Status do pagamento';

  @override
  String get txAmount => 'Valor';

  @override
  String get txReportAmount => 'Valor na moeda do relatório';

  @override
  String get appearance => 'Aparência';

  @override
  String get appearanceSystem => 'Sistema';

  @override
  String get appearanceLight => 'Claro';

  @override
  String get appearanceDark => 'Escuro';

  @override
  String deltaUp(String value) {
    return 'Alta de $value';
  }

  @override
  String deltaDown(String value) {
    return 'Queda de $value';
  }

  @override
  String deltaFlat(String value) {
    return 'Sem alteração ($value)';
  }

  @override
  String get deltaNoBase => 'Sem valor de comparação';

  @override
  String splitSemantics(String rc, String ad) {
    return 'RevenueCat $rc, AdMob $ad';
  }

  @override
  String get comparisonUnavailable => 'Comparação indisponível';

  @override
  String get periodDays7 => 'Últimos 7 dias';

  @override
  String get tabOverview => 'Visão geral';

  @override
  String metaUpdated(String time) {
    return 'Atualizado $time';
  }

  @override
  String metaStale(String time) {
    return 'Desatualizado · em $time';
  }

  @override
  String metaOffline(String time) {
    return 'Offline · em $time';
  }

  @override
  String get metaUpdating => 'Atualizando …';

  @override
  String get cardToday => 'Hoje';

  @override
  String get cardYesterday => 'Ontem';

  @override
  String get cardThisMonth => 'Este mês';

  @override
  String get cardThisYear => 'Este ano';

  @override
  String get cardLastYear => 'Ano passado';

  @override
  String get cmpSameWeekday => 'vs. mesmo dia sem. passada';

  @override
  String get cmpPrev7 => 'vs. 7 dias anteriores';

  @override
  String get cmpPrevMonthSame => 'vs. mesmo período mês anterior';

  @override
  String get cmpPrevMonth => 'vs. mês anterior';

  @override
  String get cmpPrevYearSame => 'vs. mesmo período ano anterior';

  @override
  String get cmpPrevYear => 'vs. ano anterior';

  @override
  String get sectionPeriods => 'Períodos';

  @override
  String todayAsOf(String time) {
    return 'Às $time';
  }

  @override
  String otherCurrencyPurchases(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+ $count compras em outras moedas',
      one: '+ 1 compra em outra moeda',
    );
    return '$_temp0';
  }

  @override
  String get overviewInfoTitle => 'Sobre estes números';

  @override
  String todayTzShort(String tz) {
    return 'Dia do AdMob em $tz';
  }

  @override
  String get kpiCurrent => 'Atual';

  @override
  String get kpiCurrentGross => 'Atual · bruto';

  @override
  String kpiDataUntil(String date) {
    return 'Dados até $date';
  }

  @override
  String get windowLast28 => 'Últimos 28 dias';

  @override
  String get windowArpu30 => 'ARPU de 30 dias';

  @override
  String get kpiLoadError => 'Não foi possível carregar';

  @override
  String get legendPeriod => 'Período';

  @override
  String get previousPeriod => 'Período anterior';

  @override
  String get statSum => 'Soma';

  @override
  String statAverage(String unit) {
    return 'Média por $unit';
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
  String get compareLabel => 'Comparação';

  @override
  String get filterAllProducts => 'Todos os produtos';

  @override
  String filterChipValue(String name, String value) {
    return '$name: $value';
  }

  @override
  String relMinutes(int n) {
    return 'há $n min';
  }

  @override
  String relHours(int n) {
    return 'há $n h';
  }

  @override
  String relDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'há $n dias', one: 'há 1 dia');
    return '$_temp0';
  }

  @override
  String get txFilterStatus => 'Status';

  @override
  String get filterAllStatuses => 'Todos os status';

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
  String get tabAnalysis => 'Análise';

  @override
  String adTodayProvisional(String tz) {
    return 'Provisório · horário da conta $tz';
  }

  @override
  String get metricClicks => 'Cliques';

  @override
  String get metricMatched => 'Solicitações correspondidas';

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
    return '$app: $amount, $share da receita';
  }

  @override
  String get settingsDataSources => 'Fontes de dados';

  @override
  String get settingsPresentation => 'Exibição';

  @override
  String get settingsSecurity => 'Segurança';

  @override
  String get settingsData => 'Dados';

  @override
  String get customersOpen => 'Clientes';

  @override
  String get customersTitle => 'Clientes';

  @override
  String get customerStateActive => 'Ativo';

  @override
  String get customerStateCancelled => 'Cancelado – ainda ativo';

  @override
  String get customerStateBillingIssue => 'Problema de pagamento';

  @override
  String get customerStatePaused => 'Pausado';

  @override
  String get customerStateExpired => 'Expirado';

  @override
  String get customerStateOneTime => 'Apenas compra única';

  @override
  String get customerTrial => 'Teste';

  @override
  String get customerWithAccess => 'com acesso';

  @override
  String get customerWithoutAccess => 'sem acesso';

  @override
  String get customerEndingSoon => 'Termina em 7 dias';

  @override
  String get customerReasonVoluntary => 'voluntário';

  @override
  String get customerReasonBillingError => 'falha de pagamento';

  @override
  String get customerReasonUnknown => 'motivo desconhecido';

  @override
  String customerExpiredReason(String reason) {
    return 'Expirado – $reason';
  }

  @override
  String customerUntil(String date) {
    return 'até $date';
  }

  @override
  String customersLoading(String done, String total) {
    return 'Carregando clientes: $done de $total';
  }

  @override
  String get customersLoadingHint => 'Os números aparecem quando todos os clientes pagantes forem verificados.';

  @override
  String get customersEmpty => 'Nenhum cliente corresponde a esses filtros.';

  @override
  String get customerFilterState => 'Status';

  @override
  String get customerFilterAllStates => 'Todos os status';

  @override
  String get customerSort => 'Ordenar';

  @override
  String get customerSortRevenue => 'Receita';

  @override
  String get customerSortActiveTime => 'Tempo ativo';

  @override
  String get customerSortLastPurchase => 'Última compra';

  @override
  String get customerSortEndsAt => 'Próximo vencimento';

  @override
  String get customerSearchHint => 'Buscar ID do cliente';

  @override
  String customersCount(String count) {
    return '$count clientes';
  }

  @override
  String customerFilterReason(String reason) {
    return 'Encerrado: $reason';
  }

  @override
  String customerFilterActive(String range) {
    return 'Tempo ativo: $range';
  }

  @override
  String get customerFilterClear => 'Remover filtro';

  @override
  String customerDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count dias', one: '1 dia');
    return '$_temp0';
  }

  @override
  String customerMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count meses', one: '1 mês');
    return '$_temp0';
  }

  @override
  String get customersReasonsTitle => 'Por que as assinaturas terminaram';

  @override
  String get customersActiveTitle => 'Tempo ativo dos clientes';

  @override
  String get customerBucketUnder1 => '< 1 mês';

  @override
  String get customerBucket1to3 => '1–3 meses';

  @override
  String get customerBucket3to12 => '3–12 meses';

  @override
  String get customerBucketOver12 => '> 12 meses';

  @override
  String get customerWindow30 => '30 dias';

  @override
  String get customerWindow90 => '90 dias';

  @override
  String get customerWindow12m => '12 meses';

  @override
  String get customerDetailTitle => 'Cliente';

  @override
  String get customerIdLabel => 'ID do cliente';

  @override
  String get customerCopyId => 'Copiar ID do cliente';

  @override
  String get customerIdCopied => 'ID do cliente copiado';

  @override
  String get customerStatus => 'Status';

  @override
  String get customerActiveTime => 'Tempo ativo';

  @override
  String get customerRevenue => 'Receita';

  @override
  String get customerRenewals => 'Renovações';

  @override
  String get customerSince => 'Cliente desde';

  @override
  String get customerEndsAt => 'Termina';

  @override
  String get customerCancelledAt => 'Cancelado em';

  @override
  String get customerTimeline => 'Linha do tempo';

  @override
  String get customerSectionSubscription => 'Assinatura';

  @override
  String get customerSectionUsage => 'Uso';

  @override
  String get customerLastOpened => 'Última abertura';

  @override
  String get customerLastSeenCountry => 'Visto pela última vez em';

  @override
  String get customerStoreCountry => 'País (loja)';

  @override
  String get customerAppVersion => 'Versão do app';

  @override
  String get customerUsageAsOf => 'Atualizado em';

  @override
  String get customerUsageLoading => 'Carregando';

  @override
  String get customerUsageFailed => 'Não foi possível carregar os dados de uso';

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
    return '$product encerrado';
  }

  @override
  String timelineCancelled(String reason) {
    return 'Cancelado ($reason)';
  }

  @override
  String get timelineUncancelled => 'Cancelamento revertido';

  @override
  String timelineExpired(String reason) {
    return 'Expirado ($reason)';
  }

  @override
  String get timelineBillingIssue => 'Problema de pagamento';

  @override
  String timelineProductChange(String from, String to) {
    return 'Mudou de $from para $to';
  }

  @override
  String get timelinePaused => 'Pausado';

  @override
  String get customerOpenDashboard => 'Abrir no RevenueCat';

  @override
  String get customerDashboardDemo => 'Indisponível no modo demo';

  @override
  String get customerDashboardFailed => 'Não foi possível abrir o navegador';

  @override
  String get txShowCustomer => 'Ver cliente';

  @override
  String customerRowSemantics(String id, String state, String product, String store, String time, String revenue) {
    return '$id, $state, $product, $store, ativo por $time, receita $revenue';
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
  String get rcAddProject => 'Adicionar projeto';

  @override
  String get rcAddAnotherProject => 'Adicionar outro projeto';

  @override
  String get rcReplaceKey => 'Substituir chave';

  @override
  String get rcEnterKey => 'Inserir chave';

  @override
  String get rcKeyDeveloper =>
      'Esta é uma chave de desenvolvedor. O RevenueWatch precisa de uma chave de API secreta (v2) por projeto.';

  @override
  String get rcKeyOtherProject => 'Esta chave pertence a outro projeto. Nada foi salvo.';

  @override
  String get rcRemoveProject => 'Remover';

  @override
  String rcRemoveProjectTitle(String project) {
    return 'Remover $project?';
  }

  @override
  String get rcRemoveProjectBody =>
      'A chave, o ícone, as métricas, as transações e os clientes deste projeto serão excluídos deste dispositivo. Os outros projetos não mudam.';

  @override
  String rcProjectCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count projetos', one: '1 projeto');
    return '$_temp0';
  }

  @override
  String get filterAllProjects => 'Todos os projetos';

  @override
  String get perProject => 'por projeto';

  @override
  String withoutProjects(String projects) {
    return 'sem o projeto $projects';
  }

  @override
  String staleProjects(String projects) {
    return 'Desatualizado: $projects';
  }

  @override
  String txProjectsPending(String projects) {
    return 'Ainda em verificação: $projects';
  }

  @override
  String get filterNeedsProject => 'Loja, país e produto só podem ser filtrados para um único projeto.';

  @override
  String approxValue(String value) {
    return 'aprox. $value';
  }

  @override
  String get deltaUnchanged => 'sem alteração';

  @override
  String get cmpSameTime => 'vs. semana passada, mesmo horário';

  @override
  String deltaApproxSemantics(String change, String comparison) {
    return '$change, aproximado, $comparison';
  }

  @override
  String get todayApproxHint =>
      'A comparação de hoje é uma aproximação: considera o mesmo dia da semana passada até o horário do valor exibido.';

  @override
  String get todayApproxAdHint =>
      'O valor de comparação do AdMob é calculado proporcionalmente ao horário, porque o AdMob não fornece valores por hora.';

  @override
  String get overviewBasis => 'Receita na visão geral';

  @override
  String overviewBasisInfo(String basis) {
    return 'Parte do RevenueCat: $basis';
  }

  @override
  String lastWeekUntil(String time) {
    return 'Semana passada até $time';
  }

  @override
  String get lastWeekFullDay => 'Semana passada, dia inteiro';

  @override
  String get comparisonValue => 'Valor de comparação';

  @override
  String get sectionFromIndex => 'Segundo o índice de transações';

  @override
  String get indexIncompleteHint => 'incompleto – o histórico de transações ainda não foi totalmente verificado';

  @override
  String get countNewPurchases => 'Novas compras';

  @override
  String get countRenewals => 'Renovações';

  @override
  String get countOneTime => 'Compras avulsas';

  @override
  String get countOther => 'Outras compras';

  @override
  String get countRefunded => 'Reembolsadas';

  @override
  String get sectionTopProducts => 'Produtos com maior receita';

  @override
  String get sectionByProject => 'Por projeto';

  @override
  String get sectionLatestPurchases => 'Últimas compras de hoje';

  @override
  String get noPurchasesToday => 'Ainda não há compras hoje';
}

/// The translations for Portuguese, as used in Brazil (`pt_BR`).
class AppLocalizationsPtBr extends AppLocalizationsPt {
  AppLocalizationsPtBr() : super('pt_BR');

  @override
  String get appTitle => 'RevenueWatch';

  @override
  String get tabRevenueCat => 'RevenueCat';

  @override
  String get tabAdMob => 'AdMob';

  @override
  String get tabTransactions => 'Transações';

  @override
  String get tabSettings => 'Ajustes';

  @override
  String get demoBadge => 'DEMO';

  @override
  String get demoBanner => 'Modo demo – dados sintéticos';

  @override
  String notConnectedTitle(Object source) {
    return '$source não conectado';
  }

  @override
  String notConnectedBody(Object source) {
    return 'Conecte $source para ver seus números aqui.';
  }

  @override
  String get connect => 'Conectar';

  @override
  String get retry => 'Tentar novamente';

  @override
  String get cancel => 'Cancelar';

  @override
  String get save => 'Salvar';

  @override
  String get delete => 'Excluir';

  @override
  String get close => 'Fechar';

  @override
  String get next => 'Próximo';

  @override
  String get skip => 'Pular';

  @override
  String get done => 'Concluído';

  @override
  String asOf(Object time) {
    return 'Atualizado em $time';
  }

  @override
  String get staleHint => 'Falha na atualização – exibindo os últimos dados salvos';

  @override
  String get never => 'nunca';

  @override
  String get loading => 'Carregando …';

  @override
  String get notAvailable => 'indisponível';

  @override
  String get unknownValue => 'desconhecido';

  @override
  String get provisional => 'provisório';

  @override
  String get incomplete => 'incompleto';

  @override
  String get noData => 'Sem dados para este período';

  @override
  String get periodLabel => 'Período';

  @override
  String get resolutionLabel => 'Resolução';

  @override
  String get periodCurrentMonth => 'Este mês até ontem';

  @override
  String get periodLastMonth => 'Mês passado';

  @override
  String get periodDays30 => 'Últimos 30 dias';

  @override
  String get periodDays90 => 'Últimos 90 dias';

  @override
  String periodMonths(int count) {
    return 'Últimos $count meses';
  }

  @override
  String get resolutionDay => 'Dia';

  @override
  String get resolutionWeek => 'Semana';

  @override
  String get resolutionMonth => 'Mês';

  @override
  String dateRange(Object end, Object start) {
    return '$start – $end';
  }

  @override
  String get metricGross => 'Receita bruta';

  @override
  String get metricNet => 'Líquido (modelo)';

  @override
  String get metricNewCustomers => 'Novos clientes';

  @override
  String get metricActiveCustomers => 'Clientes ativos';

  @override
  String get metricMrr => 'Receita recorrente mensal (MRR)';

  @override
  String get metricArr => 'Receita recorrente anual (ARR)';

  @override
  String get metricSubscriptions => 'Assinaturas pagas ativas';

  @override
  String get metricChurn => 'Taxa de churn';

  @override
  String get metricArpu => 'Receita por usuário';

  @override
  String get descGross =>
      'Receita de assinaturas e compras após reembolsos, na moeda do relatório, conforme informado pelo RevenueCat.';

  @override
  String get descNet =>
      'Estimativa: bruto ÷ (1 + imposto) × (1 − taxa da loja) com suas porcentagens salvas. Não é um repasse nem aconselhamento fiscal.';

  @override
  String get descNewCustomers =>
      'Clientes do RevenueCat registrados pela primeira vez, por data de coorte. Não são instalações nem apenas pagantes.';

  @override
  String get descActiveCustomers =>
      'Clientes únicos com atividade do SDK do RevenueCat por dia, independentemente de compras. Apenas os últimos 28 dias completos estão disponíveis de forma confiável.';

  @override
  String get descMrr =>
      'Receita recorrente de assinaturas no fim de cada período, normalizada para um mês: uma assinatura anual conta como um doze avos. Compras únicas não estão incluídas. Bruto, antes de descontar o imposto e a taxa da loja. Valor de estoque – nunca somado entre períodos.';

  @override
  String get descArr =>
      'MRR × 12: extrapola para um ano a receita recorrente mensal atual. É uma extrapolação, não uma previsão. Bruto, antes de descontar o imposto e a taxa da loja. Valor de estoque – nunca somado entre períodos.';

  @override
  String get descSubscriptions =>
      'Assinaturas pagas ativas no fim de cada período. Valor de estoque; assinaturas canceladas continuam ativas até o fim do acesso.';

  @override
  String get descChurn =>
      'Perda líquida de assinaturas pagas ÷ assinaturas ativas no início do período × 100. Taxa nativa do RevenueCat por dia, semana ou mês – nunca uma média de taxas diárias.';

  @override
  String get descArpu =>
      'ARPU de 30 dias por coorte de novos clientes: receita dos dias 0–30 por novo cliente. Coortes imaturas são excluídas.';

  @override
  String get metricAdRevenue => 'Receita de anúncios';

  @override
  String get metricEcpm => 'eCPM';

  @override
  String get metricImpressions => 'Impressões';

  @override
  String get metricRequests => 'Solicitações de anúncios';

  @override
  String get metricMatchRate => 'Taxa de correspondência';

  @override
  String get metricShowRate => 'Taxa de exibição';

  @override
  String get metricCtr => 'CTR';

  @override
  String get metricAndroidRevenue => 'Receita Android';

  @override
  String get metricIosRevenue => 'Receita iOS';

  @override
  String get descAdRevenue =>
      'Ganhos estimados do AdMob dos apps selecionados. Sem dedução de taxas da loja ou impostos.';

  @override
  String get descEcpm =>
      'Ganhos por 1.000 impressões, calculados a partir dos totais do período (ponderados pelas impressões).';

  @override
  String get descImpressions => 'Impressões de anúncios efetivamente exibidas.';

  @override
  String get descRequests => 'Número de solicitações de anúncios.';

  @override
  String get descMatchRate =>
      'Solicitações correspondidas ÷ solicitações de anúncios × 100, calculado a partir dos totais – nunca uma média de taxas.';

  @override
  String get descShowRate => 'Impressões ÷ solicitações correspondidas × 100.';

  @override
  String get descCtr => 'Cliques ÷ impressões × 100.';

  @override
  String get descAndroidRevenue => 'Ganhos estimados do AdMob dos apps Android selecionados.';

  @override
  String get descIosRevenue => 'Ganhos estimados do AdMob dos apps iOS selecionados.';

  @override
  String get metricInfo => 'Sobre esta métrica';

  @override
  String get window28 => 'Janela de 28 dias';

  @override
  String excludedPoints(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count períodos incompletos excluídos',
      one: '1 período incompleto excluído',
    );
    return '$_temp0';
  }

  @override
  String get chartError => 'Não foi possível carregar o gráfico.';

  @override
  String chartSemantics(Object end, Object last, Object max, Object metric, Object min, Object start) {
    return '$metric, de $start a $end. Mínimo $min, máximo $max, último $last.';
  }

  @override
  String get exportCsv => 'Exportar CSV';

  @override
  String netModelLabel(Object fee, Object vat) {
    return 'Modelo · imposto $vat % · taxa da loja $fee %';
  }

  @override
  String get netModelDisclaimer => 'Estimativa – não é um repasse nem aconselhamento fiscal.';

  @override
  String appsIncluded(Object selected, Object total) {
    return '$selected de $total apps';
  }

  @override
  String get admobDelay => 'Os dados do AdMob chegam com algumas horas de atraso; os dias recentes são provisórios.';

  @override
  String admobTimezone(Object tz) {
    return 'Dias do relatório em $tz';
  }

  @override
  String backfillProgress(Object percent) {
    return 'Carregando histórico … $percent %';
  }

  @override
  String lastCompleteDay(Object date) {
    return 'Último dia completo: $date';
  }

  @override
  String currencyMismatch(Object currency) {
    return 'O AdMob enviou valores em $currency em vez da moeda do relatório.';
  }

  @override
  String get newAppsHint => 'Novos apps da sua conta AdMob ainda não estão incluídos.';

  @override
  String historyUnavailable(Object date) {
    return 'Nenhum dado disponível antes de $date';
  }

  @override
  String get mixedBasisHint =>
      'Total = receita de assinaturas registrada + receita estimada de anúncios. Base mista, não é um repasse.';

  @override
  String tzHint(Object tz) {
    return 'Dias do AdMob em $tz, dias do RevenueCat em UTC';
  }

  @override
  String currencyDiffers(Object adCurrency, Object rcCurrency) {
    return 'Os valores do AdMob estão em $adCurrency e as assinaturas em $rcCurrency – nenhum total é calculado.';
  }

  @override
  String get basisGross => 'Bruto';

  @override
  String get basisNet => 'Modelo líquido';

  @override
  String get firstLoad => 'Carregando seus dados pela primeira vez …';

  @override
  String txCoverageComplete(Object time) {
    return 'Totalmente verificado · $time';
  }

  @override
  String get txCoveragePartial => 'Histórico ainda não totalmente verificado – sendo completado em segundo plano';

  @override
  String txScanProgress(Object count) {
    return 'Completando o histórico em segundo plano · $count clientes verificados';
  }

  @override
  String txScanProgressPayers(Object count) {
    return 'Completando o histórico em segundo plano · $count clientes pagantes verificados';
  }

  @override
  String txPayersProgress(Object done, Object total) {
    return 'Atualizando clientes pagantes · $done de $total';
  }

  @override
  String get txTodayProgress => 'Carregando as compras de hoje';

  @override
  String get syncRunning => 'Sincronizando …';

  @override
  String get filterToday => 'Hoje';

  @override
  String get filter7 => '7 dias';

  @override
  String get filter30 => '30 dias';

  @override
  String get filterAllStores => 'Todas as lojas';

  @override
  String get filterAllTypes => 'Todos os tipos';

  @override
  String get filterAllCountries => 'Todos os países';

  @override
  String get searchHint => 'Produto, cliente ou ID da transação';

  @override
  String dayHeader(int count, String sum) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count pagamentos', one: '1 pagamento');
    return '$_temp0 · $sum';
  }

  @override
  String totalHeader(int count, String sum) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count pagamentos', one: '1 pagamento');
    return '$_temp0 no total · $sum';
  }

  @override
  String otherCurrencyPlus(Object amount) {
    return '+ $amount';
  }

  @override
  String get noTransactions => 'Nenhuma transação para este filtro';

  @override
  String get loadMore => 'Carregar mais';

  @override
  String get eventRenewal => 'Renovação';

  @override
  String get eventInitial => 'Primeira compra';

  @override
  String get eventOneTime => 'Compra única';

  @override
  String get eventChange => 'Troca de produto';

  @override
  String get eventRefund => 'Reembolso';

  @override
  String get eventUnknown => 'Desconhecido';

  @override
  String get statusPaid => 'Pago';

  @override
  String get statusRefunded => 'Reembolsado';

  @override
  String get statusUnknown => 'Status desconhecido';

  @override
  String get storeApple => 'App Store';

  @override
  String get storeGoogle => 'Google Play';

  @override
  String get storeOther => 'Outra loja';

  @override
  String get txDetailTitle => 'Transação';

  @override
  String get txIdentifiers => 'Identificadores';

  @override
  String get txId => 'ID da transação';

  @override
  String get txCustomer => 'Cliente (pseudonimizado)';

  @override
  String get txProduct => 'Produto';

  @override
  String get txSubscription => 'ID da assinatura';

  @override
  String get txPurchasedAt => 'Comprado em';

  @override
  String get txExpiresAt => 'Expira em';

  @override
  String get txCountry => 'País';

  @override
  String get txComponents => 'Valores do provedor (moeda original)';

  @override
  String get txGross => 'Bruto';

  @override
  String get txTax => 'Imposto';

  @override
  String get txCommission => 'Comissão';

  @override
  String get txProceeds => 'Receita líquida';

  @override
  String get txNetModel => 'Modelo líquido';

  @override
  String get txNetModelUnavailable => 'Somente para valores na moeda do relatório';

  @override
  String get txSubscriptionState => 'Assinatura (estado atual)';

  @override
  String get txSubStatus => 'Status';

  @override
  String get txAutoRenew => 'Renovação automática';

  @override
  String get txAccess => 'Concede acesso';

  @override
  String get yes => 'Sim';

  @override
  String get no => 'Não';

  @override
  String txIndexAsOf(Object time) {
    return 'Índice em $time';
  }

  @override
  String get settingsAbout => 'Sobre';

  @override
  String get rcConnectTitle => 'Conectar RevenueCat';

  @override
  String get rcKeyLabel => 'Chave de API secreta (v2)';

  @override
  String get rcGuide =>
      'No RevenueCat, abra Project settings → API keys e crie uma nova chave secreta (API v2) com acesso somente leitura a Charts & metrics, Customer information, Audiences e Project configuration. A chave fica apenas no armazenamento seguro do seu dispositivo e é enviada somente para api.revenuecat.com. Uma chave pertence a um único projeto: crie uma chave própria para cada projeto adicional.';

  @override
  String get rcKeyEmpty => 'Insira uma chave.';

  @override
  String get rcKeyPublic => 'Esta é uma chave pública do SDK. O RevenueWatch precisa de uma chave de API secreta (v2).';

  @override
  String get rcKeyFormat => 'Isto não parece uma chave de API secreta (v2).';

  @override
  String get rcKeyInvalid => 'Chave inválida ou sem permissão';

  @override
  String get rcNoProjects => 'Esta chave não tem acesso a nenhum projeto.';

  @override
  String get rcChooseProject => 'Escolher projeto';

  @override
  String get rcAudienceHint =>
      'Esta chave não tem acesso de leitura a Audiences. As transações são completadas mesmo assim, mas muito mais rápido com acesso de leitura a Audiences.';

  @override
  String get txAudienceHint =>
      'Com acesso de leitura a Audiences na chave do RevenueCat, o histórico seria completado muito mais rápido.';

  @override
  String get rcCheck => 'Verificar chave';

  @override
  String get rcDisconnect => 'Desconectar RevenueCat';

  @override
  String get rcDisconnectBody =>
      'As chaves de todos os projetos serão removidas. Manter os dados do RevenueCat em cache e o índice de transações de todos os projetos como dados históricos?';

  @override
  String get disconnectKeep => 'Manter dados';

  @override
  String get disconnectDelete => 'Excluir dados';

  @override
  String get historicalBadge => 'Desconectado – dados históricos';

  @override
  String get rcReauth => 'Chave inválida – reconecte';

  @override
  String get reconnect => 'Reconectar';

  @override
  String get project => 'Projeto';

  @override
  String get apiKey => 'Chave de API';

  @override
  String get reportCurrency => 'Moeda do relatório';

  @override
  String get admobConnectTitle => 'Conectar AdMob';

  @override
  String get admobConnectBody =>
      'Entre com o Google e permita acesso somente leitura aos relatórios do AdMob. Nenhuma senha é digitada no RevenueWatch.';

  @override
  String get admobScopeDenied => 'O acesso aos relatórios do AdMob é necessário para mostrar sua receita de anúncios.';

  @override
  String get admobNoAccount => 'Nenhuma conta AdMob encontrada para esta conta Google';

  @override
  String admobConfirm(Object currency, Object id, Object tz) {
    return 'Editor $id · $currency · $tz';
  }

  @override
  String get admobChooseApps => 'Apps a incluir';

  @override
  String get admobMinOneApp => 'Selecione pelo menos um app';

  @override
  String get admobPermissionMissing => 'Permissão ausente';

  @override
  String get admobReauth => 'Acesso ao AdMob expirado – reconecte';

  @override
  String admobAccountSwitch(Object id) {
    return 'Esta conta Google pertence a outra conta AdMob ($id). Substituir os dados do AdMob existentes?';
  }

  @override
  String get admobReplace => 'Substituir dados';

  @override
  String get admobLocalDisconnect => 'Desconectado localmente – revogação no Google não confirmada';

  @override
  String get googlePermissions => 'Abrir permissões da conta Google';

  @override
  String get admobDisconnect => 'Desconectar AdMob';

  @override
  String get admobDisconnectBody =>
      'O acesso será revogado no Google. Manter os dados do AdMob em cache como dados históricos?';

  @override
  String get publisherId => 'ID do editor';

  @override
  String get currency => 'Moeda';

  @override
  String get timezone => 'Fuso horário';

  @override
  String get lastFetch => 'Última consulta';

  @override
  String lastError(Object kind, Object time) {
    return 'Último erro: $kind, $time';
  }

  @override
  String get statusConnected => 'Conectado';

  @override
  String get statusNotConnected => 'Não conectado';

  @override
  String get errAuth => 'Autorização';

  @override
  String get errForbidden => 'Permissão';

  @override
  String get errRateLimit => 'Muitas solicitações no momento';

  @override
  String get errNetwork => 'Rede';

  @override
  String get errServer => 'Servidor';

  @override
  String get errInvalid => 'Resposta inválida';

  @override
  String get errUnknown => 'Desconhecido';

  @override
  String get netModelTitle => 'Modelo líquido';

  @override
  String get vatLabel => 'Imposto (%)';

  @override
  String get feeLabel => 'Taxa da loja (%)';

  @override
  String get invalidPercent => 'Insira um valor entre 0 e 100';

  @override
  String get language => 'Idioma';

  @override
  String get systemLanguage => 'Idioma do sistema';

  @override
  String get backgroundRefresh => 'Atualização em segundo plano';

  @override
  String get appLock => 'Bloqueio do app';

  @override
  String get privacyPolicy => 'Política de privacidade';

  @override
  String get terms => 'Termos de uso';

  @override
  String get deleteAll => 'Excluir todos os dados locais';

  @override
  String get deleteAllBody =>
      'Remove dados em cache, o índice de transações, os estados de sincronização e todas as chaves de acesso. O Premium continua ativo.';

  @override
  String get demoStart => 'Ver demo';

  @override
  String get demoEnd => 'Conectar dados reais';

  @override
  String get demoActive => 'O modo demo está ativo';

  @override
  String get premium => 'Premium';

  @override
  String get removeAds => 'Remover anúncios';

  @override
  String get rateApp => 'Avaliar o app';

  @override
  String get sendFeedback => 'Enviar feedback';

  @override
  String get adPrivacyOptions => 'Opções de privacidade de anúncios';

  @override
  String get welcomeTitle => 'Toda a receita dos seus apps em um só lugar';

  @override
  String get welcomeBody =>
      'Assinaturas do RevenueCat e receita de anúncios do AdMob – combinadas, somente leitura e disponíveis offline.';

  @override
  String get noBackend => 'Sem servidor próprio – seus dados ficam no seu dispositivo.';

  @override
  String get onboardingRcBody => 'Conecte seu projeto RevenueCat com uma chave secreta somente leitura.';

  @override
  String get onboardingAdBody => 'Conecte sua conta AdMob pelo login do Google.';

  @override
  String get onboardingNeedOne => 'Conecte pelo menos uma fonte ou veja a demo.';

  @override
  String get premiumTitle => 'RevenueWatch Premium';

  @override
  String get premiumBody =>
      'Compra única, válida para sempre. Remove todos os anúncios e apoia o desenvolvimento. Todos os recursos continuam gratuitos.';

  @override
  String buy(Object price) {
    return 'Comprar por $price';
  }

  @override
  String get restorePurchases => 'Restaurar compras';

  @override
  String get purchasePending => 'Compra pendente';

  @override
  String get purchaseThanks => 'Obrigado! O Premium está ativo.';

  @override
  String get nothingToRestore => 'Nenhuma compra encontrada';

  @override
  String get purchaseError => 'Não foi possível concluir a compra. Tente novamente mais tarde.';

  @override
  String get premiumActive => 'Premium ativo – obrigado!';

  @override
  String get priceUnavailable => 'Preço indisponível no momento';

  @override
  String get lockedTitle => 'O RevenueWatch está bloqueado';

  @override
  String get unlock => 'Desbloquear';

  @override
  String get unlockReason => 'Desbloqueie para ver sua receita';

  @override
  String get feedbackSubject => 'Feedback do RevenueWatch';

  @override
  String get networkError => 'Sem conexão com o servidor. Tente novamente.';

  @override
  String get showKey => 'Mostrar chave';

  @override
  String get hideKey => 'Ocultar chave';

  @override
  String get paste => 'Colar';

  @override
  String rcConnectedTo(String project) {
    return 'Conectado a $project';
  }

  @override
  String get confirm => 'Confirmar';

  @override
  String get admobSignIn => 'Entrar com o Google';

  @override
  String get admobChooseAccount => 'Conta AdMob';

  @override
  String get admobNoApps => 'Ainda não há apps nesta conta AdMob.';

  @override
  String get admobAuthFailed => 'Falha no login do Google. Tente novamente.';

  @override
  String get admobFirstReport => 'Carregando o primeiro relatório …';

  @override
  String get admobPermissionMissingBody =>
      'O login do Google funcionou, mas o AdMob recusou o acesso aos relatórios. Verifique se esta conta Google tem acesso à conta AdMob.';

  @override
  String get admobSettingsTitle => 'AdMob';

  @override
  String get rcSettingsTitle => 'RevenueCat';

  @override
  String get includedApps => 'Apps incluídos';

  @override
  String get lastCompleteDayLabel => 'Último dia completo';

  @override
  String get newBadge => 'Novo';

  @override
  String get disconnected => 'Desconectado';

  @override
  String get googleNotConfigured => 'O login do Google não está configurado nesta versão (ID do cliente ausente).';

  @override
  String get saved => 'Salvo';

  @override
  String get filterCurrentMonth => 'Este mês';

  @override
  String get txNotFound => 'Esta transação não está mais no índice.';

  @override
  String get txStore => 'Loja';

  @override
  String get txType => 'Tipo de evento';

  @override
  String get txPaymentStatus => 'Status do pagamento';

  @override
  String get txAmount => 'Valor';

  @override
  String get txReportAmount => 'Valor na moeda do relatório';

  @override
  String get appearance => 'Aparência';

  @override
  String get appearanceSystem => 'Sistema';

  @override
  String get appearanceLight => 'Claro';

  @override
  String get appearanceDark => 'Escuro';

  @override
  String deltaUp(String value) {
    return 'Alta de $value';
  }

  @override
  String deltaDown(String value) {
    return 'Queda de $value';
  }

  @override
  String deltaFlat(String value) {
    return 'Sem alteração ($value)';
  }

  @override
  String get deltaNoBase => 'Sem valor de comparação';

  @override
  String splitSemantics(String rc, String ad) {
    return 'RevenueCat $rc, AdMob $ad';
  }

  @override
  String get comparisonUnavailable => 'Comparação indisponível';

  @override
  String get periodDays7 => 'Últimos 7 dias';

  @override
  String get tabOverview => 'Visão geral';

  @override
  String metaUpdated(String time) {
    return 'Atualizado $time';
  }

  @override
  String metaStale(String time) {
    return 'Desatualizado · em $time';
  }

  @override
  String metaOffline(String time) {
    return 'Offline · em $time';
  }

  @override
  String get metaUpdating => 'Atualizando …';

  @override
  String get cardToday => 'Hoje';

  @override
  String get cardYesterday => 'Ontem';

  @override
  String get cardThisMonth => 'Este mês';

  @override
  String get cardThisYear => 'Este ano';

  @override
  String get cardLastYear => 'Ano passado';

  @override
  String get cmpSameWeekday => 'vs. mesmo dia sem. passada';

  @override
  String get cmpPrev7 => 'vs. 7 dias anteriores';

  @override
  String get cmpPrevMonthSame => 'vs. mesmo período mês anterior';

  @override
  String get cmpPrevMonth => 'vs. mês anterior';

  @override
  String get cmpPrevYearSame => 'vs. mesmo período ano anterior';

  @override
  String get cmpPrevYear => 'vs. ano anterior';

  @override
  String get sectionPeriods => 'Períodos';

  @override
  String todayAsOf(String time) {
    return 'Às $time';
  }

  @override
  String otherCurrencyPurchases(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+ $count compras em outras moedas',
      one: '+ 1 compra em outra moeda',
    );
    return '$_temp0';
  }

  @override
  String get overviewInfoTitle => 'Sobre estes números';

  @override
  String todayTzShort(String tz) {
    return 'Dia do AdMob em $tz';
  }

  @override
  String get kpiCurrent => 'Atual';

  @override
  String get kpiCurrentGross => 'Atual · bruto';

  @override
  String kpiDataUntil(String date) {
    return 'Dados até $date';
  }

  @override
  String get windowLast28 => 'Últimos 28 dias';

  @override
  String get windowArpu30 => 'ARPU de 30 dias';

  @override
  String get kpiLoadError => 'Não foi possível carregar';

  @override
  String get legendPeriod => 'Período';

  @override
  String get previousPeriod => 'Período anterior';

  @override
  String get statSum => 'Soma';

  @override
  String statAverage(String unit) {
    return 'Média por $unit';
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
  String get compareLabel => 'Comparação';

  @override
  String get filterAllProducts => 'Todos os produtos';

  @override
  String filterChipValue(String name, String value) {
    return '$name: $value';
  }

  @override
  String relMinutes(int n) {
    return 'há $n min';
  }

  @override
  String relHours(int n) {
    return 'há $n h';
  }

  @override
  String relDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'há $n dias', one: 'há 1 dia');
    return '$_temp0';
  }

  @override
  String get txFilterStatus => 'Status';

  @override
  String get filterAllStatuses => 'Todos os status';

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
  String get tabAnalysis => 'Análise';

  @override
  String adTodayProvisional(String tz) {
    return 'Provisório · horário da conta $tz';
  }

  @override
  String get metricClicks => 'Cliques';

  @override
  String get metricMatched => 'Solicitações correspondidas';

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
    return '$app: $amount, $share da receita';
  }

  @override
  String get settingsDataSources => 'Fontes de dados';

  @override
  String get settingsPresentation => 'Exibição';

  @override
  String get settingsSecurity => 'Segurança';

  @override
  String get settingsData => 'Dados';

  @override
  String get customersOpen => 'Clientes';

  @override
  String get customersTitle => 'Clientes';

  @override
  String get customerStateActive => 'Ativo';

  @override
  String get customerStateCancelled => 'Cancelado – ainda ativo';

  @override
  String get customerStateBillingIssue => 'Problema de pagamento';

  @override
  String get customerStatePaused => 'Pausado';

  @override
  String get customerStateExpired => 'Expirado';

  @override
  String get customerStateOneTime => 'Apenas compra única';

  @override
  String get customerTrial => 'Teste';

  @override
  String get customerWithAccess => 'com acesso';

  @override
  String get customerWithoutAccess => 'sem acesso';

  @override
  String get customerEndingSoon => 'Termina em 7 dias';

  @override
  String get customerReasonVoluntary => 'voluntário';

  @override
  String get customerReasonBillingError => 'falha de pagamento';

  @override
  String get customerReasonUnknown => 'motivo desconhecido';

  @override
  String customerExpiredReason(String reason) {
    return 'Expirado – $reason';
  }

  @override
  String customerUntil(String date) {
    return 'até $date';
  }

  @override
  String customersLoading(String done, String total) {
    return 'Carregando clientes: $done de $total';
  }

  @override
  String get customersLoadingHint => 'Os números aparecem quando todos os clientes pagantes forem verificados.';

  @override
  String get customersEmpty => 'Nenhum cliente corresponde a esses filtros.';

  @override
  String get customerFilterState => 'Status';

  @override
  String get customerFilterAllStates => 'Todos os status';

  @override
  String get customerSort => 'Ordenar';

  @override
  String get customerSortRevenue => 'Receita';

  @override
  String get customerSortActiveTime => 'Tempo ativo';

  @override
  String get customerSortLastPurchase => 'Última compra';

  @override
  String get customerSortEndsAt => 'Próximo vencimento';

  @override
  String get customerSearchHint => 'Buscar ID do cliente';

  @override
  String customersCount(String count) {
    return '$count clientes';
  }

  @override
  String customerFilterReason(String reason) {
    return 'Encerrado: $reason';
  }

  @override
  String customerFilterActive(String range) {
    return 'Tempo ativo: $range';
  }

  @override
  String get customerFilterClear => 'Remover filtro';

  @override
  String customerDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count dias', one: '1 dia');
    return '$_temp0';
  }

  @override
  String customerMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count meses', one: '1 mês');
    return '$_temp0';
  }

  @override
  String get customersReasonsTitle => 'Por que as assinaturas terminaram';

  @override
  String get customersActiveTitle => 'Tempo ativo dos clientes';

  @override
  String get customerBucketUnder1 => '< 1 mês';

  @override
  String get customerBucket1to3 => '1–3 meses';

  @override
  String get customerBucket3to12 => '3–12 meses';

  @override
  String get customerBucketOver12 => '> 12 meses';

  @override
  String get customerWindow30 => '30 dias';

  @override
  String get customerWindow90 => '90 dias';

  @override
  String get customerWindow12m => '12 meses';

  @override
  String get customerDetailTitle => 'Cliente';

  @override
  String get customerIdLabel => 'ID do cliente';

  @override
  String get customerCopyId => 'Copiar ID do cliente';

  @override
  String get customerIdCopied => 'ID do cliente copiado';

  @override
  String get customerStatus => 'Status';

  @override
  String get customerActiveTime => 'Tempo ativo';

  @override
  String get customerRevenue => 'Receita';

  @override
  String get customerRenewals => 'Renovações';

  @override
  String get customerSince => 'Cliente desde';

  @override
  String get customerEndsAt => 'Termina';

  @override
  String get customerCancelledAt => 'Cancelado em';

  @override
  String get customerTimeline => 'Linha do tempo';

  @override
  String get customerSectionSubscription => 'Assinatura';

  @override
  String get customerSectionUsage => 'Uso';

  @override
  String get customerLastOpened => 'Última abertura';

  @override
  String get customerLastSeenCountry => 'Visto pela última vez em';

  @override
  String get customerStoreCountry => 'País (loja)';

  @override
  String get customerAppVersion => 'Versão do app';

  @override
  String get customerUsageAsOf => 'Atualizado em';

  @override
  String get customerUsageLoading => 'Carregando';

  @override
  String get customerUsageFailed => 'Não foi possível carregar os dados de uso';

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
    return '$product encerrado';
  }

  @override
  String timelineCancelled(String reason) {
    return 'Cancelado ($reason)';
  }

  @override
  String get timelineUncancelled => 'Cancelamento revertido';

  @override
  String timelineExpired(String reason) {
    return 'Expirado ($reason)';
  }

  @override
  String get timelineBillingIssue => 'Problema de pagamento';

  @override
  String timelineProductChange(String from, String to) {
    return 'Mudou de $from para $to';
  }

  @override
  String get timelinePaused => 'Pausado';

  @override
  String get customerOpenDashboard => 'Abrir no RevenueCat';

  @override
  String get customerDashboardDemo => 'Indisponível no modo demo';

  @override
  String get customerDashboardFailed => 'Não foi possível abrir o navegador';

  @override
  String get txShowCustomer => 'Ver cliente';

  @override
  String customerRowSemantics(String id, String state, String product, String store, String time, String revenue) {
    return '$id, $state, $product, $store, ativo por $time, receita $revenue';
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
  String get rcAddProject => 'Adicionar projeto';

  @override
  String get rcAddAnotherProject => 'Adicionar outro projeto';

  @override
  String get rcReplaceKey => 'Substituir chave';

  @override
  String get rcEnterKey => 'Inserir chave';

  @override
  String get rcKeyDeveloper =>
      'Esta é uma chave de desenvolvedor. O RevenueWatch precisa de uma chave de API secreta (v2) por projeto.';

  @override
  String get rcKeyOtherProject => 'Esta chave pertence a outro projeto. Nada foi salvo.';

  @override
  String get rcRemoveProject => 'Remover';

  @override
  String rcRemoveProjectTitle(String project) {
    return 'Remover $project?';
  }

  @override
  String get rcRemoveProjectBody =>
      'A chave, o ícone, as métricas, as transações e os clientes deste projeto serão excluídos deste dispositivo. Os outros projetos não mudam.';

  @override
  String rcProjectCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count projetos', one: '1 projeto');
    return '$_temp0';
  }

  @override
  String get filterAllProjects => 'Todos os projetos';

  @override
  String get perProject => 'por projeto';

  @override
  String withoutProjects(String projects) {
    return 'sem o projeto $projects';
  }

  @override
  String staleProjects(String projects) {
    return 'Desatualizado: $projects';
  }

  @override
  String txProjectsPending(String projects) {
    return 'Ainda em verificação: $projects';
  }

  @override
  String get filterNeedsProject => 'Loja, país e produto só podem ser filtrados para um único projeto.';

  @override
  String approxValue(String value) {
    return 'aprox. $value';
  }

  @override
  String get deltaUnchanged => 'sem alteração';

  @override
  String get cmpSameTime => 'vs. semana passada, mesmo horário';

  @override
  String deltaApproxSemantics(String change, String comparison) {
    return '$change, aproximado, $comparison';
  }

  @override
  String get todayApproxHint =>
      'A comparação de hoje é uma aproximação: considera o mesmo dia da semana passada até o horário do valor exibido.';

  @override
  String get todayApproxAdHint =>
      'O valor de comparação do AdMob é calculado proporcionalmente ao horário, porque o AdMob não fornece valores por hora.';

  @override
  String get overviewBasis => 'Receita na visão geral';

  @override
  String overviewBasisInfo(String basis) {
    return 'Parte do RevenueCat: $basis';
  }

  @override
  String lastWeekUntil(String time) {
    return 'Semana passada até $time';
  }

  @override
  String get lastWeekFullDay => 'Semana passada, dia inteiro';

  @override
  String get comparisonValue => 'Valor de comparação';

  @override
  String get sectionFromIndex => 'Segundo o índice de transações';

  @override
  String get indexIncompleteHint => 'incompleto – o histórico de transações ainda não foi totalmente verificado';

  @override
  String get countNewPurchases => 'Novas compras';

  @override
  String get countRenewals => 'Renovações';

  @override
  String get countOneTime => 'Compras avulsas';

  @override
  String get countOther => 'Outras compras';

  @override
  String get countRefunded => 'Reembolsadas';

  @override
  String get sectionTopProducts => 'Produtos com maior receita';

  @override
  String get sectionByProject => 'Por projeto';

  @override
  String get sectionLatestPurchases => 'Últimas compras de hoje';

  @override
  String get noPurchasesToday => 'Ainda não há compras hoje';
}
