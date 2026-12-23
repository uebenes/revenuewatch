/// Einbezogene RevenueCat-Projekte (revenuecat-connection „Mehrere Projekte
/// mit je einem Key“): Status, Reihenfolge und Ableitung des Quellstatus.
library;

/// Verbindungszustand einer Quelle.
enum SourceStatus {
  /// Weder verbunden noch historische Daten.
  none,

  /// Verbunden und nutzbar.
  connected,

  /// Zugang ungültig/widerrufen: keine automatischen Abrufe, Daten veraltet.
  reauthRequired,

  /// Getrennt, Daten als historischer Stand behalten.
  historical,
}

/// Ein einbezogenes Projekt. Der Key selbst liegt nur im sicheren Speicher.
class IncludedProject {
  const IncludedProject({
    required this.id,
    required this.name,
    this.maskedKey = '',
    this.status = SourceStatus.connected,
    this.iconUrl,
    this.iconUrlLarge,
    this.lastListedAt,
  });

  final String id;
  final String name;

  /// Maskierter Key für die Anzeige.
  final String maskedKey;
  final SourceStatus status;
  final String? iconUrl;
  final String? iconUrlLarge;

  /// Letzter erfolgreicher Abruf von Name und Icon-URL.
  final DateTime? lastListedAt;

  /// Abrufe erlaubt (gültiger Key).
  bool get usable => status == SourceStatus.connected;

  IncludedProject copyWith({
    String? name,
    String? maskedKey,
    SourceStatus? status,
    String? Function()? iconUrl,
    String? Function()? iconUrlLarge,
    DateTime? lastListedAt,
  }) => IncludedProject(
    id: id,
    name: name ?? this.name,
    maskedKey: maskedKey ?? this.maskedKey,
    status: status ?? this.status,
    iconUrl: iconUrl == null ? this.iconUrl : iconUrl(),
    iconUrlLarge: iconUrlLarge == null ? this.iconUrlLarge : iconUrlLarge(),
    lastListedAt: lastListedAt ?? this.lastListedAt,
  );

  @override
  bool operator ==(Object other) =>
      other is IncludedProject &&
      other.id == id &&
      other.name == name &&
      other.maskedKey == maskedKey &&
      other.status == status &&
      other.iconUrl == iconUrl &&
      other.iconUrlLarge == iconUrlLarge &&
      other.lastListedAt == lastListedAt;

  @override
  int get hashCode => Object.hash(id, name, maskedKey, status, iconUrl, iconUrlLarge, lastListedAt);
}

/// Reihenfolge überall: Name ohne Groß-/Kleinschreibung, dann Projekt-ID.
int compareProjects(IncludedProject a, IncludedProject b) {
  final byName = a.name.toLowerCase().compareTo(b.name.toLowerCase());
  return byName != 0 ? byName : a.id.compareTo(b.id);
}

/// Kopie von [projects] in der Anzeigereihenfolge.
List<IncludedProject> sortedProjects(Iterable<IncludedProject> projects) => [...projects]..sort(compareProjects);

/// Status der Quelle RevenueCat aus den Projekten: verbunden, sobald ein
/// Projekt es ist; sonst „Key ungültig“, sonst historisch.
SourceStatus deriveRcStatus(Iterable<IncludedProject> projects) {
  if (projects.isEmpty) return SourceStatus.none;
  for (final s in [SourceStatus.connected, SourceStatus.reauthRequired]) {
    if (projects.any((p) => p.status == s)) return s;
  }
  return SourceStatus.historical;
}

/// Kennung der Projektliste für Beobachter: ändert sich mit Projekten, Keys
/// und Status, nicht mit Name oder Icon.
String projectsSignature(Iterable<IncludedProject> projects) =>
    [for (final p in projects) '${p.id}|${p.maskedKey}|${p.status.name}'].join('\n');
