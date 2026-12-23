/// Bausteine für RevenueCat-Projekte: Avatar (Icon oder Initialen), Namen
/// fehlender bzw. veralteter Projekte und Statuszeilen je Projekt.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/errors.dart';
import '../../core/logo.dart';
import '../../core/theme.dart';
import '../../domain/rc_projects.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../sources/demo/demo_generator.dart' show demoIconUrl;
import '../settings/connection_pages.dart';
import 'chips.dart';
import 'common_widgets.dart';
import 'info_sheet.dart';
import 'rw_icons.dart';

/// Farben der Platzhalter: gedeckt, mit weißer Schrift lesbar und verschieden
/// von den Quell- und Ereignisfarben.
const projectPalette = [
  Color(0xFF8A5A2B),
  Color(0xFF5B6B2E),
  Color(0xFF2F4F6F),
  Color(0xFF6B3A5B),
  Color(0xFF3F5D50),
  Color(0xFF54433A),
  Color(0xFF4A4A68),
  Color(0xFF7A4A48),
];

/// Feste Farbe eines Projekts; hängt nur von der Projekt-ID ab.
Color projectColor(String projectId) {
  var h = 0x811c9dc5;
  for (final c in projectId.codeUnits) {
    h = ((h ^ c) * 0x01000193) & 0xffffffff;
  }
  return projectPalette[h % projectPalette.length];
}

/// Höchstens zwei Initialen: Anfangsbuchstaben der ersten beiden Wörter.
String projectInitials(String name) {
  final words = name.split(RegExp(r'[\s._\-/]+')).where((w) => w.isNotEmpty).take(2);
  return words.map((w) => w.characters.first.toUpperCase()).join();
}

/// Projekt-Icon aus dem lokalen Speicher, sonst Initialen auf fester Farbe.
class ProjectAvatar extends ConsumerWidget {
  const ProjectAvatar(this.project, {super.key, this.size = 20, this.large = false});

  final IncludedProject project;
  final double size;

  /// Große Icon-Variante verwenden.
  final bool large;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final url = large ? project.iconUrlLarge ?? project.iconUrl : project.iconUrl ?? project.iconUrlLarge;
    final demo = url == demoIconUrl;
    final file = url == null || demo ? null : ref.watch(projectIconProvider((id: project.id, url: url))).value;
    final placeholder = ColoredBox(
      key: const ValueKey('project-initials'),
      color: projectColor(project.id),
      child: Center(
        child: Text(
          projectInitials(project.name),
          textScaler: TextScaler.noScaling,
          style: TextStyle(color: Colors.white, fontSize: size * 0.42, fontWeight: FontWeight.w700, height: 1),
        ),
      ),
    );
    return Semantics(
      label: project.name,
      image: true,
      excludeSemantics: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.24),
        child: SizedBox.square(
          dimension: size,
          child: demo
              ? ColoredBox(
                  key: const ValueKey('project-icon'),
                  color: const Color(0xFF22222A),
                  child: Center(child: LogoMark(size: size * 0.8)),
                )
              : file == null
              ? placeholder
              : Image.file(
                  file,
                  key: const ValueKey('project-icon'),
                  fit: BoxFit.cover,
                  cacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).ceil(),
                  gaplessPlayback: true,
                  errorBuilder: (_, _, _) => placeholder,
                ),
        ),
      ),
    );
  }
}

/// Auswahl eines Projekts; `(id: null)` = alle ([all] nennt die Beschriftung,
/// null = nicht wählbar). Liefert null bei Abbruch.
Future<({String? id})?> showProjectPicker(
  BuildContext context,
  List<IncludedProject> projects,
  String? current, {
  required String? all,
}) => showRwSheet<({String? id})>(
  context,
  builder: (c) {
    final rw = c.rw;
    Widget option(String? id, String label, Widget? leading) => ListTile(
      key: ValueKey('project-option-${id ?? 'all'}'),
      contentPadding: EdgeInsets.zero,
      leading: leading,
      title: Text(label, style: TextStyle(color: rw.text)),
      trailing: id == current ? Icon(Icons.check_rounded, color: rw.rcText) : null,
      onTap: () => Navigator.of(c).pop((id: id)),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetHeader(title: AppLocalizations.of(c).project),
        if (all != null) option(null, all, null),
        for (final p in projects) option(p.id, p.name, ExcludeSemantics(child: ProjectAvatar(p, size: 28))),
      ],
    );
  },
);

/// Projekt-Chip einer Filterzeile.
class ProjectFilterChip extends StatelessWidget {
  const ProjectFilterChip({super.key, required this.projects, required this.selected, required this.onChanged});
  final List<IncludedProject> projects;

