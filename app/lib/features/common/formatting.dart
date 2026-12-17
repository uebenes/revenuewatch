/// Formatierer passend zum App-Locale des Kontexts.
library;

import 'package:flutter/widgets.dart';

import '../../core/format.dart';
import '../../core/locale.dart';

Formatters formattersOf(BuildContext context) => Formatters(intlLocaleName(Localizations.localeOf(context)));
