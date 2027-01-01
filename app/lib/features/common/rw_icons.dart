/// Symbole der App: Material Symbols Rounded wie im Mockup v2
/// (design.md Entscheidung 9), Apple- und Android-Symbole wie bisher.
library;

import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../core/theme.dart';
import '../../domain/transactions.dart';

abstract final class RwIcons {
  // Navigation
  static const overview = Symbols.space_dashboard_rounded;
  static const revenueCat = Symbols.autorenew_rounded;
  static const adMob = Symbols.ads_click_rounded;
  static const settings = Symbols.settings_rounded;

  // Kopf und Aktionen
  static const share = Symbols.ios_share_rounded;
  static const tune = Symbols.tune_rounded;
  static const back = Symbols.chevron_left_rounded;
  static const chevronRight = Symbols.chevron_right_rounded;
  static const expandMore = Symbols.expand_more_rounded;
  static const expandLess = Symbols.expand_less_rounded;
  static const info = Symbols.info_rounded;
  static const search = Symbols.search_rounded;
  static const close = Symbols.close_rounded;
  static const retry = Symbols.refresh_rounded;
  static const warning = Symbols.warning_rounded;
  static const error = Symbols.error_rounded;
  static const offline = Symbols.cloud_off_rounded;
  static const link = Symbols.link_rounded;
  static const linkOff = Symbols.link_off_rounded;
  static const schedule = Symbols.schedule_rounded;

  // Kennzahlkarten
  static const mrr = Symbols.autorenew_rounded;
  static const revenue = Symbols.payments_rounded;
  static const subscriptions = Symbols.card_membership_rounded;
  static const newCustomers = Symbols.person_add_rounded;
  static const activeCustomers = Symbols.group_rounded;
  static const churn = Symbols.trending_down_rounded;
  static const arpu = Symbols.person_rounded;

  // Stores
  static const android = Symbols.android_rounded;
  static const store = Symbols.storefront_rounded;

  // Einstellungen
  static const science = Symbols.science_rounded;
  static const contrast = Symbols.contrast_rounded;
  static const currency = Symbols.euro_rounded;
  static const calculate = Symbols.calculate_rounded;
  static const translate = Symbols.translate_rounded;
  static const sync = Symbols.sync_rounded;
  static const lock = Symbols.lock_rounded;
  static const premium = Symbols.workspace_premium_rounded;
  static const star = Symbols.star_rounded;
  static const mail = Symbols.mail_rounded;
  static const shield = Symbols.shield_rounded;
  static const description = Symbols.description_rounded;
  static const version = Symbols.info_rounded;
  static const delete = Symbols.delete_rounded;
  static const privacyOptions = Symbols.privacy_tip_rounded;

  // Ereignisse
  static const eventRenewal = Symbols.autorenew_rounded;
  static const eventInitial = Symbols.add_shopping_cart_rounded;
  static const eventOneTime = Symbols.shopping_bag_rounded;
  static const eventChange = Symbols.swap_horiz_rounded;
  static const eventRefund = Symbols.undo_rounded;
  static const eventUnknown = Symbols.help_rounded;
  static const lastOpened = Symbols.smartphone_rounded;
}

/// Ereignisfarbe je Typ (revenuecat-transactions „Ereignis-Kennzeichnung“):
/// Verlängerung grün, Erstkauf blau, Einmalkauf türkis, Produktwechsel pink,
/// Erstattung rot, unbekannt grau – nie Violett oder Amber.
EventColor eventColor(RwColors c, TxType t) => switch (t) {
  TxType.renewal => c.evGreen,
  TxType.initialPurchase => c.evBlue,
  TxType.nonRenewing => c.evCyan,
  TxType.productChange => c.evPink,
  TxType.refund => c.evRed,
  TxType.unknown => c.evGray,
};

IconData eventIcon(TxType t) => switch (t) {
  TxType.renewal => RwIcons.eventRenewal,
  TxType.initialPurchase => RwIcons.eventInitial,
  TxType.nonRenewing => RwIcons.eventOneTime,
  TxType.productChange => RwIcons.eventChange,
  TxType.refund => RwIcons.eventRefund,
  TxType.unknown => RwIcons.eventUnknown,
};

/// Ereignis-Pill: Symbol + Textlabel auf getönter Fläche in Ereignisfarbe.
class EventPill extends StatelessWidget {
  const EventPill({super.key, required this.type, required this.label});
  final TxType type;
  final String label;

  @override
  Widget build(BuildContext context) {
    final e = eventColor(context.rw, type);
    return Container(
      key: ValueKey('event-pill-${type.name}'),
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(color: e.fill.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(7)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(eventIcon(type), size: 13, color: e.text),
          const SizedBox(width: 3),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, letterSpacing: 0.3, color: e.text),
            ),
          ),
        ],
      ),
    );
  }
}
