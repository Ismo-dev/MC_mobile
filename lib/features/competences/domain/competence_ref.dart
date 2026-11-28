import 'package:mlc_mobile/features/competences/domain/citoyen_competence.dart';

/// Compétence du référentiel national (ce que le citoyen peut choisir d'ajouter).
/// [parcoursPossibles] : secteurs par lesquels elle peut s'acquérir (ex. la science
/// des données ne s'apprend que dans le secteur formel).
class CompetenceRef {
  const CompetenceRef({
    required this.id,
    required this.nom,
    this.secteurNom,
    this.metierNom,
    this.parcoursPossibles = Parcours.values,
    this.code,
    this.estMetier = false,
  });
  final String id;
  final String nom;
  final String? secteurNom;
  final String? metierNom;
  final List<Parcours> parcoursPossibles;

  /// Code officiel DOME (ex. 12020105), absent pour le référentiel provisoire.
  final String? code;

  /// Métier / emploi (niveau 4) plutôt que compétence opérationnelle (niveau 5).
  final bool estMetier;

  /// Nœud du DOME (recherche) : la branche donne le secteur, le niveau 4 le métier.
  factory CompetenceRef.fromDome(Map<String, dynamic> j) {
    final chemin = (j['chemin'] as List? ?? const []).whereType<Map>().toList();
    String? nomAuNiveau(int n) => chemin
        .where((e) => e['niveau'] == n)
        .map((e) => e['nom']?.toString())
        .firstOrNull;
    final niveau = j['niveau'] is num ? (j['niveau'] as num).toInt() : 5;
    return CompetenceRef(
      id: j['id'] as String,
      nom: j['nom'] as String,
      code: j['code'] as String?,
      secteurNom: nomAuNiveau(1),
      metierNom: niveau == 5 ? nomAuNiveau(4) : null,
      estMetier: niveau == 4,
      parcoursPossibles: Parcours.listFromApi(j['parcoursPossibles']),
    );
  }

  factory CompetenceRef.fromJson(Map<String, dynamic> j) => CompetenceRef(
    id: j['id'] as String,
    nom: j['nom'] as String,
    secteurNom: j['secteurNom'] as String?,
    metierNom: j['metierNom'] as String?,
    parcoursPossibles: Parcours.listFromApi(j['parcoursPossibles']),
  );
}
