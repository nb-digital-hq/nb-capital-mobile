import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/database/app_database.dart';
import '../../../core/datos.dart';
import '../../../core/dominio/categorias.dart';
import '../../../core/dominio/perfil.dart';
import '../../../core/l10n/l10n.dart';
import '../../../shared/capital/dias_de_pago.dart';
import '../../../shared/capital/formulario.dart';
import '../../../shared/capital/iconos.dart';
import '../../../shared/capital/piezas.dart';
import '../../../shared/theme/sc_tokens.dart';
import '../../../shared/widgets/section_head.dart';
import '../../../shared/widgets/sheet.dart';
import '../../../shared/widgets/sub_header.dart';
import '../../../shared/widgets/tarjeta_base.dart';
import '../../../shared/widgets/top_bar.dart';
import '../application/profile_service.dart';
import 'widgets/perfil/profile_hero_card.dart';

/// Perfil: quién eres, cómo se cuenta tu dinero y tus categorías.
class PerfilYoScreen extends ConsumerStatefulWidget {
  const PerfilYoScreen({super.key});

  @override
  ConsumerState<PerfilYoScreen> createState() => _PerfilYoScreenState();
}

class _PerfilYoScreenState extends ConsumerState<PerfilYoScreen> {
  String _vista = 'dinero';

  AppDatabase get _db => ref.read(appDatabaseProvider);

  Future<void> _elegirFoto() async {
    final AppLocalizations l10n = context.l10n;
    try {
      final XFile? image = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 600,
        maxHeight: 600,
        imageQuality: 85,
      );
      if (image == null) return;
      await ref.read(profileServiceProvider).saveAvatar(image.path);
      if (mounted) avisar(context, l10n.perfilPhotoUpdated);
    } on Exception catch (e) {
      if (mounted) avisar(context, l10n.perfilPhotoError('$e'));
    }
  }

  Future<void> _foto(UserProfile p) async {
    if (p.avatarPath == null) return _elegirFoto();
    final bool? cambiar = await mostrarHojaMenu<bool>(
      context,
      builder: (BuildContext c) => Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          ListTile(
            leading: const Icon(Icons.image_outlined),
            title: Text(c.l10n.perfilChangePhoto),
            onTap: () => Navigator.of(c).pop(true),
          ),
          ListTile(
            leading: const Icon(Icons.delete_outline_rounded),
            title: Text(c.l10n.capQuitarFoto),
            onTap: () => Navigator.of(c).pop(false),
          ),
        ],
      ),
    );
    if (cambiar == null) return;
    cambiar ? await _elegirFoto() : await ref.read(profileServiceProvider).quitarFoto();
  }

  Future<void> _nombre(UserProfile p) {
    String nombre = p.name;
    return mostrarFormulario(
      context,
      titulo: context.l10n.perfilEditarPerfil,
      listo: () => nombre.trim().isNotEmpty,
      campos: (BuildContext context, StateSetter cambiar) => <Widget>[
        CampoTexto(
          etiqueta: context.tc.bienvenida.nombre,
          valor: nombre,
          foco: true,
          maximo: AppConstants.maxProfileNameLength,
          mayusculas: TextCapitalization.words,
          alCambiar: (String v) => cambiar(() => nombre = v),
        ),
      ],
      alGuardar: () => _db.cambiarPerfil(nombre: nombre),
    );
  }

  Future<void> _diasDePago(UserProfile p) {
    Set<int> dias = diasDePago(p).toSet();
    return mostrarFormulario(
      context,
      titulo: context.tc.bienvenida.diasDePago,
      campos: (BuildContext context, StateSetter cambiar) => <Widget>[
        Text(context.tc.bienvenida.nominaSub, style: context.type.caption),
        CampoDiasDePago(dias: dias, alCambiar: (Set<int> d) => cambiar(() => dias = d)),
      ],
      alGuardar: () => _db.cambiarPerfil(dias: dias.toList()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final TextosCapitalPerfil t = context.tc.perfil;
    final UserProfile? p = ref.watch(perfilProvider).value;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.only(bottom: ScSpace.bottomInset),
          children: <Widget>[
            SubHeader(
              title: context.l10n.perfilTitle,
              trailing: TopBarAction(
                icon: Icons.settings_outlined,
                tooltip: context.l10n.perfilSettings,
                onPressed: () => unawaited(context.push('/ajustes')),
              ),
            ),
            if (p != null) ...<Widget>[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: ScSpace.gutter),
                child: ProfileHeroCard(
                  profile: p,
                  onPickPhoto: () => unawaited(_foto(p)),
                  onEditProfile: () => unawaited(_nombre(p)),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, ScSpace.l, 16, 6),
                child: Segmentos<String>(
                  opciones: t.pestanas,
                  valor: _vista,
                  alElegir: (String v) => setState(() => _vista = v),
                ),
              ),
              if (_vista == 'dinero') ..._dinero(context, p) else const _Categorias(),
            ],
          ],
        ),
      ),
    );
  }

  List<Widget> _dinero(BuildContext context, UserProfile p) {
    final TextosCapital tc = context.tc;
    final TextosCapitalPerfil t = tc.perfil;
    final List<int> dias = diasDePago(p);
    return <Widget>[
      SectionHead(title: t.paisMoneda),
      TarjetaBase(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            CampoOpcion<String>(
              etiqueta: tc.bienvenida.pais,
              opciones: tc.paises,
              valor: p.countryCode,
              alElegir: (String v) =>
                  unawaited(intentar(context, () => _db.cambiarPerfil(pais: v))),
            ),
            const SizedBox(height: ScSpace.l),
            CampoOpcion<String>(
              etiqueta: tc.bienvenida.moneda,
              opciones: <String, String>{
                for (final MapEntry<String, String> m in tc.monedas.entries)
                  m.key: '${m.key} · ${m.value}',
              },
              valor: p.baseCurrency,
              alElegir: (String v) =>
                  unawaited(intentar(context, () => _db.cambiarPerfil(moneda: v))),
            ),
            const SizedBox(height: 10),
            Text(t.monedaAyuda, style: context.type.caption),
          ],
        ),
      ),
      SectionHead(title: tc.bienvenida.nomina),
      TarjetaFilas(
        filas: <Widget>[
          FilaDinero(
            icono: Icons.event_available_outlined,
            titulo: tc.bienvenida.diasDePago,
            detalle: dias.isEmpty ? context.l10n.capSinDiasDePago : dias.join(' · '),
            alTocar: () => unawaited(_diasDePago(p)),
          ),
          FilaDinero(
            icono: Icons.shield_outlined,
            titulo: tc.panel.colchon,
            detalle: tc.panel.colchonMeta(p.emergencyMonthsGoal),
            alTocar: () async {
              final (int,)? v = await elegirDe<int>(
                context,
                titulo: t.colchon,
                valor: p.emergencyMonthsGoal,
                opciones: <int, String>{for (int n = 1; n <= 24; n++) n: tc.comun.meses(n)},
              );
              if (v == null || !context.mounted) return;
              await intentar(context, () => _db.cambiarPerfil(mesesColchon: v.$1));
            },
          ),
        ],
      ),
      TarjetaBase(
        child: CampoInterruptor(
          etiqueta: t.discretos,
          ayuda: context.l10n.capDiscretosAyuda,
          valor: p.discreetNotifications,
          alCambiar: (bool v) =>
              unawaited(intentar(context, () => _db.cambiarPerfil(avisosDiscretos: v))),
        ),
      ),
    ];
  }
}

