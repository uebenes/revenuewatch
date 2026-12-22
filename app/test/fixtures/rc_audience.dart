/// Antworten von `POST /audiences/actions/preview` nach der Live-Prüfung vom
/// 22.12.2026 (audience-based-payer-sync, Spike). Struktur echt, Werte
/// synthetisch; die E-Mail-Adresse dient Tests der Datenminimierung (D7).
library;

const fixtureEmail = 'kunde.mit.adresse@example.com';

Map<String, Object?> audienceMember(
  String id, {
  String status = 'active',
  double? totalSpent = 9.9681,
  String? email,
  int firstSeen = 1766318820000,
  int lastSeen = 1766404000000,
}) => {
  'object': 'audience_member',
  'app_user_id': id,
  'app_uuid': 'bc5fe9bf',
  'currency': 'EUR',
  'email': email,
  'first_seen_at': firstSeen,
  'last_seen_at': lastSeen,
  'latest_product_name': 'premium_monthly',
  'status': status,
  'total_spent': totalSpent,
};

/// Preview-Antwort; [total] standardmäßig die Zahl der gelieferten Kunden.
Map<String, Object?> audiencePreviewReply(List<Map<String, Object?>> sample, {int? total, bool approx = false}) => {
  'object': 'audience_preview',
  'stats': {
    'active_subscriptions': sample.where((m) => m['status'] == 'active').length,
    'active_trials': 0,
    'currency': 'EUR',
    'is_approximate': approx,
    'total_customers': total ?? sample.length,
    'total_revenue': 123.45,
  },
  'customer_sample': sample,
};