  /// Projekt-ID; null = alle.
  final String? selected;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = projects.where((x) => x.id == selected).firstOrNull;
    return RwChip(
      label: p == null ? l.project : p.name,
      semanticsLabel: p == null ? l.project : l.filterChipValue(l.project, p.name),
      leading: p == null ? null : ProjectAvatar(p, size: 20),
      selected: p != null,
      accent: ChipAccent.rc,
      dropdown: true,
      onTap: () async {
        final r = await showProjectPicker(context, projects, p?.id, all: l.filterAllProjects);
        if (r != null && r.id != p?.id) onChanged(r.id);
      },
    );
  }
}

/// Symbol am Anfang einer Listenzeile: Bei mehreren Projekten groß das Icon
/// des Projekts mit dem Store als kleiner Plakette oben links, sonst der Store.
class RowSymbol extends StatelessWidget {
  const RowSymbol({super.key, required this.store, this.project});
  final IconData store;

  /// null = nur ein Projekt einbezogen.
  final IncludedProject? project;

  static const double size = 38;

  @override
  Widget build(BuildContext context) {
    final rw = context.rw;
    final p = project;
    if (p == null) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: rw.chip, borderRadius: BorderRadius.circular(10)),
        child: Icon(store, size: 21, color: rw.text),
      );
    }
    final scheme = Theme.of(context).colorScheme;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        ProjectAvatar(p, key: const ValueKey('row-project'), size: size, large: true),
        Positioned(
          left: -5,
          top: -5,
          child: Container(
            key: const ValueKey('row-store'),
            width: 19,
            height: 19,
            // Deckend, damit der Store auf jedem Projekt-Icon lesbar bleibt.
            decoration: BoxDecoration(
              color: Color.alphaBlend(rw.chip, scheme.surface),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: rw.text3, width: 0.5),
            ),
            child: Icon(store, size: 13, color: rw.text),
          ),
        ),
      ],
    );
  }
}

/// Icon und Name eines Projekts nebeneinander.
class ProjectLabel extends StatelessWidget {
  const ProjectLabel(this.project, {super.key, this.size = 24, this.style});
  final IncludedProject project;
  final double size;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      ExcludeSemantics(
        child: ProjectAvatar(project, size: size, large: size > 32),
      ),
      const SizedBox(width: 8),
      Flexible(child: Text(project.name, style: style)),
    ],
  );
}

/// Namen der Projekte [ids] in der Anzeigereihenfolge.
String projectNames(Iterable<IncludedProject> projects, Iterable<String> ids) {
  final set = ids.toSet();
  return [
    for (final p in projects)
      if (set.contains(p.id)) p.name,
  ].join(', ');
}

/// „ohne Projekt B“; null, wenn keines fehlt oder nur ein Projekt einbezogen ist.
String? withoutProjectsText(AppLocalizations l, List<IncludedProject> projects, Iterable<String> missing) {
  if (projects.length < 2) return null;
  final names = projectNames(projects, missing);
  return names.isEmpty ? null : l.withoutProjects(names);
}

/// Projekte, deren gespeicherter Stand nicht mehr aktualisiert werden konnte:
/// ohne gültigen Key oder mit fehlgeschlagenem letzten Abruf.
Set<String> staleProjectIds(
  List<IncludedProject> projects, {
  required Iterable<String> withData,
  Map<String, SourceException> errors = const {},
}) {
  if (projects.length < 2) return const {};
  final data = withData.toSet();
  return {
    for (final p in projects)
      if (data.contains(p.id) && (!p.usable || errors.containsKey(p.id))) p.id,
  };
}

/// Statuszeilen für Projekte ohne gültigen Key bzw. mit historischem Stand,
/// bei mehreren Projekten mit Namen; „Erneut verbinden“ ersetzt den Key.
class ProjectStatusLines extends ConsumerWidget {
  const ProjectStatusLines({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(demoModeProvider)) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    final rw = context.rw;
    final projects = ref.watch(settingsProvider.select((s) => s.rcProjects));
    String text(IncludedProject p, String status) => projects.length < 2 ? status : '${p.name}: $status';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final p in projects)
          if (p.status == SourceStatus.reauthRequired)
            StatusLine(
              key: ValueKey('project-reauth-${p.id}'),
              icon: RwIcons.linkOff,
              color: rw.downText,
              text: text(p, l.rcReauth),
              action: TextButton(
                onPressed: () => openRcConnect(context, replace: p),
                child: Text(l.reconnect),
              ),
            )
          else if (p.status == SourceStatus.historical)
            StatusLine(
              key: ValueKey('project-historical-${p.id}'),
              icon: RwIcons.schedule,
              text: text(p, l.historicalBadge),
            ),
      ],
    );
  }
}
