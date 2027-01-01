import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../../../../core/database/app_database.dart';
import '../../../../../core/l10n/l10n.dart';
import '../../../../../shared/theme/sc_colors.dart';
import '../../../../../shared/theme/sc_tokens.dart';
import '../../../../../shared/widgets/app_icons.dart';
import '../../../../../shared/widgets/auto_fit_text.dart';
import '../../../../../shared/widgets/tarjeta_base.dart';
import '../../../../../shared/widgets/tonal_badge.dart';

/// Tarjeta Hero de Perfil con foto en grande en medio, decoración radial,
/// nombre destacado, país y moneda principal.
class ProfileHeroCard extends StatelessWidget {
  const ProfileHeroCard({
    super.key,
    required this.profile,
    required this.onPickPhoto,
    required this.onEditProfile,
  });

  final UserProfile profile;
  final VoidCallback onPickPhoto;
  final VoidCallback onEditProfile;

  @override
  Widget build(BuildContext context) {
    final ScColors c = context.sc;
    final bool hasAvatar = profile.avatarPath != null && File(profile.avatarPath!).existsSync();
    final String initial = profile.name.isNotEmpty
        ? profile.name.characters.first.toUpperCase()
        : 'U';
    final String pais = context.tc.paises[profile.countryCode] ?? profile.countryCode;

    return TarjetaBase(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(ScSpace.l + 2),
      child: Row(
        children: <Widget>[
          Semantics(
            button: true,
            label: context.l10n.perfilChangePhoto,
            excludeSemantics: true,
            child: GestureDetector(
              onTap: onPickPhoto,
              child: SizedBox.square(
                dimension: 84,
                child: Stack(
                  children: <Widget>[
                    Container(
                      width: 84,
                      height: 84,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: c.isFlat ? c.bg2 : c.soft,
                        border: Border.all(
                          color: c.isFlat ? c.line2 : c.accent.withValues(alpha: 0.6),
                          width: 2,
                        ),
                        image: hasAvatar
                            ? DecorationImage(
                                image: ResizeImage(
                                  FileImage(File(profile.avatarPath!)),
                                  width: 256,
                                ),
                                fit: BoxFit.cover,
                              )
                            : null,
                      ),
                      alignment: Alignment.center,
                      child: hasAvatar
                          ? null
                          : Text(
                              initial,
                              style: context.type.metricL.copyWith(
                                color: c.isFlat ? c.text : c.accent,
                              ),
                            ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: c.isFlat ? c.text : c.accent,
                          shape: BoxShape.circle,
                          border: Border.all(color: c.bg2, width: 2.5),
                        ),
                        child: Icon(
                          Icons.camera_alt_rounded,
                          size: 14,
                          color: c.isFlat ? c.bg : c.ink,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: ScSpace.l + 2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                AutoFitText(profile.name, maxLines: 2, style: context.text.displaySmall!),
                const SizedBox(height: ScSpace.xs),
                Text(pais, style: context.type.caption),
                const SizedBox(height: ScSpace.s),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TonalBadge(
                    icon: Icons.payments_outlined,
                    label: context.tc.monedas[profile.baseCurrency] ?? profile.baseCurrency,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: context.l10n.perfilEditarPerfil,
            onPressed: onEditProfile,
            icon: Icon(AppIcons.edit, color: c.text2),
          ),
        ],
      ),
    );
  }
}
