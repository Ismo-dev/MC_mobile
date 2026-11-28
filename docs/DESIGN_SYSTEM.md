# Design system MaliCompétences (mobile)

Style **« clair et épuré »**. Il garde la charte : vert `#0E4B36`, or `#C09427`, logo `assets/svg/logo.svg`, polices **Fraunces** (titres, chiffres) et **Plus Jakarta Sans** (interface), embarquées dans `assets/fonts`.

L'interface est posée sur un **fond blanc**. Le vert et l'or sont des accents. Ils ne remplissent jamais de grands bandeaux.

## Règles

- **Fond blanc**. `AppColors.mist` (gris très clair, légèrement vert) sert aux champs, aux puces et aux zones groupées.
- **Une seule grande surface verte par accueil** : la `CarteVedette` (carte du passeport, chiffres de l'espace).
- **Titres** :
  - Grand titre serif dans la page (`PageHeading`). Il remonte dans la barre quand on fait défiler.
  - Les sections utilisent un titre sans empattement, en gras (`SectionHeader`).
- **Champs** :
  - Le libellé est au-dessus du champ (`FieldLabel`), toujours visible.
  - Le fond est gris clair, sans contour. Le contour devient vert au focus et rouge en cas d'erreur.
- **Boutons** : 54 dp de haut, rayon 14. Le bouton principal est vert ; le secondaire est blanc avec un trait fin.
- **Cartes** : blanches, avec un trait très fin et une ombre légère (`AppShadow.card`).
- **Puces** : pilules gris clair. Une fois choisies, elles passent en vert plein avec un texte blanc.
- **Navigation** :
  - Barre flottante en capsule (`AppNavBar`, avec `extendBody: true` dans le shell).
  - Le bouton retour est rond, sur fond gris clair.
- **Or** :
  - Il sert aux accents : barres de progression, sur-titres, pastilles.
  - Le texte or utilise `AppColors.goldDeep` (contraste 5,2:1).
- **Rouge** : erreurs et rejets uniquement.
- **La couleur n'est jamais seule** : un statut a toujours un libellé (`StatusBadge`, `StampBadge`, `StatusPanel`).
- **Taille et lisibilité** : zones tactiles d'au moins 48 dp, texte courant en 15-16 px.
- **États à prévoir sur chaque écran** :
  - chargement (`SkeletonCard`) ;
  - erreur avec « Réessayer » (`ErrorView`) ;
  - liste vide avec une action (`EmptyView`) ;
  - succès (snackbar).
- **Animations** : courtes (`AppMotion`), coupées si le téléphone demande moins d'animations.
- **Tablette** : le contenu est centré (`AppSpace.inset(context)`, colonne de 640 dp).

## Jetons (`lib/app/theme/`)

| Fichier | Contenu |
|---|---|
| `app_colors.dart` | palette : `green`, `gold`, `goldDeep`, `mist`, `surface` (blanc), `border`, `muted`… |
| `app_typography.dart` | échelle typographique (Fraunces / Plus Jakarta Sans) |
| `app_theme.dart` | thème Material 3 et `AppRadius`. Il couvre : boutons, champs sans contour, puces, barre de titre avec retour rond, feuilles. |
| `app_tokens.dart` | `AppSpace` (grille de 4 dp), `AppIconSize`, `AppMotion`, `AppShadow` |

## Composants (`lib/core/widgets/`)

| Composant | Usage |
|---|---|
| `AppPage`, `PageHeading`, `SliverBody`, `BottomActionBar` | Gabarit d'écran : barre fine, grand titre dans la page, action principale fixe en bas. |
| `RoundBackButton`, `RoundIconButton` | Boutons ronds d'en-tête (retour, modifier, notifications avec pastille). |
| `TitreBarre`, `PillTabBar` | Barre à titre serif (écrans à onglets ou à liste) ; onglets en pilule. |
| `EspaceAccueil`, `AccueilEnTete` | Accueil d'un espace : avatar, salutation, nom, cloche, puis le contenu. |
| `CarteVedette`, `ChiffresVedette` | Carte vert profond mise en avant, chiffres clés en blanc. |
| `ActionsRapides`, `ActionRapide` | Rangée d'actions rondes avec libellé, sur les accueils. |
| `FactsCard`, `Fact` | Fiche de faits en deux colonnes (dates, lieu, type…). |
| `StatusPanel` | État d'une fiche (validée, en attente, refusée) : icône, titre, explication. |
| `MenuSuppression` | Menu « ⋯ » d'en-tête avec une action destructrice. |
| `FormScaffold` | Formulaire standard (champs et bouton d'envoi fixe). |
| `AppButton` | Variantes `primary`, `secondary`, `tonal`, `ghost`, `danger` ; options `dense` et `expand` ; état de chargement. |
| `AppCard` | Variantes `plain` (ombre légère), `soft` (gris clair), `elevated`, `outline`. |
| `AppListTile`, `AppListGroup` | Lignes de réglages et de navigation dans une carte. |
| `StampBadge`, `StatusBadge` | Pilules de statut ; elles gardent leur largeur naturelle. |
| `AppTextField`, `FieldLabel`, `OtpField`, `ChoiceSheetField`, `DateField`, `StepIndicator` | Saisie, code à 6 chiffres, choix en feuille, date, étapes. |
| `InfoBanner`, `FormErrorBanner` | Messages en bandeau, annoncés aux lecteurs d'écran. |
| `AppAvatar`, `AppLogo` | Photo ou initiales ; logo officiel. |
| `Reveal` | Apparition douce et décalée des éléments d'une liste. |
| `PaginatedListView` | Liste paginée avec en-tête, état vide avec action, silhouettes. |

Composants métier partagés :

- `CompetenceCard`, `EtatBadge` (les 6 états de la v2.0) ;
- `PreuveTile`, `ValidationTile`, `ExperienceTile` (pavé de l'année de début) ;
- `OpportuniteCard`, `NotificationTile`, `RelationTile` ;
- `RegionCommuneFields` ;
- `BesoinCard`, `CorrespondanceCard`.

## Captures d'écran (outil de conception)

```bash
flutter test test/_captures/captures_test.dart --dart-define=OUT=/tmp/captures
# un seul écran : --dart-define=ONLY=home
```

- **Polices et format** : les écrans sont rendus avec les vraies polices sur un téléphone de 360 dp. Ceux marqués `*` dans `test/_captures/screens.dart` le sont aussi sur une tablette.
- **Données** : `test/_captures/fake_api.dart` est un faux serveur qui fournit des données réalistes à tous les écrans (citoyen, administration, évaluateur, centre).
- **Sans `OUT`** : le banc ne s'exécute pas, il n'alourdit donc pas `flutter test`.

## Accueil selon le rôle

`HomeScreen` choisit l'accueil selon le rôle :

- citoyen ;
- organisation (`OrganisationHomeScreen`) ;
- agent de terrain (`AgentHomeScreen`) ;
- administration (`AdminHomeScreen`) ;
- administration de centre (évaluateurs du centre).

Tous ces accueils sont bâtis sur `EspaceAccueil` et `CarteVedette`.
