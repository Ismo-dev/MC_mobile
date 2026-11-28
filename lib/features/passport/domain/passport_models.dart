enum Sexe {
  femme('FEMME', 'Femme'),
  homme('HOMME', 'Homme');

  const Sexe(this.apiCode, this.label);
  final String apiCode;
  final String label;

  /// Valeurs API provisoires. null si absent ou inconnu.
  static Sexe? fromApi(String? v) {
    for (final s in Sexe.values) {
      if (s.apiCode == v) return s;
    }
    return null;
  }
}

enum Disponibilite {
  disponible('DISPONIBLE', 'Disponible'),
  bientot('EN_APPRENTISSAGE', 'Bientôt disponible'),
  indisponible('NON_DISPONIBLE', 'Indisponible');

  const Disponibilite(this.apiCode, this.label);
  final String apiCode;
  final String label;

  /// Valeurs API provisoires (à confirmer). Valeur inconnue -> disponible.
  static Disponibilite fromApi(String? v) => Disponibilite.values.firstWhere(
    (d) => d.apiCode == v,
    orElse: () => Disponibilite.disponible,
  );
}

class Region {
  const Region({required this.id, required this.nom});
  final String id;
  final String nom;

  factory Region.fromJson(Map<String, dynamic> j) =>
      Region(id: j['id'] as String, nom: j['nom'] as String);

  @override
  bool operator ==(Object other) => other is Region && other.id == id;
  @override
  int get hashCode => id.hashCode;
}

class Commune {
  const Commune({
    required this.id,
    required this.nom,
    required this.regionId,
    required this.regionNom,
  });
  final String id;
  final String nom;
  final String regionId;
  final String regionNom;

  String get fullLabel => '$nom, $regionNom';

  factory Commune.fromJson(Map<String, dynamic> j) => Commune(
    id: j['id'] as String,
    nom: j['nom'] as String,
    regionId: j['regionId'] as String,
    regionNom: j['regionNom'] as String,
  );

  @override
  bool operator ==(Object other) => other is Commune && other.id == id;
  @override
  int get hashCode => id.hashCode;
}

/// Profil métier du citoyen (le compte technique « Utilisateur » n'est pas exposé ici).
class Citoyen {
  const Citoyen({
    required this.id,
    required this.nom,
    required this.prenom,
    required this.codePasseport,
    required this.disponibilite,
    this.sexe,
    this.photoUrl,
    this.commune,
    this.quartierId,
    this.quartierNom,
    this.paysResidence,
    this.diaspora = false,
    this.territoireInterventionId,
    this.territoireInterventionNom,
    this.prestationsLocales = false,
  });

  final String id;
  final String nom;
  final String prenom;
  final Sexe? sexe;
  final String? photoUrl;
  final String codePasseport;
  final Disponibilite disponibilite;
  final Commune? commune;

  /// Quartier (ville) ou village (campagne) dans la commune.
  final String? quartierId;
  final String? quartierNom;

  /// Diaspora (v2.0 §2.3) : pays de résidence ISO (« FR »…), null = Mali.
  final String? paysResidence;
  final bool diaspora;

  /// Diaspora : région ou District du Mali où la personne peut intervenir.
  final String? territoireInterventionId;
  final String? territoireInterventionNom;

  /// « Disponible pour prestations locales » : visible dans la recherche de proximité et joignable directement.
  final bool prestationsLocales;

  String get nomComplet => '$prenom $nom';

  Citoyen copyWith({
    String? nom,
    String? prenom,
    Sexe? sexe,
    String? photoUrl,
    bool clearPhoto = false,
    Disponibilite? disponibilite,
    Commune? commune,
    String? quartierId,
    String? quartierNom,
    String? paysResidence,
    bool? diaspora,
    String? territoireInterventionId,
    String? territoireInterventionNom,
    bool? prestationsLocales,
  }) => Citoyen(
    id: id,
    nom: nom ?? this.nom,
    prenom: prenom ?? this.prenom,
    codePasseport: codePasseport,
    disponibilite: disponibilite ?? this.disponibilite,
    sexe: sexe ?? this.sexe,
    photoUrl: clearPhoto ? null : (photoUrl ?? this.photoUrl),
    commune: commune ?? this.commune,
    quartierId: quartierId ?? this.quartierId,
    quartierNom: quartierNom ?? this.quartierNom,
    paysResidence: paysResidence ?? this.paysResidence,
    diaspora: diaspora ?? this.diaspora,
    territoireInterventionId:
        territoireInterventionId ?? this.territoireInterventionId,
    territoireInterventionNom:
        territoireInterventionNom ?? this.territoireInterventionNom,
    prestationsLocales: prestationsLocales ?? this.prestationsLocales,
  );

  factory Citoyen.fromJson(Map<String, dynamic> j) => Citoyen(
    id: j['id'] as String,
    nom: j['nom'] as String,
    prenom: j['prenom'] as String,
    sexe: Sexe.fromApi(j['sexe'] as String?),
    photoUrl: j['photoUrl'] as String?,
    codePasseport: j['codePasseport'] as String,
    disponibilite: Disponibilite.fromApi(j['disponibilite'] as String?),
    commune: j['commune'] == null
        ? null
        : Commune.fromJson(j['commune'] as Map<String, dynamic>),
    quartierId: j['quartierVillageId'] as String?,
    quartierNom: j['quartierVillageNom'] as String?,
    paysResidence: j['paysResidence'] as String?,
    diaspora: j['diaspora'] == true,
    territoireInterventionId: j['territoireInterventionId'] as String?,
    territoireInterventionNom: j['territoireInterventionNom'] as String?,
    prestationsLocales: j['prestationsLocales'] == true,
  );
}

/// Quartier (en ville) ou village (en campagne) d'une commune.
class QuartierVillage {
  const QuartierVillage({
    required this.id,
    required this.nom,
    this.village = false,
    this.enAttente = false,
  });
  final String id;
  final String nom;
  final bool village;

  /// Proposé par un citoyen, pas encore vérifié par l'administration.
  final bool enAttente;

  factory QuartierVillage.fromJson(Map<String, dynamic> j) => QuartierVillage(
    id: j['id'] as String,
    nom: j['nom'] as String,
    village: j['type'] == 'VILLAGE',
    enAttente: j['statut'] != null && j['statut'] != 'VALIDE',
  );

  @override
  bool operator ==(Object other) => other is QuartierVillage && other.id == id;
  @override
  int get hashCode => id.hashCode;
}
