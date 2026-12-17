/// Unterer Abstand scrollender Seiten im Tab (app-shell „Schwebende
/// Navigation“): Banner und Navigation liegen als Dock über dem Inhalt, die
/// Shell meldet ihre Höhe als unteres `MediaQuery.padding`. So scrollt der
/// Inhalt unter der halbtransparenten Navigation weiter, und der letzte
/// Inhalt bleibt oberhalb des Docks erreichbar.
library;

import 'package:flutter/widgets.dart';

double dockPadding(BuildContext context) => MediaQuery.paddingOf(context).bottom + 24;

/// Listenabstand mit Dock unten.
EdgeInsets dockListPadding(BuildContext context, {double h = 16, double top = 0}) =>
    EdgeInsets.fromLTRB(h, top, h, dockPadding(context));
