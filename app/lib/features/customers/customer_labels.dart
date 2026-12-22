/// Beschriftungen und Farben der Kundensicht. Farben sind nie die einzige
/// Information: jeder Zustand steht zusätzlich als Text da (5.3, 5.6).
library;

import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../data/customers_dao.dart';
import '../../domain/customers.dart';
import '../../l10n/generated/app_localizations.dart';

String customerStateLabel(AppLocalizations l, CustomerState s) => switch (s) {
  CustomerState.active => l.customerStateActive,
  CustomerState.cancelled => l.customerStateCancelled,
  CustomerState.billingIssue => l.customerStateBillingIssue,
  CustomerState.paused => l.customerStatePaused,
  CustomerState.expired => l.customerStateExpired,
  CustomerState.oneTime => l.customerStateOneTime,
};

String expiryReasonLabel(AppLocalizations l, ExpiryReason r) => switch (r) {
  ExpiryReason.voluntary => l.customerReasonVoluntary,
  ExpiryReason.billingError => l.customerReasonBillingError,
  ExpiryReason.unknown => l.customerReasonUnknown,
};

String activeBucketLabel(AppLocalizations l, ActiveBucket b) => switch (b) {
  ActiveBucket.underOneMonth => l.customerBucketUnder1,
  ActiveBucket.oneToThree => l.customerBucket1to3,
  ActiveBucket.threeToTwelve => l.customerBucket3to12,
  ActiveBucket.overTwelve => l.customerBucketOver12,
};

/// Ausführlicher Zustand: „Abgelaufen – Zahlungsfehler“, „Zahlungsproblem
/// (ohne Zugang)“, Testphase als Zusatz.
String customerStateDetail(
  AppLocalizations l,
  CustomerState s, {
  ExpiryReason? reason,
  bool trial = false,
  bool billingWithAccess = false,
}) {
  final base = switch (s) {
    CustomerState.expired => l.customerExpiredReason(expiryReasonLabel(l, reason ?? ExpiryReason.unknown)),
    CustomerState.billingIssue =>
      '${l.customerStateBillingIssue} (${billingWithAccess ? l.customerWithAccess : l.customerWithoutAccess})',
    _ => customerStateLabel(l, s),
  };
  return trial ? '$base · ${l.customerTrial}' : base;
}

/// Aktive Zeit: unter zwei Monaten in Tagen, sonst in Monaten (30 Tage).
String activeTimeLabel(AppLocalizations l, int days) => days < 60 ? l.customerDays(days) : l.customerMonths(days ~/ 30);

/// Umsatz eines Kunden ohne Umrechnung: Berichtswährung, Fremdwährungen als „+ …“.
String customerRevenueLabel(AppLocalizations l, Formatters f, CustomerRevenue r, String reportCurrency) {
  final others = [for (final e in r.other.entries) f.currency(e.value, e.key)];
  if (r.report == null && others.isNotEmpty) return others.join(' + ');
  return [f.currency(r.report ?? 0, reportCurrency), for (final o in others) l.otherCurrencyPlus(o)].join(' ');
}

/// Akzentfarbe eines Zustands (nur zusätzlich zum Text).
Color customerStateColor(RwColors c, CustomerState s) => switch (s) {
  CustomerState.active => c.upText,
  CustomerState.cancelled => const Color(0xFFE0A100),
  CustomerState.billingIssue => c.downText,
  CustomerState.paused => c.text2,
  CustomerState.expired => c.text3,
  CustomerState.oneTime => c.rcText,
};

/// Kleiner Zustandsindikator: Punkt in der Zustandsfarbe plus Text.
class CustomerStateLabel extends StatelessWidget {
  const CustomerStateLabel(this.text, this.state, {super.key, this.fontSize = 12.5, this.maxLines = 1});
  final String text;
  final CustomerState state;
  final double fontSize;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final rw = context.rw;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: customerStateColor(rw, state), shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            text,
            maxLines: maxLines,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: fontSize, color: rw.text2),
          ),
        ),
      ],
    );
  }
}
