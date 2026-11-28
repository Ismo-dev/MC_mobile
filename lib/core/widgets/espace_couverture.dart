import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';

/// Salutation selon l'heure (accueils de tous les espaces).
String salutation() {
  final h = DateTime.now().hour;
  return h < 12 ? 'Bonjour' : (h < 18 ? 'Bon après-midi' : 'Bonsoir');
}

/// En-tête d'un accueil, sur fond blanc : [leading] (avatar), salutation, nom, [trailing] (cloche).
class AccueilEnTete extends StatelessWidget {
  const AccueilEnTete({
    super.key,
    required this.titre,
    this.leading,
    this.trailing,
    this.surTitre,
  });
  final String titre;
  final String? surTitre;
  final Widget? leading;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Row(
      children: [
        if (leading != null) ...[leading!, const SizedBox(width: AppSpace.sm)],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                surTitre ?? salutation(),
                style: text.bodyMedium?.copyWith(color: AppColors.muted),
              ),
              Text(
                titre,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.headlineSmall,
              ),
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}

/// Accueil d'un espace (citoyen, organisation, agent, administration) : en-tête clair,
/// puis le contenu en une colonne. Fond blanc, tirer pour actualiser.
class EspaceAccueil extends StatelessWidget {
  const EspaceAccueil({
    super.key,
    required this.titre,
    required this.children,
    this.couverture,
    this.onRefresh,
    this.trailing,
    this.leading,
    this.surTitre,
  });

  final String titre;
  final String? surTitre;

  /// Bloc mis en avant sous l'en-tête (carte du passeport, chiffres de l'espace...).
  final Widget? couverture;
  final List<Widget> children;
  final Future<void> Function()? onRefresh;
  final Widget? trailing;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final inset = AppSpace.inset(context);
    final scroll = CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(
            inset,
            MediaQuery.paddingOf(context).top + AppSpace.md,
            inset,
            0,
          ),
          sliver: SliverList.list(
            children: [
              AccueilEnTete(
                titre: titre,
                surTitre: surTitre,
                leading: leading,
                trailing: trailing,
              ),
              if (couverture != null) ...[
                const SizedBox(height: AppSpace.lg),
                couverture!,
              ],
            ],
          ),
        ),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(
            inset,
            AppSpace.lg,
            inset,
            AppSpace.xxl + 72,
          ),
          sliver: SliverList.list(children: children),
        ),
      ],
    );
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        body: onRefresh == null
            ? scroll
            : RefreshIndicator(
                color: AppColors.green,
                onRefresh: onRefresh!,
                child: scroll,
              ),
      ),
    );
  }
}

/// Carte vert profond mise en avant en haut d'un accueil (la seule grande surface verte de l'écran).
class CarteVedette extends StatelessWidget {
  const CarteVedette({
    super.key,
    required this.child,
    this.onTap,
    this.semanticLabel,
  });
  final Widget child;
  final VoidCallback? onTap;
  final String? semanticLabel;
  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(24);
    return Semantics(
      container: true,
      button: onTap != null,
      label: semanticLabel,
      child: Material(
        color: AppColors.green,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Stack(
            children: [
              // Deux cercles très discrets : relief sans motif chargé.
              Positioned(
                right: -40,
                top: -60,
                child: _Cercle(size: 180, alpha: .07),
              ),
              Positioned(
                right: 40,
                bottom: -70,
                child: _Cercle(size: 140, alpha: .05),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpace.lg - 4),
                child: DefaultTextStyle.merge(
                  style: const TextStyle(color: Colors.white),
                  child: child,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Cercle extends StatelessWidget {
  const _Cercle({required this.size, required this.alpha});
  final double size;
  final double alpha;
  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: Colors.white.withValues(alpha: alpha),
    ),
  );
}

/// Action rapide d'un accueil : pastille ronde gris clair et libellé court dessous.
class ActionRapide extends StatelessWidget {
  const ActionRapide({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    excludeSemantics: true,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpace.xs),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.mist,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(icon, color: AppColors.green, size: 24),
            ),
            const SizedBox(height: AppSpace.xs),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(height: 1.25),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Rangée d'actions rapides de largeurs égales.
class ActionsRapides extends StatelessWidget {
  const ActionsRapides({super.key, required this.actions});
  final List<ActionRapide> actions;
  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [for (final a in actions) Expanded(child: a)],
  );
}

/// Chiffres clés posés sur une [CarteVedette] : valeur serif blanche, libellé dessous.
class ChiffresVedette extends StatelessWidget {
  const ChiffresVedette({
    super.key,
    required this.titre,
    required this.chiffres,
    this.colonnes,
  });
  final String titre;
  final List<(String valeur, String libelle)> chiffres;

  /// Nombre de chiffres par ligne (par défaut : tous sur une ligne).
  final int? colonnes;
  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          titre.toUpperCase(),
          style: text.labelSmall?.copyWith(
            color: AppColors.gold,
            letterSpacing: 1.3,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpace.md),
        for (
          var debut = 0;
          debut < chiffres.length;
          debut += colonnes ?? chiffres.length
        ) ...[
          if (debut > 0) const SizedBox(height: AppSpace.md),
          _ligne(
            context,
            chiffres.sublist(
              debut,
              (debut + (colonnes ?? chiffres.length)).clamp(0, chiffres.length),
            ),
          ),
        ],
      ],
    );
  }
}

Widget _ligne(BuildContext context, List<(String, String)> chiffres) {
  final text = Theme.of(context).textTheme;
  return Row(
    children: [
      for (var i = 0; i < chiffres.length; i++) ...[
        if (i > 0)
          Container(
            width: 1,
            height: 40,
            margin: const EdgeInsets.symmetric(horizontal: AppSpace.md),
            color: Colors.white.withValues(alpha: .16),
          ),
        Expanded(
          child: Semantics(
            label: '${chiffres[i].$1} ${chiffres[i].$2}',
            excludeSemantics: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  chiffres[i].$1,
                  style: text.headlineMedium?.copyWith(color: Colors.white),
                ),
                Text(
                  chiffres[i].$2,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.labelMedium?.copyWith(
                    color: Colors.white.withValues(alpha: .75),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ],
  );
}
