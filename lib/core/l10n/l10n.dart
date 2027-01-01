import 'package:flutter/widgets.dart';

import 'generated/app_localizations.dart';
import 'textos_capital.dart';

export 'generated/app_localizations.dart';
export 'textos_capital.dart';

extension AppLocalizationsX on BuildContext {
  /// Textos localizados de la app (plantilla: `lib/core/l10n/arb/app_es.arb`).
  AppLocalizations get l10n => AppLocalizations.of(this);

  /// Textos de los módulos de dinero, los mismos del escritorio.
  TextosCapital get tc => textosDe(Localizations.localeOf(this).languageCode);
}

TextosCapital textosDe(String idioma) => switch (idioma) {
  'en' => textosEn,
  'pt' => textosPt,
  _ => textosEs,
};
