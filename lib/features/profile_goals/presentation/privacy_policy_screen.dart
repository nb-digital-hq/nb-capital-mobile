import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../shared/theme/sc_colors.dart';
import '../../../shared/theme/sc_theme.dart';
import '../../../shared/theme/sc_tokens.dart';
import '../../../shared/widgets/sub_header.dart';
import '../../../shared/widgets/tarjeta_base.dart';

/// Política de privacidad: qué se guarda, dónde y qué sale del teléfono.
class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  static List<({String title, String body})> _sections(AppLocalizations l10n) =>
      <({String title, String body})>[
        (title: l10n.privacyTodoSeQuedaEnTu, body: l10n.capPrivTodoAqui),
        (title: l10n.capPrivBancosTitulo, body: l10n.capPrivBancos),
        (title: l10n.capPrivCamaraTitulo, body: l10n.capPrivCamara),
        (title: l10n.capPrivInternetTitulo, body: l10n.capPrivInternet),
        (title: l10n.capPrivOrdenadorTitulo, body: l10n.capPrivOrdenador),
        (title: l10n.capPrivHubTitulo, body: l10n.capPrivHub),
        (title: l10n.capAvisos, body: l10n.capPrivAvisos),
        (title: l10n.privacyTuDecides, body: l10n.capPrivDecides),
      ];

  @override
  Widget build(BuildContext context) {
    final ScColors c = context.sc;
    final AppLocalizations l10n = context.l10n;
    final List<({String title, String body})> sections = _sections(l10n);
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: ListView.builder(
          padding: const EdgeInsets.only(bottom: ScSpace.xl),
          itemCount: sections.length + 1,
          itemBuilder: (BuildContext context, int index) {
            if (index == 0) return SubHeader(title: l10n.privacyTitle, fallbackRoute: '/ajustes');
            final ({String title, String body}) section = sections[index - 1];
            return TarjetaBase(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    section.title,
                    style: TextStyle(
                      fontFamily: ScFonts.display,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: c.text,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    section.body,
                    style: TextStyle(
                      fontFamily: ScFonts.ui,
                      fontSize: 13,
                      height: 1.4,
                      color: c.text2,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