class _Categorias extends ConsumerStatefulWidget {
  const _Categorias();

  @override
  ConsumerState<_Categorias> createState() => _CategoriasState();
}

class _CategoriasState extends ConsumerState<_Categorias> {
  String _tipo = 'expense';
  bool _archivadas = false;

  @override
  Widget build(BuildContext context) {
    final TextosCapitalPerfil t = context.tc.perfil;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Nota(t.categoriasSub),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
          child: Segmentos<String>(
            opciones: t.tiposCategoria,
            valor: _tipo,
            alElegir: (String v) => setState(() => _tipo = v),
          ),
        ),
        Leido<List<CategoriaConUso>>(
          categoriasProvider,
          builder: (BuildContext context, List<CategoriaConUso> todas) {
            final List<Categoria> suyas = <Categoria>[
              for (final CategoriaConUso c in todas)
                if (c.fila.kind == _tipo) c.fila,
            ];
            final List<Categoria> filas = suyas
                .where((Categoria c) => _archivadas || !c.archived)
                .toList();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                TarjetaFilas(
                  filas: <Widget>[
                    FilaDinero(
                      icono: Icons.add_rounded,
                      titulo: t.nuevaCategoria,
                      alTocar: () => unawaited(_form(context, null)),
                    ),
                    for (final Categoria c in filas)
                      FilaDinero(
                        icono: iconoDe(c.icon),
                        titulo: c.name,
                        detalle: c.archived ? t.archivadas : null,
                        alTocar: () => unawaited(_form(context, c)),
                      ),
                  ],
                ),
                if (suyas.any((Categoria c) => c.archived))
                  TarjetaBase(
                    child: CampoInterruptor(
                      etiqueta: t.archivadas,
                      valor: _archivadas,
                      alCambiar: (bool v) => setState(() => _archivadas = v),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }

  Future<void> _form(BuildContext context, Categoria? c) {
    final AppDatabase db = ref.read(appDatabaseProvider);
    final TextosCapital tc = context.tc;
    String nombre = c?.name ?? '';
    String icono = c?.icon ?? 'etiqueta';
    return mostrarFormulario(
      context,
      titulo: c == null ? tc.perfil.nuevaCategoria : tc.perfil.editarCategoria,
      listo: () => nombre.trim().isNotEmpty,
      campos: (BuildContext context, StateSetter cambiar) => <Widget>[
        CampoTexto(
          etiqueta: tc.comun.nombre,
          valor: nombre,
          foco: c == null,
          maximo: 40,
          alCambiar: (String v) => cambiar(() => nombre = v),
        ),
        CampoIcono(valor: icono, alElegir: (String v) => cambiar(() => icono = v)),
      ],
      alGuardar: () =>
          db.guardarCategoria(nombre: nombre, tipo: c?.kind ?? _tipo, icono: icono, id: c?.id),
      // Las de fábrica se renombran, pero no se archivan: hay cálculos que cuentan con ellas.
      textoEliminar: c == null ? null : (c.archived ? tc.comun.desarchivar : tc.comun.archivar),
      alEliminar: c == null || c.systemKey != null
          ? null
          : () => db.archivarCategoria(c.id, !c.archived),
    );
  }
}
