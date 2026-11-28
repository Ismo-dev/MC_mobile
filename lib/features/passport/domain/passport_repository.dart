import 'package:mlc_mobile/core/media/picked_media.dart';
import 'package:mlc_mobile/features/passport/domain/passport_models.dart';

abstract interface class PassportRepository {
  /// Citoyen connecté.
  Future<Citoyen> getMine();

  /// Lève ValidationFailure si nom ou prénom est vide.
  Future<Citoyen> updateProfile({
    required String nom,
    required String prenom,
    Sexe? sexe,
  });

  Future<Citoyen> updateCommune(String communeId);

  /// Quartiers et villages connus d'une commune.
  Future<List<QuartierVillage>> listQuartiers(String communeId);

  /// Propose un quartier ou village absent de la liste (vérifié ensuite par l'administration).
  Future<QuartierVillage> proposerQuartier(
    String communeId, {
    required String nom,
    required bool village,
  });

  Future<Citoyen> updateQuartier(String quartierId);

  /// Diaspora : [paysResidence] ISO (« ML » = au Mali) et région d'intervention au Mali.
  Future<Citoyen> updateDiaspora({
    required String paysResidence,
    String? territoireInterventionId,
  });

  Future<Citoyen> updatePrestationsLocales(bool value);
  Future<Citoyen> updateAvailability(Disponibilite value);

  /// Envoi de la photo de profil avec progression (0..1).
  Future<Citoyen> updatePhoto(
    PickedMedia media, {
    void Function(double progress)? onProgress,
  });

  /// Retire la photo de profil (le passeport retrouve l'avatar par défaut).
  Future<Citoyen> removePhoto();

  Future<List<Region>> listRegions();
  Future<List<Commune>> listCommunes(String regionId);

  /// Commune de référence la plus proche d'une position, ou null si aucune n'est assez proche.
  /// Utilisé à l'inscription pour pré-remplir le formulaire ; la position n'est pas conservée.
  Future<Commune?> detecterCommune(double latitude, double longitude);
}
