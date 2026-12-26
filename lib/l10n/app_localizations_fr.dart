// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Chess Stats';

  @override
  String get appLogo => 'Logo Chess Stats';

  @override
  String statsTitle(String username) {
    return 'Chess Stats : $username';
  }

  @override
  String get enterUsername => 'Entrez votre nom d\'utilisateur Chess.com';

  @override
  String get search => 'Rechercher';

  @override
  String get searchHint => 'ex : Hikaru';

  @override
  String removeRecentPlayer(String username) {
    return 'Retirer $username de la liste';
  }

  @override
  String get refresh => 'Actualiser';

  @override
  String get retry => 'Réessayer';

  @override
  String get periodOneMonth => '1 mois';

  @override
  String get periodThreeMonths => '3 mois';

  @override
  String periodRange(String start, String end) {
    return 'du $start au $end';
  }

  @override
  String get switchToDarkMode => 'Passer en mode sombre';

  @override
  String get switchToLightMode => 'Passer en mode clair';

  @override
  String get errorFetchingStats =>
      'Erreur lors de la récupération des statistiques';

  @override
  String get playedOpenings => 'Ouvertures jouées';

  @override
  String get gamesPlayed => 'Parties jouées';

  @override
  String get wins => 'Victoires';

  @override
  String get losses => 'Défaites';

  @override
  String get draws => 'Matchs nuls';

  @override
  String get colorStats => 'Statistiques de victoire';

  @override
  String colorStatsComparedRatings(
      String name, String theirs, String mine, String timeClass) {
    return 'Classement en $timeClass : $theirs pour $name, $mine pour toi (médianes sur 3 mois).';
  }

  @override
  String colorStatsNamed(String name, String rates) {
    return '$name : $rates';
  }

  @override
  String colorStatsComparedHow(String name) {
    return 'Mêmes filtres pour $name, ouverture comprise. Vous n\'affrontez pas les mêmes adversaires : le taux de victoire ne dit pas qui est le plus fort.';
  }

  @override
  String get withWhite => 'Avec les blancs';

  @override
  String get withBlack => 'Avec les noirs';

  @override
  String get countryStats => 'Statistiques par pays';

  @override
  String played(int count) {
    return 'Parties jouées: $count';
  }

  @override
  String get countryRankColumn => '#';

  @override
  String get countryColumn => 'Pays';

  @override
  String get opponentsColumn => 'Adversaires';

  @override
  String get timeClassLabel => 'Cadence';

  @override
  String get timeClassAll => 'Toutes';

  @override
  String get timeClassBullet => 'Bullet';

  @override
  String get timeClassBlitz => 'Blitz';

  @override
  String get timeClassRapid => 'Rapide';

  @override
  String get noCountryData => 'Aucune partie pour cette cadence';

  @override
  String get countryStatsLoading => 'Recherche du pays de vos adversaires…';

  @override
  String get openingColumn => 'Ouverture';

  @override
  String get ratingEvolution => 'Évolution du classement';

  @override
  String get ratingCurrent => 'Classement actuel';

  @override
  String get ratingSincePeriodStart => 'depuis le début de la période';

  @override
  String get noRatingData => 'Aucune partie classée pour cette cadence';

  @override
  String countryResultRates(String win, String draw, String loss) {
    return 'V $win · N $draw · D $loss';
  }

  @override
  String get noLossData => 'Aucune défaite pour cette cadence';

  @override
  String lossCauseValue(int count, String percent) {
    return '$count ($percent)';
  }

  @override
  String get timeManagement => 'Gestion du temps sur les défaites';

  @override
  String get timeGapAverage =>
      'Lorsque vous perdez, voici votre écart de temps moyen avec l\'adversaire en fin de partie :';

  @override
  String get timeTimeout => 'Perdu au temps';

  @override
  String get timeBehind => 'En retard à la pendule';

  @override
  String get timeBalanced => 'Temps équilibré';

  @override
  String get timeAhead => 'En avance au temps';

  @override
  String get timeThresholdNote =>
      'Écart important : plus de 10 % du temps initial';

  @override
  String get drawStats => 'Parties nulles';

  @override
  String get noDrawData => 'Aucune partie nulle avec ces filtres';

  @override
  String drawTotal(int draws, int games, String percent) {
    String _temp0 = intl.Intl.pluralLogic(
      draws,
      locale: localeName,
      other: '$draws parties nulles',
      one: '1 partie nulle',
    );
    return '$_temp0 sur $games ($percent)';
  }

  @override
  String get drawRepetition => 'Répétition de coups';

  @override
  String get drawAgreement => 'Accord mutuel';

  @override
  String get drawStalemate => 'Pat';

  @override
  String get drawPlayerOutOfTime =>
      'À court de temps, mais l\'adversaire ne pouvait plus mater';

  @override
  String get drawOpponentOutOfTime =>
      'Adversaire à court de temps, mais sans matériel pour le mater';

  @override
  String get drawWinMissed => 'Victoires manquées';

  @override
  String get drawDefeatAvoided => 'Défaites évitées';

  @override
  String get drawBalanced => 'Nulles équilibrées';

  @override
  String get drawCausesTitle => 'Raisons';

  @override
  String get drawBalanceTitle => 'Bilan';

  @override
  String get drawBalanceNote =>
      'Selon la position en fin de partie : gagnante à partir de 75 % de chances de gain, perdante à 25 % ou moins.';

  @override
  String drawBalancePending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count parties nulles à juger…',
      one: '1 partie nulle à juger…',
    );
    return '$_temp0';
  }

  @override
  String drawBalanceUnknown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count parties nulles n\'ont pas pu être jugées',
      one: '1 partie nulle n\'a pas pu être jugée',
    );
    return '$_temp0';
  }

  @override
  String get drawInsufficientMaterial => 'Matériel insuffisant des deux côtés';

  @override
  String get drawFiftyMoves => 'Règle des 50 coups';

  @override
  String get drawOther => 'Autre raison';

  @override
  String get countryUnknown => 'Pays inconnu';

  @override
  String countryName(String code) {
    String _temp0 = intl.Intl.selectLogic(
      code,
      {
        'AD': 'Andorre',
        'AE': 'Émirats arabes unis',
        'AF': 'Afghanistan',
        'AG': 'Antigua-et-Barbuda',
        'AI': 'Anguilla',
        'AL': 'Albanie',
        'AM': 'Arménie',
        'AO': 'Angola',
        'AQ': 'Antarctique',
        'AR': 'Argentine',
        'AS': 'Samoa américaines',
        'AT': 'Autriche',
        'AU': 'Australie',
        'AW': 'Aruba',
        'AX': 'Îles Åland',
        'AZ': 'Azerbaïdjan',
        'BA': 'Bosnie-Herzégovine',
        'BB': 'Barbade',
        'BD': 'Bangladesh',
        'BE': 'Belgique',
        'BF': 'Burkina Faso',
        'BG': 'Bulgarie',
        'BH': 'Bahreïn',
        'BI': 'Burundi',
        'BJ': 'Bénin',
        'BL': 'Saint-Barthélemy',
        'BM': 'Bermudes',
        'BN': 'Brunei',
        'BO': 'Bolivie',
        'BQ': 'Pays-Bas caribéens',
        'BR': 'Brésil',
        'BS': 'Bahamas',
        'BT': 'Bhoutan',
        'BV': 'Île Bouvet',
        'BW': 'Botswana',
        'BY': 'Biélorussie',
        'BZ': 'Belize',
        'CA': 'Canada',
        'CC': 'Îles Cocos',
        'CD': 'République démocratique du Congo',
        'CF': 'République centrafricaine',
        'CG': 'Congo',
        'CH': 'Suisse',
        'CI': 'Côte d\'Ivoire',
        'CK': 'Îles Cook',
        'CL': 'Chili',
        'CM': 'Cameroun',
        'CN': 'Chine',
        'CO': 'Colombie',
        'CR': 'Costa Rica',
        'CU': 'Cuba',
        'CV': 'Cap-Vert',
        'CW': 'Curaçao',
        'CX': 'Île Christmas',
        'CY': 'Chypre',
        'CZ': 'Tchéquie',
        'DE': 'Allemagne',
        'DJ': 'Djibouti',
        'DK': 'Danemark',
        'DM': 'Dominique',
        'DO': 'République dominicaine',
        'DZ': 'Algérie',
        'EC': 'Équateur',
        'EE': 'Estonie',
        'EG': 'Égypte',
        'EH': 'Sahara occidental',
        'ER': 'Érythrée',
        'ES': 'Espagne',
        'ET': 'Éthiopie',
        'FI': 'Finlande',
        'FJ': 'Fidji',
        'FK': 'Îles Malouines',
        'FM': 'Micronésie',
        'FO': 'Îles Féroé',
        'FR': 'France',
        'GA': 'Gabon',
        'GB': 'Royaume-Uni',
        'GD': 'Grenade',
        'GE': 'Géorgie',
        'GF': 'Guyane',
        'GG': 'Guernesey',
        'GH': 'Ghana',
        'GI': 'Gibraltar',
        'GL': 'Groenland',
        'GM': 'Gambie',
        'GN': 'Guinée',
        'GP': 'Guadeloupe',
        'GQ': 'Guinée équatoriale',
        'GR': 'Grèce',
        'GS': 'Géorgie du Sud-et-les îles Sandwich du Sud',
        'GT': 'Guatemala',
        'GU': 'Guam',
        'GW': 'Guinée-Bissau',
        'GY': 'Guyana',
        'HK': 'Hong Kong',
        'HM': 'Îles Heard-et-MacDonald',
        'HN': 'Honduras',
        'HR': 'Croatie',
        'HT': 'Haïti',
        'HU': 'Hongrie',
        'ID': 'Indonésie',
        'IE': 'Irlande',
        'IL': 'Israël',
        'IM': 'Île de Man',
        'IN': 'Inde',
        'IO': 'Territoire britannique de l\'océan Indien',
        'IQ': 'Irak',
        'IR': 'Iran',
        'IS': 'Islande',
        'IT': 'Italie',
        'JE': 'Jersey',
        'JM': 'Jamaïque',
        'JO': 'Jordanie',
        'JP': 'Japon',
        'KE': 'Kenya',
        'KG': 'Kirghizistan',
        'KH': 'Cambodge',
        'KI': 'Kiribati',
        'KM': 'Comores',
        'KN': 'Saint-Christophe-et-Niévès',
        'KP': 'Corée du Nord',
        'KR': 'Corée du Sud',
        'KW': 'Koweït',
        'KY': 'Îles Caïmans',
        'KZ': 'Kazakhstan',
        'LA': 'Laos',
        'LB': 'Liban',
        'LC': 'Sainte-Lucie',
        'LI': 'Liechtenstein',
        'LK': 'Sri Lanka',
        'LR': 'Liberia',
        'LS': 'Lesotho',
        'LT': 'Lituanie',
        'LU': 'Luxembourg',
        'LV': 'Lettonie',
        'LY': 'Libye',
        'MA': 'Maroc',
        'MC': 'Monaco',
        'MD': 'Moldavie',
        'ME': 'Monténégro',
        'MF': 'Saint-Martin',
        'MG': 'Madagascar',
        'MH': 'Îles Marshall',
        'MK': 'Macédoine du Nord',
        'ML': 'Mali',
        'MM': 'Birmanie',
        'MN': 'Mongolie',
        'MO': 'Macao',
        'MP': 'Îles Mariannes du Nord',
        'MQ': 'Martinique',
        'MR': 'Mauritanie',
        'MS': 'Montserrat',
        'MT': 'Malte',
        'MU': 'Maurice',
        'MV': 'Maldives',
        'MW': 'Malawi',
        'MX': 'Mexique',
        'MY': 'Malaisie',
        'MZ': 'Mozambique',
        'NA': 'Namibie',
        'NC': 'Nouvelle-Calédonie',
        'NE': 'Niger',
        'NF': 'Île Norfolk',
        'NG': 'Nigeria',
        'NI': 'Nicaragua',
        'NL': 'Pays-Bas',
        'NO': 'Norvège',
        'NP': 'Népal',
        'NR': 'Nauru',
        'NU': 'Niue',
        'NZ': 'Nouvelle-Zélande',
        'OM': 'Oman',
        'PA': 'Panama',
        'PE': 'Pérou',
        'PF': 'Polynésie française',
        'PG': 'Papouasie-Nouvelle-Guinée',
        'PH': 'Philippines',
        'PK': 'Pakistan',
        'PL': 'Pologne',
        'PM': 'Saint-Pierre-et-Miquelon',
        'PN': 'Îles Pitcairn',
        'PR': 'Porto Rico',
        'PS': 'Palestine',
        'PT': 'Portugal',
        'PW': 'Palaos',
        'PY': 'Paraguay',
        'QA': 'Qatar',
        'RE': 'La Réunion',
        'RO': 'Roumanie',
        'RS': 'Serbie',
        'RU': 'Russie',
        'RW': 'Rwanda',
        'SA': 'Arabie saoudite',
        'SB': 'Îles Salomon',
        'SC': 'Seychelles',
        'SD': 'Soudan',
        'SE': 'Suède',
        'SG': 'Singapour',
        'SH': 'Sainte-Hélène',
        'SI': 'Slovénie',
        'SJ': 'Svalbard et Jan Mayen',
        'SK': 'Slovaquie',
        'SL': 'Sierra Leone',
        'SM': 'Saint-Marin',
        'SN': 'Sénégal',
        'SO': 'Somalie',
        'SR': 'Suriname',
        'SS': 'Soudan du Sud',
        'ST': 'Sao Tomé-et-Principe',
        'SV': 'Salvador',
        'SX': 'Saint-Martin (partie néerlandaise)',
        'SY': 'Syrie',
        'SZ': 'Eswatini',
        'TC': 'Îles Turques-et-Caïques',
        'TD': 'Tchad',
        'TF': 'Terres australes françaises',
        'TG': 'Togo',
        'TH': 'Thaïlande',
        'TJ': 'Tadjikistan',
        'TK': 'Tokelau',
        'TL': 'Timor oriental',
        'TM': 'Turkménistan',
        'TN': 'Tunisie',
        'TO': 'Tonga',
        'TR': 'Turquie',
        'TT': 'Trinité-et-Tobago',
        'TV': 'Tuvalu',
        'TW': 'Taïwan',
        'TZ': 'Tanzanie',
        'UA': 'Ukraine',
        'UG': 'Ouganda',
        'UM': 'Îles mineures éloignées des États-Unis',
        'US': 'États-Unis',
        'UY': 'Uruguay',
        'UZ': 'Ouzbékistan',
        'VA': 'Vatican',
        'VC': 'Saint-Vincent-et-les-Grenadines',
        'VE': 'Venezuela',
        'VG': 'Îles Vierges britanniques',
        'VI': 'Îles Vierges des États-Unis',
        'VN': 'Viêt Nam',
        'VU': 'Vanuatu',
        'WF': 'Wallis-et-Futuna',
        'WS': 'Samoa',
        'YE': 'Yémen',
        'YT': 'Mayotte',
        'ZA': 'Afrique du Sud',
        'ZM': 'Zambie',
        'ZW': 'Zimbabwe',
        'EU': 'Union européenne',
        'XA': 'Îles Canaries',
        'XB': 'Pays basque',
        'XC': 'Catalogne',
        'XE': 'Angleterre',
        'XG': 'Galice',
        'XK': 'Kosovo',
        'XP': 'Palestine',
        'XS': 'Écosse',
        'XW': 'Pays de Galles',
        'XX': 'International',
        'other': '$code',
      },
    );
    return '$_temp0';
  }

  @override
  String get countryMapHint =>
      'Touchez un pays pour voir le nombre de parties jouées contre lui. Pincez ou utilisez les boutons pour zoomer.';

  @override
  String countryMapGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count parties',
      one: '1 partie',
      zero: '0 partie',
    );
    return '$_temp0';
  }

  @override
  String get countryMapLegend => 'Parties jouées';

  @override
  String get countryMapZoomIn => 'Zoomer';

  @override
  String get countryMapZoomOut => 'Dézoomer';

  @override
  String get countryMapReset => 'Revenir à la vue d’ensemble';

  @override
  String countryMapNotShown(String countries) {
    return 'Hors carte : $countries';
  }

  @override
  String countryMapNotShownItem(String country, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count parties',
      one: '1 partie',
      zero: '0 partie',
    );
    return '$country ($_temp0)';
  }

  @override
  String countryMapTopRank(String rank) {
    String _temp0 = intl.Intl.selectLogic(
      rank,
      {
        '1': 'Pays le plus rencontré',
        'other': '${rank}e pays le plus rencontré',
      },
    );
    return '$_temp0';
  }

  @override
  String get countryMapModeGames => 'Parties jouées';

  @override
  String get countryMapModePerformance => 'Performance';

  @override
  String get countryMapPerformanceHint =>
      'Touchez un pays pour voir votre performance contre lui. Pincez ou utilisez les boutons pour zoomer.';

  @override
  String get countryMapPerformanceLegend => 'Performance';

  @override
  String countryMapPercent(int percent) {
    return '$percent %';
  }

  @override
  String countryMapPerformanceTitle(String country, int percent) {
    return '$country · $percent %';
  }

  @override
  String countryMapPerformanceDetail(
      int games, int wins, int draws, int losses) {
    String _temp0 = intl.Intl.pluralLogic(
      games,
      locale: localeName,
      other: '$games parties',
      one: '1 partie',
    );
    return '$_temp0 · V $wins · N $draws · D $losses';
  }

  @override
  String countryMapNotEnoughDetail(int games) {
    String _temp0 = intl.Intl.pluralLogic(
      games,
      locale: localeName,
      other: '$games parties',
      one: '1 partie',
      zero: '0 partie',
    );
    return '$_temp0 · pas assez pour juger';
  }

  @override
  String countryMapGroup(String countries) {
    return '$countries : touchez pour zoomer';
  }

  @override
  String countryMapNotEnoughLegend(int minGames) {
    return 'Moins de $minGames parties : pas assez pour juger';
  }

  @override
  String countryMapNoneJudged(int minGames) {
    return 'Aucun pays n\'a encore assez de parties pour juger la performance ($minGames minimum).';
  }

  @override
  String get countryMapStrengths => 'Points forts : ';

  @override
  String get countryMapWeaknesses => 'Points faibles : ';

  @override
  String get countryMapNoStrength => 'aucun sur la période';

  @override
  String get countryMapNoWeakness => 'aucun sur la période';

  @override
  String countryMapSummaryItem(String country, int percent) {
    return '$country $percent %';
  }

  @override
  String countryMapStrengthRank(String rank) {
    String _temp0 = intl.Intl.selectLogic(
      rank,
      {
        '1': 'Meilleure performance',
        'other': '${rank}e meilleure performance',
      },
    );
    return '$_temp0';
  }

  @override
  String countryMapWeaknessRank(String rank) {
    String _temp0 = intl.Intl.selectLogic(
      rank,
      {
        '1': 'Performance la plus faible',
        'other': '${rank}e performance la plus faible',
      },
    );
    return '$_temp0';
  }

  @override
  String paginationRange(int first, int last, int total) {
    return '$first–$last sur $total';
  }

  @override
  String get previousPage => 'Page précédente';

  @override
  String get nextPage => 'Page suivante';

  @override
  String appVersion(String version) {
    return 'Version $version';
  }

  @override
  String get whatsNew => 'Nouveautés';

  @override
  String get close => 'Fermer';

  @override
  String changelogVersionTitle(String version, String date) {
    return 'Version $version – $date';
  }

  @override
  String get changelogV180 =>
      'Filtres regroupés dans un menu, avec un titre pour chacun\nRésumé des filtres choisis toujours visible sur mobile\nBarre du haut allégée sur mobile et tablette\nSur ordinateur, les filtres restent visibles à gauche';

  @override
  String get changelogV170 =>
      'Partagez les stats d\'un joueur avec un simple lien\nStatistiques sur les parties classées, ou sur toutes au choix\nDéfaites au temps visibles dans la gestion du temps\nBilan du mois plus clair';

  @override
  String get share => 'Partager';

  @override
  String shareText(String username) {
    return 'Les stats de $username sur Chess Stats';
  }

  @override
  String shareRecapText(String username) {
    return 'Le bilan du mois de $username sur Chess Stats';
  }

  @override
  String shareScoutText(String username) {
    return 'Comment battre $username sur Chess Stats';
  }

  @override
  String shareImprovementText(String username) {
    return 'Les axes d\'amélioration de $username sur Chess Stats';
  }

  @override
  String get shareCopied => 'Lien copié';

  @override
  String get shareLinkTitle => 'Lien à partager';

  @override
  String get playerLoading => 'Chargement des parties…';

  @override
  String get changelogV160 =>
      'Votre bilan du mois en diapositives, à la première recherche d\'un joueur, et à revoir depuis la page des stats\nFiltres communs en haut de la page : cadence, couleur et ouverture\nNoms des ouvertures traduits et mieux regroupés\nUne courbe de classement par cadence, et par couleur';

  @override
  String get changelogV150 =>
      'Nouvelle carte « Phases de la partie » : où se jouent vos parties, de l\'ouverture à la finale\nVotre temps restant face à celui de l\'adversaire, d\'un coup d\'œil, à la sortie de l\'ouverture et en finale\nVos résultats en finale selon le matériel et le type de finale\nPage affichée plus vite : les statistiques les plus longues arrivent juste après';

  @override
  String get changelogV140 =>
      'Statistiques sur 1 mois ou 3 mois glissants, au choix\nAffichage plus rapide : les parties d\'un joueur sont gardées dans le navigateur\nRecherche : les joueurs déjà consultés sont proposés\nPage plus claire et plus compacte, surtout sur mobile';

  @override
  String get changelogV130 =>
      'Nouvelle carte « Heures de jeu » : cadran de 24 h des parties du mois selon leur heure de début, à l\'heure locale\nMode « Activité » : nombre de parties par heure, en dégradé de bleu\nMode « Performance » : score par heure, du rouge au vert en passant par le jaune (5 parties minimum par heure)\nMeilleur et moins bon créneau : un clic les montre sur le cadran\nToucher une heure affiche son détail dans une bulle';

  @override
  String get changelogV121 =>
      'Chargement plus rapide : le pays de chaque adversaire n\'est demandé qu\'une fois, plusieurs à la fois, et mémorisé un mois dans le navigateur';

  @override
  String get changelogV120 =>
      'Carte des pays : nouvelle carte « Performance », du rouge (défaites) au vert (victoires) en passant par le jaune (équilibre)\nPays trop peu joués en gris : 2 parties minimum, 3 au-delà de 40 parties dans le mois\nPoints forts et points faibles : marqueurs sur la carte et résumé sous la légende';

  @override
  String get changelogV110 =>
      'Affichage sur ordinateur : statistiques sur deux colonnes sur grand écran\nTitre centré sur toutes les pages\nOuvertures jouées et pays rencontrés : tableaux paginés, 5 lignes par page\nPied de page avec le numéro de version et les nouveautés';

  @override
  String get changelogV100 =>
      'Statistiques du mois en cours : par couleur, par ouverture, évolution du classement, gestion du temps, causes des défaites\nStatistiques par pays des adversaires, avec carte du monde\nMode clair / sombre\nApplication en français et en anglais';

  @override
  String get playingHours => 'Heures de jeu';

  @override
  String get playingHoursModeActivity => 'Activité';

  @override
  String get playingHoursModePerformance => 'Performance';

  @override
  String get playingHoursHint =>
      'Une tranche par heure, selon l’heure de début des parties (heure locale). Touchez une heure pour voir le détail.';

  @override
  String playingHoursHourLabel(int hour) {
    return '$hour h';
  }

  @override
  String playingHoursRange(int start, int end) {
    return '$start h – $end h';
  }

  @override
  String playingHoursDetail(String range, String detail) {
    return '$range · $detail';
  }

  @override
  String playingHoursPerformanceDetail(
      int percent, int games, int wins, int draws, int losses) {
    String _temp0 = intl.Intl.pluralLogic(
      games,
      locale: localeName,
      other: '$games parties',
      one: '1 partie',
    );
    return '$percent % · $_temp0 · V $wins · N $draws · D $losses';
  }

  @override
  String playingHoursNotEnoughDetail(int games, int minGames) {
    String _temp0 = intl.Intl.pluralLogic(
      games,
      locale: localeName,
      other: '$games parties',
      one: '1 partie',
      zero: '0 partie',
    );
    return '$_temp0, pas assez pour juger ($minGames minimum)';
  }

  @override
  String get playingHoursBandVeryLow => 'Moins de 40 %';

  @override
  String get playingHoursBandLow => '40 à 46 %';

  @override
  String get playingHoursBandEven => '46 à 54 %';

  @override
  String get playingHoursBandHigh => '54 à 60 %';

  @override
  String get playingHoursBandVeryHigh => 'Plus de 60 %';

  @override
  String get playingHoursBest => 'Meilleur créneau :';

  @override
  String get playingHoursWorst => 'Moins bon créneau :';

  @override
  String playingHoursSlot(String range, int percent, int games) {
    String _temp0 = intl.Intl.pluralLogic(
      games,
      locale: localeName,
      other: '$games parties',
      one: '1 partie',
    );
    return '$range ($percent %, $_temp0)';
  }

  @override
  String playingHoursNoneJudged(int minGames) {
    return 'Aucune heure n’a encore assez de parties pour juger la performance ($minGames minimum).';
  }

  @override
  String get playingDays => 'Jours de jeu';

  @override
  String get playingDaysHint =>
      'Une case par jour (selon l’heure locale de début des parties), une colonne par semaine. La dernière colonne résume chaque jour de la semaine. Touchez une case pour voir le détail.';

  @override
  String get playingDaysAverageHeader => 'Moy.';

  @override
  String playingDaysWeekdayTitle(String weekday) {
    return 'Tous les ${weekday}s';
  }

  @override
  String playingDaysAverageDetail(String average, int games) {
    return '$average parties par jour en moyenne · $games au total';
  }

  @override
  String get playingDaysBest => 'Meilleur jour :';

  @override
  String get playingDaysWorst => 'Moins bon jour :';

  @override
  String playingDaysWeekendBetter(int weekend, int week) {
    return 'Vous jouez mieux le week-end : $weekend % contre $week % en semaine.';
  }

  @override
  String playingDaysWeekBetter(int weekend, int week) {
    return 'Vous jouez mieux en semaine : $week % contre $weekend % le week-end.';
  }

  @override
  String get playingDaysEven =>
      'Vos résultats sont à peu près les mêmes quel que soit le jour de la semaine.';

  @override
  String playingDaysNoneJudged(int minGames) {
    return 'Pas encore assez de parties par jour de la semaine pour les comparer ($minGames minimum par jour).';
  }

  @override
  String get gamePhases => 'Phases de la partie';

  @override
  String gamePhasesLoading(String percent) {
    return 'Analyse de vos parties… $percent';
  }

  @override
  String get noPhaseData => 'Aucune partie analysée pour cette cadence';

  @override
  String get phaseEndTitle => 'Où se terminent vos parties';

  @override
  String get phaseOpening => 'Dans l\'ouverture';

  @override
  String get phaseMiddlegame => 'En milieu de partie';

  @override
  String get phaseEndgame => 'En finale';

  @override
  String phaseTimeoutLosses(int count) {
    return 'Dont $count perdues au temps';
  }

  @override
  String get phaseClockTitle => 'Temps restant';

  @override
  String get phaseClockMiddlegame => 'Fin de l\'ouverture';

  @override
  String get phaseClockEndgame => 'Entrée en finale';

  @override
  String get phaseClockPlayer => 'Vous';

  @override
  String get phaseClockOpponent => 'Adversaire';

  @override
  String get phaseClockNote =>
      'En moyenne, en part du temps initial (parties à la pendule uniquement).';

  @override
  String get endgameMaterialTitle => 'Vos finales selon le matériel';

  @override
  String get endgameMaterialAhead => 'Avec plus de matériel';

  @override
  String get endgameMaterialEqual => 'À égalité de matériel';

  @override
  String get endgameMaterialBehind => 'Avec moins de matériel';

  @override
  String get endgameTypeTitle => 'Par type de finale';

  @override
  String get endgameTypePawn => 'Finales de pions';

  @override
  String get endgameTypeMinor => 'Finales de pièces mineures';

  @override
  String get endgameTypeRook => 'Finales de tours';

  @override
  String get endgameTypeRookMinor => 'Tours et pièces mineures';

  @override
  String get endgameTypeQueen => 'Finales de dames';

  @override
  String get endgameTypeQueenOther => 'Dames et autres pièces';

  @override
  String get phaseClockLegendPlayer => 'Votre temps restant (moitié haute) :';

  @override
  String get phaseClockLegendOpponent =>
      'Temps restant de l\'adversaire (moitié basse)';

  @override
  String get phaseClockLegendElapsed => 'Temps écoulé';

  @override
  String get phaseClockLegendAhead =>
      'Plus que l\'adversaire (écart de plus de 10 % du temps initial)';

  @override
  String get phaseClockLegendBalanced =>
      'À peu près autant que l\'adversaire (écart de 10 % ou moins)';

  @override
  String get phaseClockLegendBehind =>
      'Moins que l\'adversaire (écart de plus de 10 % du temps initial)';

  @override
  String get ratedFilterLabel => 'Parties prises en compte';

  @override
  String get ratedFilterRated => 'Parties classées';

  @override
  String get ratedFilterAll => 'Toutes les parties';

  @override
  String get colorFilterLabel => 'Couleur jouée';

  @override
  String get colorFilterBoth => 'Les deux';

  @override
  String get colorFilterWhite => 'Blancs';

  @override
  String get colorFilterBlack => 'Noirs';

  @override
  String get allGames => 'Toutes les parties';

  @override
  String resultRateWithCount(String rate, int count) {
    return '$rate ($count)';
  }

  @override
  String get ratingTrendWhite =>
      'Points de classement gagnés ou perdus avec les blancs';

  @override
  String get ratingTrendBlack =>
      'Points de classement gagnés ou perdus avec les noirs';

  @override
  String ratingTrendPoints(String points) {
    return '$points pts';
  }

  @override
  String ratingTrendGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'sur $count parties',
      one: 'sur 1 partie',
    );
    return '$_temp0';
  }

  @override
  String get ratingTrendNotEnough =>
      'Pas assez de parties classées pour calculer la tendance';

  @override
  String openingFamilyName(String family, String fallback) {
    String _temp0 = intl.Intl.selectLogic(
      family,
      {
        'QueensPawn': 'Partie du pion dame',
        'QueensGambit': 'Gambit dame',
        'SicilianDefense': 'Défense sicilienne',
        'RuyLopez': 'Partie espagnole',
        'EnglishOpening': 'Ouverture anglaise',
        'FrenchDefense': 'Défense française',
        'DutchDefense': 'Défense hollandaise',
        'KingsGambit': 'Gambit du roi',
        'CaroKann': 'Défense Caro-Kann',
        'ViennaGame': 'Partie viennoise',
        'TwoKnights': 'Défense des deux cavaliers',
        'GiuocoPiano': 'Giuoco piano',
        'ItalianGame': 'Partie italienne',
        'AlekhinesDefense': 'Défense Alekhine',
        'RetiOpening': 'Ouverture Réti',
        'RetiAccepted': 'Réti acceptée',
        'PircDefense': 'Défense Pirc',
        'KingsPawn': 'Partie du pion roi',
        'FourKnights': 'Partie des quatre cavaliers',
        'PetrovDefense': 'Défense Petrov',
        'PetrovsDefense': 'Défense Petrov',
        'KingsKnights': 'Ouverture du cavalier roi',
        'KingsIndian': 'Indienne du roi',
        'QueensIndian': 'Défense indienne de la dame',
        'NimzoIndian': 'Défense nimzo-indienne',
        'BogoIndian': 'Défense bogo-indienne',
        'IndianGame': 'Partie indienne',
        'CenterGame': 'Partie du centre',
        'BishopsOpening': 'Ouverture du fou',
        'BirdsOpening': 'Ouverture Bird',
        'ScotchGame': 'Partie écossaise',
        'ScandinavianDefense': 'Défense scandinave',
        'RobatschDefense': 'Défense moderne (Robatsch)',
        'ModernDefense': 'Défense moderne',
        'PhilidorDefense': 'Défense Philidor',
        'NimzowitschLarsen': 'Attaque Nimzowitsch-Larsen',
        'AnderssenOpening': 'Ouverture Anderssen',
        'LondonSystem': 'Système de Londres',
        'ColleSystem': 'Système Colle',
        'TrompowskyAttack': 'Attaque Trompowsky',
        'GrunfeldDefense': 'Défense Grünfeld',
        'SlavDefense': 'Défense slave',
        'SemiSlav': 'Défense semi-slave',
        'CatalanOpening': 'Ouverture catalane',
        'BenoniDefense': 'Défense Benoni',
        'BenkoGambit': 'Gambit Benko',
        'OwensDefense': 'Défense Owen',
        'PolishOpening': 'Ouverture polonaise',
        'ZukertortOpening': 'Ouverture Zukertort',
        'PonzianiOpening': 'Ouverture Ponziani',
        'EvansGambit': 'Gambit Evans',
        'DanishGambit': 'Gambit danois',
        'UnknownOpening': 'Ouverture inconnue',
        'UncommonOpening': 'Début irrégulier',
        'KingsIndianAttack': 'Attaque indienne du roi',
        'BudapestGambit': 'Gambit de Budapest',
        'OldIndian': 'Vieille défense indienne',
        'KingsKnight': 'Ouverture du cavalier roi',
        'ThreeKnights': 'Partie des trois cavaliers',
        'VeresovAttack': 'Attaque Veresov',
        'TorreAttack': 'Attaque Torre',
        'OpenGame': 'Partie ouverte',
        'ClosedGame': 'Partie fermée',
        'HorwitzDefense': 'Défense Horwitz',
        'EnglundGambit': 'Gambit Englund',
        'NimzowitschDefense': 'Défense Nimzowitsch',
        'OldBenoni': 'Benoni ancienne',
        'ReversedSicilian': 'Sicilienne inversée',
        'SymmetricalEnglish': 'Anglaise symétrique',
        'AngloIndian': 'Défense anglo-indienne',
        'KingsFianchetto': 'Fianchetto du roi',
        'other': '$fallback',
      },
    );
    return '$_temp0';
  }

  @override
  String get openingFilterLabel => 'Ouverture';

  @override
  String get openingFilterAll => 'Toutes les ouvertures';

  @override
  String get openingFilterOthers => 'Autres ouvertures';

  @override
  String openingOptionCount(String name, int count) {
    return '$name ($count)';
  }

  @override
  String get ratingTrendSelection =>
      'Points de classement gagnés ou perdus sur les parties sélectionnées';

  @override
  String get slidesPrevious => 'Précédent';

  @override
  String get slidesNext => 'Suivant';

  @override
  String get recapSkip => 'Passer';

  @override
  String get recapSeeStats => 'Voir toutes les stats';

  @override
  String get recapIntroLabel => 'Ton mois sur chess.com';

  @override
  String recapIntroTitle(String username) {
    return '$username, voici tes 30 derniers jours';
  }

  @override
  String get recapIntroHint => 'Touche ou fais glisser pour continuer';

  @override
  String recapTileActiveDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'jours actifs',
      one: 'jour actif',
    );
    return '$_temp0';
  }

  @override
  String get recapTileActiveRun => 'jours d\'affilée';

  @override
  String get recapTilePlayTime => 'de jeu';

  @override
  String recapTileHours(int hours) {
    return '≈ $hours h';
  }

  @override
  String recapTileMinutes(int minutes) {
    return '≈ $minutes min';
  }

  @override
  String get recapGamesLabel => 'Parties jouées';

  @override
  String recapWins(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count victoires',
      one: '$count victoire',
    );
    return '$_temp0';
  }

  @override
  String recapDraws(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nulles',
      one: '$count nulle',
    );
    return '$_temp0';
  }

  @override
  String recapLosses(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count défaites',
      one: '$count défaite',
    );
    return '$_temp0';
  }

  @override
  String get recapScoreLabel => 'Tes résultats';

  @override
  String get recapScoreCaption => 'de parties gagnées';

  @override
  String get recapReplay => 'Revoir le bilan du mois';

  @override
  String get recapTimeClassLabel => 'Ta cadence préférée';

  @override
  String get recapTimeClassDaily => 'Correspondance';

  @override
  String recapGamesCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count parties',
      one: '$count partie',
    );
    return '$_temp0';
  }

  @override
  String recapRatingChange(String change) {
    return 'Classement : $change sur le mois';
  }

  @override
  String recapPeakRating(int rating) {
    return 'Plus haut : $rating';
  }

  @override
  String recapOpponentLevel(int rating) {
    return 'Tu affrontes des joueurs autour de $rating';
  }

  @override
  String recapStrongestOpponent(int rating) {
    return 'Ton adversaire le plus fort : $rating';
  }

  @override
  String recapRatingCurve(int start, int end, int low, int peak) {
    return 'Classement de $start à $end, entre $low et $peak';
  }

  @override
  String get recapStreakLabel => 'Plus longue série de victoires';

  @override
  String get recapStreakTier0 => 'victoires d\'affilée. Doublé !';

  @override
  String get recapStreakTier1 => 'victoires d\'affilée. Dans le mille !';

  @override
  String get recapStreakTier2 => 'victoires d\'affilée. Tu chauffes !';

  @override
  String get recapStreakTier3 => 'victoires d\'affilée. Décollage !';

  @override
  String get recapStreakTier4 => 'victoires d\'affilée. Inarrêtable !';

  @override
  String get recapStreakTier5 => 'victoires d\'affilée. En éruption !';

  @override
  String get recapStreakTier6 =>
      'victoires d\'affilée. Le roi de l\'échiquier !';

  @override
  String recapStreakNextTier(String emoji, int wins) {
    return 'Palier suivant : $emoji à $wins victoires d\'affilée';
  }

  @override
  String recapStreakDays(String start, String end) {
    return 'Du $start au $end';
  }

  @override
  String recapStreakDay(String date) {
    return 'Le $date';
  }

  @override
  String get recapStreakOngoing => 'Et la série continue !';

  @override
  String recapStreakGain(String gain) {
    return '$gain points de classement';
  }

  @override
  String get recapBestWinLabel => 'Adversaire le plus fort vaincu';

  @override
  String get recapBestWinOpenGame => 'Voir la partie sur chess.com';

  @override
  String recapBestWinRating(int rating, String timeClass) {
    return '$rating en $timeClass';
  }

  @override
  String recapBestWinGap(int gap) {
    return '$gap points de plus que toi';
  }

  @override
  String get recapOpeningLabel => 'Tes ouvertures fétiches';

  @override
  String recapOpeningMoves(String moves) {
    return 'Premiers coups : $moves';
  }

  @override
  String recapAvatar(String username) {
    return 'Photo de profil de $username';
  }

  @override
  String recapWinRateBadge(String percent) {
    return '$percent de victoires';
  }

  @override
  String get recapBestOpeningLabel => 'Ton arme secrète';

  @override
  String get recapHourLabel => 'Ton heure préférée pour jouer';

  @override
  String recapHourValue(int hour) {
    return '$hour h';
  }

  @override
  String recapTileBestHour(String score) {
    return 'meilleure heure · $score';
  }

  @override
  String recapTileWorstHour(String score) {
    return 'heure à éviter · $score';
  }

  @override
  String get recapTileFavoriteWeekday => 'ton jour préféré';

  @override
  String recapTileBusiestDay(String date) {
    return 'parties le $date';
  }

  @override
  String get recapOpponentLabel => 'Ton adversaire le plus fréquent';

  @override
  String recapOpponentGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count parties ensemble',
      one: '1 partie ensemble',
    );
    return '$_temp0';
  }

  @override
  String get recapRivalYou => 'Toi';

  @override
  String get recapRivalOpenProfile => 'Voir son profil sur chess.com';

  @override
  String get recapRivalDominating => 'Tu domines ce duel !';

  @override
  String get recapRivalAhead => 'Avantage pour toi';

  @override
  String get recapRivalEven => 'Duel au coude-à-coude';

  @override
  String get recapRivalBehind => 'Avantage pour ton adversaire';

  @override
  String get recapRivalNemesis => 'Ta bête noire…';

  @override
  String get recapWeakOpeningLabel => 'L\'ouverture qui te résiste';

  @override
  String get recapOutroLabel => 'Voilà ton mois';

  @override
  String get recapOutroTitle => 'Envie d\'aller plus loin ?';

  @override
  String get recapEmptyTitle => 'Aucune partie ces 30 derniers jours';

  @override
  String get recapHourEarlyBird => 'Lève-tôt : les échecs avant le café !';

  @override
  String get recapHourMorning => 'Tu commences la journée par une partie.';

  @override
  String get recapHourLunch => 'Une partie pendant la pause déjeuner ?';

  @override
  String get recapHourAfternoon => 'L\'après-midi, c\'est ton moment.';

  @override
  String get recapHourEvening => 'Ta partie du soir, c\'est sacré.';

  @override
  String get recapHourNightOwl => 'Un vrai oiseau de nuit !';

  @override
  String get recapVolumeCasual => 'Tranquille : une partie de temps en temps.';

  @override
  String recapVolumeRegular(int count) {
    return 'Un rythme régulier, environ $count par semaine.';
  }

  @override
  String get recapVolumeEveryDay => 'Tu joues presque tous les jours !';

  @override
  String recapVolumeEnthusiast(int count) {
    return 'Accro aux échecs : $count parties par jour en moyenne.';
  }

  @override
  String get recapVolumeNonStop => 'Ton échiquier ne refroidit jamais.';

  @override
  String get recapScoreDominant => 'Tu écrases la concurrence.';

  @override
  String get recapScoreWinning =>
      'Plus de victoires que de défaites : bien joué !';

  @override
  String get recapScoreBalanced =>
      'À l\'équilibre : chaque partie se joue à peu de chose.';

  @override
  String get recapScoreTough => 'Un mois difficile, le prochain sera meilleur.';

  @override
  String get recapScoreLearning =>
      'Un mois pour apprendre : chaque défaite est une leçon.';

  @override
  String get filtersTitle => 'Filtres';

  @override
  String get filtersOpen => 'Ouvrir le menu';

  @override
  String get filtersReset => 'Réinitialiser';

  @override
  String get filtersDone => 'Voir les stats';

  @override
  String get periodLabel => 'Période';

  @override
  String get menuTitle => 'Menu';

  @override
  String get menuMoreSection => 'Plus';

  @override
  String get showStats => 'Afficher les statistiques';

  @override
  String get scoutButton => 'Comment battre ce joueur';

  @override
  String get scoutIntroLabel => 'Comment battre';

  @override
  String get scoutEmpty => 'Pas assez de parties pour analyser ce joueur';

  @override
  String get scoutSeeStats => 'Voir ses statistiques';

  @override
  String get scoutFormLabel => 'Sa forme du moment';

  @override
  String get scoutFormCollapse => 'En crise';

  @override
  String get scoutFormSlump => 'En difficulté';

  @override
  String get scoutFormSteady => 'Stable';

  @override
  String get scoutFormGood => 'En forme';

  @override
  String get scoutFormLegendary => 'Légendaire';

  @override
  String scoutFormCurrentRating(String timeClass, int rating) {
    return 'Classement Elo actuel en $timeClass : $rating';
  }

  @override
  String scoutFormPointsBadge(String change, int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$change points Elo',
      one: '$change point Elo',
    );
    return '$_temp0';
  }

  @override
  String scoutFormRecentGames(int games) {
    String _temp0 = intl.Intl.pluralLogic(
      games,
      locale: localeName,
      other: 'Sur ses $games dernières parties',
      one: 'Sur sa dernière partie',
    );
    return '$_temp0';
  }

  @override
  String get scoutFormTipCollapse =>
      'Ton adversaire est en pleine crise : mets la pression dès l\'ouverture, la confiance n\'y est pas.';

  @override
  String get scoutFormTipSlump =>
      'Passe difficile : impose ton jeu et pose des problèmes tôt dans la partie.';

  @override
  String get scoutFormTipSteady =>
      'Forme stable : rien à exploiter de ce côté, tout se jouera sur l\'échiquier.';

  @override
  String get scoutFormTipGood =>
      'Ton adversaire est en confiance : joue solide et ne lui laisse pas l\'initiative.';

  @override
  String get scoutFormTipLegendary =>
      'Série légendaire : attends-toi à une partie difficile, reste solide et profite de la moindre erreur.';

  @override
  String scoutCadenceTipSame(String timeClass) {
    return 'Propose une partie en $timeClass : c\'est là que son score est le plus bas.';
  }

  @override
  String scoutCadenceTipOther(String timeClass) {
    return 'Si tu peux choisir la cadence, propose une partie en $timeClass.';
  }

  @override
  String scoutCadenceTipFewGames(String timeClass) {
    return 'Si tu peux choisir la cadence, tente le $timeClass.';
  }

  @override
  String get scoutBlundersLabel => 'Ses gaffes les plus fréquentes';

  @override
  String get scoutBlunderHangingPiece => 'Pièces en prise';

  @override
  String get scoutBlunderFork => 'Fourchettes';

  @override
  String get scoutBlunderBackRank => 'Mat du couloir';

  @override
  String get scoutBlunderThrownWin => 'Parties gagnées lâchées';

  @override
  String scoutBlundersPerGame(String perGame) {
    return '$perGame gaffe par partie en moyenne';
  }

  @override
  String scoutBlundersCount(int blunders, int games) {
    String _temp0 = intl.Intl.pluralLogic(
      blunders,
      locale: localeName,
      other: '$blunders gaffes sur ses $games dernières parties',
      one: '1 gaffe sur ses $games dernières parties',
    );
    return '$_temp0';
  }

  @override
  String scoutBlundersFocusCount(int count, int blunders, int games) {
    return '$count de ses $blunders gaffes sur ses $games dernières parties';
  }

  @override
  String scoutBlunderPlayed(String move) {
    return 'Sa gaffe : $move';
  }

  @override
  String scoutBlunderPunish(String move) {
    return 'La punition : $move';
  }

  @override
  String scoutBlunderBoard(String move, String reply) {
    return 'Échiquier : sa gaffe $move (flèche rouge) et la réponse qui la punit $reply (flèche verte)';
  }

  @override
  String get scoutBlunderTipHangingPiece =>
      'À chaque coup, regarde ce que ton adversaire vient de laisser sans défense : ses pièces restent souvent en prise.';

  @override
  String get scoutBlunderTipFork =>
      'Cherche les fourchettes : ton adversaire laisse souvent deux cibles attaquables d\'un seul coup.';

  @override
  String get scoutBlunderTipBackRank =>
      'Vise sa dernière rangée : son roi manque souvent d\'air.';

  @override
  String get scoutBlunderTipThrownWin =>
      'Même en mauvaise posture, ne lâche rien : ton adversaire gaffe souvent en position gagnante.';

  @override
  String get scoutBlunderTipNone =>
      'Pas de type de gaffe qui ressort : guette chacune de ses erreurs pour la punir.';

  @override
  String get scoutWhitePlanLabel => 'Ton plan contre ses blancs';

  @override
  String get scoutBlackPlanLabel => 'Ton plan contre ses noirs';

  @override
  String get scoutWhiteLabel => 'Ses ouvertures les plus jouées en blanc';

  @override
  String get scoutBlackLabel => 'Ses ouvertures les plus jouées en noir';

  @override
  String scoutOpeningGames(int games) {
    String _temp0 = intl.Intl.pluralLogic(
      games,
      locale: localeName,
      other: '$games parties avec cette couleur',
      one: '1 partie avec cette couleur',
    );
    return '$_temp0';
  }

  @override
  String get scoutPlanLabel => 'Ton plan de jeu';

  @override
  String get scoutPlanTitle => 'À retenir';

  @override
  String get scoutPlanTopicCadence => 'Cadence';

  @override
  String get scoutPlanTopicAsBlack => 'Quand l\'adversaire joue les blancs';

  @override
  String get scoutPlanTopicAsWhite => 'Quand l\'adversaire joue les noirs';

  @override
  String get scoutPlanTopicBlunders => 'Ses gaffes';

  @override
  String get scoutPlanTopicPhase => 'Phase de jeu';

  @override
  String get scoutPlanTopicTime => 'Pendule';

  @override
  String get scoutPlanTopicTilt => 'Après une défaite';

  @override
  String get scoutPlanTopicHours => 'Heure de jeu';

  @override
  String get scoutPlanTopicForm => 'Forme du moment';

  @override
  String get scoutPlanSeeSlide => 'Revoir le détail';

  @override
  String scoutIntroBase(int games, String timeClass, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      games,
      locale: localeName,
      other:
          'On analyse ses $games parties de $timeClass des $days derniers jours : sa cadence principale.',
      one:
          'On analyse sa seule partie de $timeClass des $days derniers jours : sa cadence principale.',
    );
    return '$_temp0';
  }

  @override
  String get scoutCadenceSingle => 'Aucune autre cadence jouée sur la période.';

  @override
  String scoutCadenceSame(String percent) {
    return 'C\'est aussi sa cadence la moins réussie ($percent de victoires).';
  }

  @override
  String scoutCadenceOther(String timeClass, String percent, int games) {
    return 'Sa cadence la moins réussie est le $timeClass : $percent de victoires sur $games parties.';
  }

  @override
  String scoutCadenceOtherRating(String timeClass, int games) {
    String _temp0 = intl.Intl.pluralLogic(
      games,
      locale: localeName,
      other: 'Son classement le plus bas est en $timeClass ($games parties).',
      one: 'Son classement le plus bas est en $timeClass (1 partie).',
    );
    return '$_temp0';
  }

  @override
  String scoutCadenceFewGames(String timeClass, int games) {
    String _temp0 = intl.Intl.pluralLogic(
      games,
      locale: localeName,
      other:
          'Le $timeClass semble lui poser problème, mais sur $games parties seulement : à confirmer.',
      one:
          'Le $timeClass semble lui poser problème, mais sur 1 seule partie : à confirmer.',
    );
    return '$_temp0';
  }

  @override
  String scoutMainMove(String move, String percent) {
    return 'Premier coup : $move dans $percent de ses parties.';
  }

  @override
  String scoutReplyTarget(
      String move, String reply, String percent, int games) {
    return 'Contre $move, réponds $reply : seulement $percent de victoires pour ton adversaire ($games parties).';
  }

  @override
  String scoutReplyAvoid(String move, String reply, String percent, int games) {
    return 'Contre $move, évite $reply : $percent de victoires pour ton adversaire ($games parties).';
  }

  @override
  String scoutReplyNone(String move) {
    return 'Aucune réponse à $move ne ressort encore : joue celle que tu connais le mieux.';
  }

  @override
  String scoutFirstMoveTarget(String move, String percent, int games) {
    return 'Ouvre par $move : seulement $percent de victoires pour ton adversaire ($games parties).';
  }

  @override
  String scoutFirstMoveAvoid(String move, String percent, int games) {
    return 'Évite d\'ouvrir par $move : $percent de victoires pour ton adversaire ($games parties).';
  }

  @override
  String get scoutFirstMoveNone =>
      'Aucun premier coup ne ressort encore : joue ce que tu connais le mieux.';

  @override
  String scoutMoveWithName(String move, String name) {
    return '$move ($name)';
  }

  @override
  String scoutIntroTitle(String username) {
    return 'Comment battre $username';
  }

  @override
  String scoutIntroTimeClass(String timeClass) {
    String _temp0 = intl.Intl.selectLogic(
      timeClass,
      {
        'bullet': 'en bullet',
        'blitz': 'en blitz',
        'rapid': 'en rapide',
        'other': 'en $timeClass',
      },
    );
    return '$_temp0';
  }

  @override
  String scoutOpeningAdvicePlay(String moves, String percent, int games) {
    String _temp0 = intl.Intl.pluralLogic(
      games,
      locale: localeName,
      other:
          'Vise $moves : seulement $percent de parties gagnées ($games parties).',
      one: 'Vise $moves : seulement $percent de parties gagnées (1 partie).',
    );
    return '$_temp0';
  }

  @override
  String scoutOpeningAdviceAvoid(String moves, String percent, int games) {
    String _temp0 = intl.Intl.pluralLogic(
      games,
      locale: localeName,
      other: 'Évite $moves : $percent de parties gagnées ($games parties).',
      one: 'Évite $moves : $percent de parties gagnées (1 partie).',
    );
    return '$_temp0';
  }

  @override
  String get scoutOpeningStrong => 'C\'est son terrain : prépare-toi bien.';

  @override
  String get scoutOpeningWeak => 'Ses résultats y sont plus faibles.';

  @override
  String get scoutOpeningNothing =>
      'Aucun coup ne ressort dans cette ouverture.';

  @override
  String get scoutOpeningPrevious => 'Ouverture précédente';

  @override
  String get scoutOpeningNext => 'Ouverture suivante';

  @override
  String get scoutBlunderPrevious => 'Type de gaffe précédent';

  @override
  String get scoutBlunderNext => 'Type de gaffe suivant';

  @override
  String scoutBlunderPage(int index, int count) {
    return 'Type de gaffe $index sur $count';
  }

  @override
  String scoutBlunderGroupCount(int count, int blunders) {
    return '$count de ses $blunders gaffes';
  }

  @override
  String scoutOpeningPage(int index, int count) {
    return 'Ouverture $index sur $count';
  }

  @override
  String scoutOpeningResults(int games, String percent) {
    String _temp0 = intl.Intl.pluralLogic(
      games,
      locale: localeName,
      other: '$games parties · $percent de victoires',
      one: '1 partie · $percent de victoires',
    );
    return '$_temp0';
  }

  @override
  String get changelogV190 =>
      'Nouveau : « Comment battre ce joueur », ses points faibles et des conseils en diapositives\nSa forme du moment illustrée par une pièce d\'échecs\nDes conseils d\'ouverture sur les coups que tu choisis\nAccueil : « Afficher les statistiques » ou « Comment battre ce joueur »';

  @override
  String get scoutAnalyzing => 'Analyse des parties…';

  @override
  String get scoutNotEnough => 'Pas assez de parties pour conclure';

  @override
  String get scoutPhaseLabel => 'Où ton adversaire craque';

  @override
  String get scoutPhaseExplain =>
      'Parties classées selon la phase où elles se terminent.';

  @override
  String get scoutPhaseTipOpening =>
      'Mets la pression dès l\'ouverture : c\'est là que ton adversaire gagne le moins.';

  @override
  String get scoutPhaseTipMiddlegame =>
      'Garde des pièces et complique le milieu de partie : c\'est là que ton adversaire gagne le moins.';

  @override
  String get scoutPhaseTipEndgame =>
      'Simplifie et vise la finale : c\'est là que ton adversaire gagne le moins.';

  @override
  String get scoutPhaseTipNone =>
      'Aucune phase nettement plus fragile : son niveau est régulier du début à la fin.';

  @override
  String get scoutTimeLabel => 'Sa gestion du temps';

  @override
  String get scoutTimeSlow => 'Lent';

  @override
  String get scoutTimeBalanced => 'Équilibré';

  @override
  String get scoutTimeFast => 'Rapide';

  @override
  String scoutTimeMiddlegame(String gap) {
    return 'Fin de l\'ouverture : $gap du temps initial par rapport à son adversaire';
  }

  @override
  String scoutTimeEndgame(String gap) {
    return 'Entrée en finale : $gap du temps initial';
  }

  @override
  String scoutTimeTimeouts(String percent) {
    return '$percent de ses défaites au temps';
  }

  @override
  String get scoutTimeTipSlow =>
      'Joue vite et garde la pression à la pendule : le temps est son point faible.';

  @override
  String get scoutTimeTipBalanced =>
      'Gestion du temps équilibrée : pas de piège à la pendule, tout se jouera sur l\'échiquier.';

  @override
  String get scoutTimeTipFast =>
      'Ton adversaire joue vite : prends ton temps et cherche des positions complexes.';

  @override
  String get scoutTiltLabel => 'Après une défaite';

  @override
  String get scoutTiltTilts => 'Ça lui fait perdre pied';

  @override
  String get scoutTiltSteady => 'Rien ne change';

  @override
  String get scoutTiltResilient => 'Ça lui donne de l\'élan';

  @override
  String get scoutTiltAfterRow => 'Juste après une défaite';

  @override
  String get scoutTiltUsualRow => 'D\'habitude';

  @override
  String get scoutTiltExplain =>
      'Parties commencées moins d\'une heure après une défaite.';

  @override
  String get scoutTiltTipTilts =>
      'Si tu gagnes, propose vite une revanche : juste après une défaite, ton adversaire gagne beaucoup moins.';

  @override
  String get scoutTiltTipResilient =>
      'Méfie-toi de la revanche : juste après une défaite, ton adversaire gagne encore plus.';

  @override
  String get scoutTiltTipSteady =>
      'Une défaite ne change rien à son jeu : pas d\'effet revanche à attendre.';

  @override
  String get scoutHoursLabel => 'Selon l\'heure';

  @override
  String get scoutHoursCaption => 'son moment le plus fragile';

  @override
  String get scoutHoursExplain =>
      'Heure de début des parties, à l\'heure de ton appareil.';

  @override
  String get scoutDayPartMorning => 'Le matin';

  @override
  String get scoutDayPartAfternoon => 'L\'après-midi';

  @override
  String get scoutDayPartEvening => 'Le soir';

  @override
  String get scoutDayPartNight => 'La nuit';

  @override
  String get scoutDayPartMorningRow => 'Matin (5 h – 12 h)';

  @override
  String get scoutDayPartAfternoonRow => 'Après-midi (12 h – 18 h)';

  @override
  String get scoutDayPartEveningRow => 'Soir (18 h – 22 h)';

  @override
  String get scoutDayPartNightRow => 'Nuit (22 h – 5 h)';

  @override
  String scoutHoursTipMorning(String percent) {
    return 'Si tu peux, propose-lui une partie le matin : seulement $percent de victoires pour ton adversaire.';
  }

  @override
  String scoutHoursTipAfternoon(String percent) {
    return 'Si tu peux, propose-lui une partie l\'après-midi : seulement $percent de victoires pour ton adversaire.';
  }

  @override
  String scoutHoursTipEvening(String percent) {
    return 'Si tu peux, propose-lui une partie le soir : seulement $percent de victoires pour ton adversaire.';
  }

  @override
  String scoutHoursTipNight(String percent) {
    return 'Si tu peux, propose-lui une partie la nuit : seulement $percent de victoires pour ton adversaire.';
  }

  @override
  String get scoutHoursTipNone => 'L\'heure ne change rien à son niveau.';

  @override
  String get scoutPhaseNone => 'Aucune phase fragile';

  @override
  String get scoutHoursNone => 'Aucun moment fragile';

  @override
  String get changelogV1100 =>
      '« Comment battre ce joueur » : la phase où ton adversaire craque\nSa gestion du temps et sa réaction après une défaite\nSes moments de la journée les plus fragiles\nUn plan de jeu plus complet';

  @override
  String get changelogV1110 =>
      'Partage le bilan du mois ou « Comment battre ce joueur » avec leur propre lien\nUn lien vers des stats ouvre directement les stats\nLe bilan du mois ne se lance tout seul qu\'après une recherche';

  @override
  String scoutIntroBaseChosen(int games, String timeClass, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      games,
      locale: localeName,
      other:
          'On analyse ses $games parties de $timeClass des $days derniers jours.',
      one: 'On analyse sa seule partie de $timeClass des $days derniers jours.',
    );
    return '$_temp0';
  }

  @override
  String scoutCadenceSameChosen(String percent) {
    return 'C\'est sa cadence la moins réussie ($percent de victoires).';
  }

  @override
  String get changelogV1120 =>
      '« Comment battre ce joueur » : choisis la cadence à analyser\nUn raccourci vers sa cadence la moins réussie\nUn lien à partager pour chaque cadence\nDiaporama plus court quand il y a trop peu de parties pour conclure';

  @override
  String get changelogV1130 =>
      'Nouvel onglet « Axes d\'amélioration », à côté des stats\n« Améliorer son ouverture » : le coup que tu répètes et qui te coûte l\'avantage, avec le meilleur coup à jouer\nUn échiquier aux couleurs de l\'app pour voir la position en un coup d\'œil\nRien à corriger ? L\'app te dit que ton ouverture tient la route';

  @override
  String get changelogV1150 =>
      'Nouvelle carte « Qualité des coups » : chacun de tes coups classé, de Génial à Gaffe\nL\'analyse se lance toute seule, directement dans ton navigateur\nAnalyse davantage de parties quand tu le souhaites';

  @override
  String get changelogV1220 =>
      'Nouvelle carte « Tes priorités » dans « Axes d\'amélioration » : tes conseils personnalisés, du plus important au moins important\nUne ouverture qui te réussit moins ? L\'app te montre par où commencer\n« Ton objectif » : le prochain palier d\'Elo à atteindre, et comment y arriver\nTa précision comparée à celle de joueurs plus forts que toi';

  @override
  String get changelogV1210 =>
      'Nouvelle carte « Évolution de ta qualité de jeu » : ta précision et celle de tes adversaires, semaine après semaine\nNouvelle carte « Parties nulles » : comment elles se terminent\nDéfaites évitées ou victoires manquées ? Le bilan de tes nulles\nLes parties annulées ne comptent plus comme des nulles';

  @override
  String get changelogV1200 =>
      'Compare-toi aux joueurs de ton niveau sur « Ton profil » et « Qualité des coups »\nNouveau filtre « Comparer à » : tes adversaires, les joueurs de ton niveau, ou toi seul\n« Qualité des coups » : la moyenne de la comparaison en anneau autour du tien\nUne seule courbe de comparaison sur le radar, plus facile à lire';

  @override
  String get changelogV1190 =>
      '« Comment battre ce joueur » plus vivant : sa photo, la roulette des cadences et sa forme du moment animée\nSes ouvertures à feuilleter, rejouées sur l\'échiquier\nSes gaffes les plus fréquentes, exemples à l\'appui\nUn plan de jeu plus clair : touche un conseil pour revoir le détail\nÉvolution du classement plus juste, même après une longue pause';

  @override
  String get changelogV1180 =>
      'Bilan du mois entièrement repensé : plus visuel et plus animé\nTon activité en calendrier et tes heures de jeu sur un cadran\nTes séries de victoires montent en puissance, palier après palier\nFace-à-face avec ton adversaire le plus fréquent, et ta plus belle victoire à revoir';

  @override
  String get changelogV1170 =>
      'Pays de tes adversaires et analyse de tes parties bien plus rapides\n« Ton profil » : note des gaffes plus juste, et une catégorie sans assez de parties n\'est plus notée 0\nTon point fort en vert, ton point à travailler en rouge\n« Axes d\'amélioration » : les filtres montrent les parties réellement analysées\nBientôt : te comparer aux joueurs de ton niveau';

  @override
  String get changelogV1160 =>
      'Nouvelle carte « Ton profil » : tes forces et tes faiblesses en un coup d\'œil, comparées à tes adversaires\nNouvelle carte « Tes gaffes » : ce qu\'elles te coûtent et à quel moment elles arrivent\n« Axes d\'amélioration » : filtres par cadence, couleur et ouverture, et un lien à partager\n« Qualité des coups » : une vue simple, plus facile à lire\nAnalyse des ouvertures plus fiable, même quand le service est très sollicité';

  @override
  String get changelogV1140 =>
      'Nouvelle carte « Jours de jeu » : tes parties jour par jour, façon calendrier\nDécouvre si tu joues mieux le week-end ou en semaine\n« Améliorer son ouverture » : rejoue les coups jusqu\'à la position à corriger\nAnalyse de tes ouvertures bien plus rapide dès la deuxième visite';

  @override
  String get tabStats => 'Stats';

  @override
  String get tabImprovement => 'Axes d\'amélioration';

  @override
  String improvementFiltersNote(int count) {
    return 'Ces cartes portent sur tes parties classées des 3 derniers mois. Elles analysent une cadence à la fois : par défaut, ta plus jouée. Les ouvertures jouées moins de $count fois sont grisées.';
  }

  @override
  String get improvementNoFilteredGames =>
      'Aucune partie classée sur les 3 derniers mois pour ces filtres.';

  @override
  String get improvementFiltersSummary => 'Classées · 3 mois';

  @override
  String get profileTitle => 'Ton profil';

  @override
  String get profileIntro =>
      'Ta note sur 100 pour la précision de tes coups dans chaque phase et dans les moments décisifs (conversion, défense, tactique, gaffes, temps), comparée à la moyenne de tous tes adversaires dans les mêmes parties.';

  @override
  String get profileYou => 'Toi';

  @override
  String get profileOpponents => 'Tes adversaires (moyenne)';

  @override
  String get profileOpponentsShort => 'Adversaires';

  @override
  String get profileAxisOpening => 'Ouverture';

  @override
  String get profileAxisMiddlegame => 'Milieu de jeu';

  @override
  String get profileAxisEndgame => 'Finale';

  @override
  String get profileAxisTime => 'Temps';

  @override
  String get profileAxisConversion => 'Conversion';

  @override
  String get profileAxisDefense => 'Défense';

  @override
  String get profileAxisTactics => 'Tactique';

  @override
  String get profileAxisBlunderFree => 'Gaffes';

  @override
  String get profileAxisBlunderFreeGoal => 'Éviter les gaffes';

  @override
  String profileBlunderEvery(String moves) {
    return 'une gaffe tous les $moves coups';
  }

  @override
  String get profileBlunderNone => 'aucune gaffe';

  @override
  String profileBlunderRates(String mine, String theirs) {
    return 'Toi : $mine · Adversaires : $theirs';
  }

  @override
  String profileHowBlunderFree(int games) {
    return 'Un taux de gaffes inversé : moins tu fais de gaffes par coup joué, plus la note est haute. Une gaffe est un coup qui te fait perdre au moins 20 points de chances de gain ; les occasions manquées sont comptées à part, comme dans « Qualité des coups ». 6 gaffes pour 100 coups valent 50, et chaque fois que tu divises tes gaffes par deux, tu gagnes 20 points : 3 pour 100 coups valent 70, 1,5 pour 100 coups valent 90. Il faut au moins $games parties.';
  }

  @override
  String get profileGroupAccuracy => 'Précision des coups';

  @override
  String get profileGroupMoments => 'Moments décisifs';

  @override
  String profileHowConversion(int games) {
    return 'Parmi les parties où tu as eu au moins 80 % de chances de gain (environ 3,8 pions d\'avance), la part que tu as gagnées. Un gain lâché, une nulle ou une défaite au temps dans ces parties fait baisser la note. Il faut au moins $games parties de ce type.';
  }

  @override
  String profileHowDefense(int games) {
    return 'Parmi les parties où tes chances de gain sont tombées à 20 % ou moins (environ 3,8 pions de retard), la part que tu n\'as pas perdues (nulle ou gain). Il faut au moins $games parties de ce type.';
  }

  @override
  String profileHowTactics(int chances) {
    return 'Quand ton adversaire fait une erreur qui lui coûte au moins 10 points de chances de gain, la part des cas où tu la punis : ta réponse rend moins de 5 de ces points. Il faut au moins $chances erreurs de l\'adversaire.';
  }

  @override
  String get profileHowWinChances =>
      'Les chances de gain (de 0 à 100 %) viennent de l\'évaluation de chaque position par Stockfish (ou la base d\'ouvertures Lichess), avec la formule de Lichess.';

  @override
  String get profileScale =>
      'Sur le diagramme, toutes les branches ont la même échelle, qui donne plus de place aux notes élevées : chaque tiers du rayon couvre 0 à 50, 50 à 75, puis 75 à 100 (les cercles valent 50 et 75).';

  @override
  String get profileChartLabel =>
      'Diagramme en araignée de tes notes (précision par phase et moments décisifs), comparées à celles de tes adversaires';

  @override
  String profileStrength(String axis) {
    return 'Point fort : $axis';
  }

  @override
  String profileWeakness(String axis) {
    return 'À travailler : $axis';
  }

  @override
  String profileGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sur $count parties analysées',
      one: 'Sur 1 partie analysée',
    );
    return '$_temp0';
  }

  @override
  String get profileHowAccuracy =>
      'Chaque coup est évalué par Stockfish (ou la base d\'ouvertures Lichess). On mesure combien il te fait perdre de chances de gain, puis on le convertit en précision sur 100 avec la formule de Lichess : un coup parfait vaut 100, un coup qui fait perdre 10 points de chances de gain environ 64, une gaffe qui en fait perdre 30 environ 25.';

  @override
  String get profileTapHint =>
      'Touche une catégorie pour voir comment elle est calculée';

  @override
  String get profileLevel => 'Joueurs de ton niveau (moyenne)';

  @override
  String get profileLevelShort => 'Joueurs de\nton niveau';

  @override
  String profileLevelBase(
      int players, int games, int min, int max, int rating, String timeClass) {
    String _temp0 = intl.Intl.pluralLogic(
      players,
      locale: localeName,
      other: '$players joueurs',
      one: '1 joueur',
    );
    String _temp1 = intl.Intl.pluralLogic(
      games,
      locale: localeName,
      other: '$games parties',
      one: '1 partie',
    );
    return 'Joueurs de ton niveau : $_temp0 dont la médiane des classements en $timeClass sur 3 mois est entre $min et $max (la tienne : $rating), sur $_temp1';
  }

  @override
  String profileLevelTooFew(
      int players, int needed, int min, int max, String timeClass) {
    String _temp0 = intl.Intl.pluralLogic(
      players,
      locale: localeName,
      other: 'seulement $players joueurs',
      one: '1 seul joueur',
      zero: 'aucun joueur',
    );
    return 'Comparaison avec les joueurs de ton niveau ($min–$max en $timeClass) : $_temp0 dans la base pour l\'instant, il en faut $needed. En attendant, comparaison avec tes adversaires.';
  }

  @override
  String profileHowLevel(int width, int perPlayer) {
    return 'Joueurs de ton niveau : même calcul sur les parties classées des autres joueurs de la base dans ta cadence, ceux dont la médiane des classements sur 3 mois est à $width points ou moins de la tienne (la médiane résiste aux pointes et aux chutes de forme). Les $perPlayer parties les plus récentes de chacun au plus, pour qu\'aucun ne pèse plus que les autres.';
  }

  @override
  String profileAxisScores(String player, String opponents) {
    return 'Toi : $player · Adversaires : $opponents';
  }

  @override
  String profileAxisCases(int player, int opponents) {
    return 'Calculé sur $player situations pour toi et $opponents pour tes adversaires';
  }

  @override
  String get profileHowOpening =>
      'Moyenne de la précision de tes coups jusqu\'à ce que les deux camps aient sorti cavaliers et fous et bougé leur roi. Les coups connus de la théorie comptent aussi.';

  @override
  String get profileHowMiddlegame =>
      'Moyenne de la précision de tes coups entre la fin de l\'ouverture et l\'entrée en finale.';

  @override
  String get profileHowEndgame =>
      'Moyenne de la précision de tes coups une fois qu\'il reste au plus 6 pièces sur l\'échiquier (hors rois et pions).';

  @override
  String profileHowMinMoves(int moves) {
    return 'Les coups forcés (un seul coup possible) ne comptent pas, et il faut au moins $moves coups pour donner une note (sinon : —).';
  }

  @override
  String get profileHowTime =>
      'Moyenne de deux notes : la part des parties où tu n\'es jamais passé sous 10 % de ton temps de départ, et ta précision une fois en dessous. Il faut au moins 5 parties avec pendule ; pas de note en parties par correspondance.';

  @override
  String get profileHowOpponents =>
      'Tes adversaires : même calcul sur leurs coups dans les mêmes parties, tous adversaires confondus. La comparaison tient compte de ton niveau : c\'est l\'écart qui compte plus que la note elle-même.';

  @override
  String get prioritiesTitle => 'Tes priorités';

  @override
  String prioritiesScope(String timeClass) {
    return '$timeClass · 3 derniers mois · parties classées';
  }

  @override
  String get prioritiesIntro =>
      'Ce que tu gagnerais le plus à travailler d\'après tes statistiques, en commençant par ce qui semble te coûter le plus de parties.';

  @override
  String prioritiesLoading(int done, int total) {
    return 'Analyse de tes parties… $done sur $total. Les conseils sur tes gaffes, ta tactique et tes positions gagnantes arriveront à la fin.';
  }

  @override
  String get prioritiesIncomplete =>
      'L\'analyse de tes parties a été interrompue : il manque peut-être des conseils.';

  @override
  String get prioritiesNone =>
      'Aucun défaut ne ressort nettement de tes parties. Continue comme ça !';

  @override
  String prioritiesTooFew(int games) {
    return 'Il faut au moins $games parties classées pour te conseiller.';
  }

  @override
  String prioritiesSample(int games) {
    return 'Gaffes, tactique et positions gagnantes : d\'après tes $games dernières parties analysées par Stockfish.';
  }

  @override
  String get prioritiesSeeOpening => 'Voir l\'analyse de cette ouverture';

  @override
  String get prioritiesSeeBlunders => 'Voir tes gaffes';

  @override
  String get prioritiesSeeProfile => 'Voir ton profil';

  @override
  String priorityOpeningTitle(String opening) {
    return 'Ouverture à travailler : $opening';
  }

  @override
  String priorityOpeningFinding(String color, int games, int rate, int other) {
    String _temp0 = intl.Intl.selectLogic(
      color,
      {
        'white': 'Blancs',
        'other': 'Noirs',
      },
    );
    return 'C\'est ton ouverture la plus jouée avec les $_temp0 ($games parties), mais tu n\'y gagnes que $rate % du temps, contre $other % dans tes autres parties avec cette couleur.';
  }

  @override
  String priorityOpeningMistake(String move, String best) {
    return 'Commence par corriger un coup que tu répètes : au lieu de $move, joue $best.';
  }

  @override
  String get priorityOpeningSolid =>
      'Aucun coup répété n\'est en cause dans tes débuts de partie : travaille plutôt les plans du milieu de jeu qui en découle.';

  @override
  String get priorityOpeningGeneric =>
      'Le bloc « Améliorer son ouverture », plus bas, cherche le coup que tu répètes et qui te coûte le plus.';

  @override
  String get priorityAfterLossTitle => 'Fais une pause après une défaite';

  @override
  String priorityAfterLossFinding(int rate, int games, int other) {
    return 'Tu gagnes $rate % des $games parties commencées dans l\'heure qui suit une défaite, contre $other % en général.';
  }

  @override
  String get priorityAfterLossAdvice =>
      'Avant de relancer une partie, regarde ce qui a fait basculer la précédente ou arrête-toi quelques minutes.';

  @override
  String get priorityTimeTitle => 'Gère mieux ton temps';

  @override
  String priorityTimeFinding(int timeouts, int losses, int rate) {
    return '$timeouts de tes $losses défaites sont au temps ($rate %).';
  }

  @override
  String get priorityTimeAdvice =>
      'Joue plus vite les débuts de partie que tu connais et garde du temps pour la fin. Une cadence avec incrément peut aussi t\'aider.';

  @override
  String get priorityConversionTitle => 'Transforme tes positions gagnantes';

  @override
  String priorityConversionFinding(int rate, int games, int other) {
    return 'Tu gagnes $rate % des $games parties où tu as eu une position gagnante, contre $other % pour tes adversaires.';
  }

  @override
  String get priorityConversionAdvice =>
      'Quand tu as l\'avantage, échange des pièces, évite les complications et cherche d\'abord ce que ton adversaire menace.';

  @override
  String get priorityTacticsTitle => 'Profite des erreurs adverses';

  @override
  String priorityTacticsFinding(int rate, int chances, int other) {
    return 'Tu punis $rate % des $chances erreurs de tes adversaires, alors qu\'ils punissent $other % des tiennes.';
  }

  @override
  String get priorityTacticsAdvice =>
      'Fais régulièrement des exercices de tactique et, à chaque coup adverse, demande-toi ce qu\'il laisse sans défense.';

  @override
  String get priorityBlundersTitle => 'Réduis tes gaffes';

  @override
  String priorityBlundersFinding(String rate, String other) {
    return 'Tu fais $rate gaffes pour 100 coups, contre $other pour tes adversaires.';
  }

  @override
  String priorityBlundersHanging(int count, int total) {
    return '$count de tes $total gaffes laissent une pièce en prise.';
  }

  @override
  String priorityBlundersFork(int count, int total) {
    return '$count de tes $total gaffes permettent une fourchette.';
  }

  @override
  String priorityBlundersBackRank(int count, int total) {
    return '$count de tes $total gaffes permettent un mat du couloir.';
  }

  @override
  String get priorityBlundersAdvice =>
      'Avant chaque coup, cherche les échecs, les prises et les menaces de ton adversaire.';

  @override
  String get priorityBlundersHangingAdvice =>
      'Avant chaque coup, vérifie que toutes tes pièces restent défendues, surtout celle que tu déplaces.';

  @override
  String get priorityBlundersForkAdvice =>
      'Avant chaque coup, regarde les cases où un cavalier ou un pion adverse attaquerait deux de tes pièces.';

  @override
  String get priorityBlundersBackRankAdvice =>
      'Donne une case de fuite à ton roi (en avançant un pion devant lui) avant d\'envoyer tes tours à l\'attaque.';

  @override
  String goalNextTitle(int target, String timeClass) {
    return 'Ton objectif : $target Elo en $timeClass';
  }

  @override
  String goalRegainTitle(int target, String timeClass) {
    return 'Ton objectif : retrouver tes $target Elo en $timeClass';
  }

  @override
  String goalRising(int points) {
    return 'Tu progresses : +$points points en 3 mois.';
  }

  @override
  String goalGap(int current, int points, int wins) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points points',
      one: '1 point',
    );
    String _temp1 = intl.Intl.pluralLogic(
      wins,
      locale: localeName,
      other: '$wins victoires',
      one: '1 victoire',
    );
    return 'Tu es à $current : il te manque $_temp0, soit environ $_temp1 de plus que de défaites.';
  }

  @override
  String goalAccuracy(String mine, int rating, String theirs) {
    return 'Ta précision moyenne ($mine) est déjà au niveau des joueurs autour de $rating Elo ($theirs). Continue comme ça !';
  }

  @override
  String goalAccuracyNote(int games, int players) {
    return 'Sur tes $games dernières parties, comparées à $players joueurs. Un repère, pas une prédiction : la précision dépend aussi des adversaires.';
  }

  @override
  String goalKeep(String axis) {
    return 'À garder, ton point fort : $axis';
  }

  @override
  String goalBlunders(String current, String target) {
    return 'Vise $target gaffes pour 100 coups au lieu de $current : avant de jouer, cherche ce que ton adversaire menace.';
  }

  @override
  String goalClose(int target) {
    return 'Tu es aux portes des $target Elo !';
  }

  @override
  String get goalHowTitle => 'Pour y arriver';

  @override
  String get goalPuzzles =>
      'Fais quelques problèmes de tactique chaque jour, sans te presser : c\'est un bon moyen de gagner en précision.';

  @override
  String goalPuzzlesTheme(String motif) {
    String _temp0 = intl.Intl.selectLogic(
      motif,
      {
        'hangingPiece': 'sur les pièces en prise',
        'fork': 'sur les fourchettes',
        'other': 'sur le mat du couloir',
      },
    );
    return 'En priorité $_temp0, d\'après tes gaffes récentes.';
  }

  @override
  String get blundersTitle => 'Tes gaffes';

  @override
  String blundersScope(String timeClass, int count) {
    return '$timeClass · $count dernières parties classées';
  }

  @override
  String get blundersIntro =>
      'Les coups qui ont fait basculer tes parties : ce qu\'ils t\'ont coûté, comment l\'adversaire en a profité et à quel moment.';

  @override
  String blundersLoading(int done, int total) {
    return 'Analyse de tes parties… $done sur $total';
  }

  @override
  String blundersNone(int games) {
    String _temp0 = intl.Intl.pluralLogic(
      games,
      locale: localeName,
      other: '$games parties analysées',
      one: '1 partie analysée',
    );
    return 'Aucune gaffe sur $_temp0. Bravo !';
  }

  @override
  String blundersSummary(int blunders, int games) {
    String _temp0 = intl.Intl.pluralLogic(
      blunders,
      locale: localeName,
      other: '$blunders gaffes',
      one: '1 gaffe',
    );
    String _temp1 = intl.Intl.pluralLogic(
      games,
      locale: localeName,
      other: '$games parties',
      one: '1 partie',
    );
    return '$_temp0 en $_temp1';
  }

  @override
  String get blundersCostTitle => 'Ce qu\'elles t\'ont coûté';

  @override
  String get blundersMotifTitle => 'Comment l\'adversaire en a profité';

  @override
  String get blundersWhenTitle => 'À quel moment';

  @override
  String get blunderCostMateAllowed => 'Mat subi';

  @override
  String get blunderCostMateMissed => 'Mat manqué';

  @override
  String get blunderCostStalemate => 'Pat offert';

  @override
  String get blunderCostBadTrade => 'Mauvais échange';

  @override
  String get blunderCostQueen => 'Dame perdue';

  @override
  String get blunderCostRook => 'Tour perdue';

  @override
  String get blunderCostMinorPiece => 'Pièce perdue (cavalier ou fou)';

  @override
  String get blunderCostPromotionAllowed => 'Promotion laissée';

  @override
  String get blunderCostPromotionMissed => 'Promotion manquée';

  @override
  String get blunderCostOther => 'Autre (perte moins directe)';

  @override
  String get blunderMotifHangingPiece => 'Pièce laissée en prise';

  @override
  String get blunderMotifFork => 'Fourchette';

  @override
  String get blunderMotifBackRankMate => 'Mat du couloir';

  @override
  String get blundersNoMotif =>
      'Aucun motif simple reconnu (pièce en prise, fourchette, mat du couloir).';

  @override
  String get blundersTimePressure =>
      'Pressé par le temps (moins de 10 % du temps initial)';

  @override
  String get blundersThrownWins => 'Position gagnante lâchée';

  @override
  String blundersOfTotal(int count, int total) {
    return '$count sur $total';
  }

  @override
  String get blundersPhaseOpening => 'Ouverture';

  @override
  String get blundersPhaseMiddlegame => 'Milieu de partie';

  @override
  String get blundersPhaseEndgame => 'Finale';

  @override
  String get blundersByPhase => 'Par phase de la partie';

  @override
  String get blundersExampleHint =>
      'Touche une ligne pour voir un exemple sur l\'échiquier.';

  @override
  String blundersExampleTitle(String category) {
    return 'Exemple : $category';
  }

  @override
  String blundersExampleGame(String date, String opponent) {
    return 'Partie du $date contre $opponent';
  }

  @override
  String blundersExamplePlayed(String move) {
    return 'Tu joues $move';
  }

  @override
  String blundersExampleReply(String move) {
    return 'L\'adversaire répond $move';
  }

  @override
  String blundersExampleBest(String move) {
    return 'Mieux : $move';
  }

  @override
  String blundersExampleOf(int index, int total) {
    return 'Exemple $index sur $total';
  }

  @override
  String blundersBoardLabel(String move) {
    return 'Échiquier : ta gaffe $move (flèche rouge), la réponse de l\'adversaire (flèche orange) et le meilleur coup (flèche verte)';
  }

  @override
  String get openingImprovementTitle => 'Améliorer son ouverture';

  @override
  String openingImprovementScope(String timeClass) {
    return '$timeClass · 3 derniers mois · parties classées';
  }

  @override
  String get openingImprovementIntro =>
      'Dans ton ouverture la plus jouée avec chaque couleur (ou celle choisie dans les filtres), on cherche un coup que tu répètes et qui te fait perdre l\'avantage, et le coup à jouer à la place.';

  @override
  String get openingImprovementNoGames =>
      'Aucune partie classée sur les 3 derniers mois.';

  @override
  String get openingImprovementError =>
      'L\'analyse des positions est indisponible pour le moment. Réessaie dans une minute.';

  @override
  String get openingImprovementPaused =>
      'Lichess reçoit trop de demandes depuis ta connexion : l\'analyse reprendra toute seule dans une minute.';

  @override
  String get openingImprovementRateLimited =>
      'Lichess limite pour l\'instant les demandes depuis ta connexion. Réessaie dans quelques minutes.';

  @override
  String get openingImprovementSource =>
      'Évaluations du moteur : base cloud de Lichess.';

  @override
  String get openingImprovementSourceWithEngine =>
      'Évaluations du moteur : base cloud de Lichess, et Stockfish dans ton navigateur pour les positions qu\'elle n\'a pas pu donner.';

  @override
  String openingImprovementLoading(String percent) {
    return 'Analyse de tes ouvertures… $percent';
  }

  @override
  String get openingImprovementNoColorGames =>
      'Aucune partie avec cette couleur.';

  @override
  String openingImprovementColorHeader(
      String color, String opening, num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count parties',
      one: '$count partie',
    );
    return '$color : $opening ($_temp0)';
  }

  @override
  String get openingImprovementNotEnough =>
      'Pas assez de parties dans cette ouverture pour repérer un coup répété.';

  @override
  String get openingImprovementSolid =>
      'Ton ouverture tient la route : aucun coup répété ne te fait perdre l\'avantage.';

  @override
  String get sanPieceLetters => 'CFTDR';

  @override
  String openingImprovementBoardLabel(String move, String best) {
    return 'Échiquier : ton coup $move (flèche rouge), meilleur coup $best (flèche verte)';
  }

  @override
  String get openingImprovementAtStart => 'Dès ton premier coup :';

  @override
  String openingImprovementAfter(String line) {
    return 'Après $line :';
  }

  @override
  String openingImprovementYouPlay(String move) {
    return 'Tu joues souvent $move';
  }

  @override
  String openingImprovementRepeats(int count, num losses) {
    String _temp0 = intl.Intl.pluralLogic(
      losses,
      locale: localeName,
      other: 'dont $losses défaites',
      one: 'dont $losses défaite',
      zero: 'aucune défaite',
    );
    return '$count fois, $_temp0';
  }

  @override
  String openingImprovementBetter(String move) {
    return 'Mieux : $move';
  }

  @override
  String openingImprovementEval(String before, String after) {
    return 'Évaluation du moteur : $before avant ton coup, $after après.';
  }

  @override
  String get openingReplayStart => 'Position de départ';

  @override
  String get openingReplayPrevious => 'Coup précédent';

  @override
  String get openingReplayNext => 'Coup suivant';

  @override
  String get openingReplayPlay => 'Rejouer l\'ouverture';

  @override
  String get openingReplayPause => 'Pause';

  @override
  String get openingReplayMistake => 'Position à corriger';

  @override
  String get moveQualityOpponentsShort => 'Adv.';

  @override
  String get moveQualityOpponentsRing =>
      'Anneau extérieur : tes adversaires dans les mêmes parties';

  @override
  String get comparisonLabel => 'Comparer à';

  @override
  String get comparisonOpponents => 'Adversaires';

  @override
  String get comparisonLevel => 'Joueurs de même niveau';

  @override
  String get comparisonSummaryLevel => 'vs même niveau';

  @override
  String get profileIntroLevel =>
      'Ta note sur 100 pour la précision de tes coups dans chaque phase et dans les moments décisifs (conversion, défense, tactique, gaffes, temps), comparée à la moyenne des joueurs de ton niveau.';

  @override
  String get profileLevelUnavailable =>
      'Joueurs de ton niveau indisponibles pour l\'instant : comparaison avec tes adversaires.';

  @override
  String profileAxisScoresLevel(String player, String opponents) {
    return 'Toi : $player · Joueurs de ton niveau : $opponents';
  }

  @override
  String profileBlunderRatesLevel(String mine, String theirs) {
    return 'Toi : $mine · Joueurs de ton niveau : $theirs';
  }

  @override
  String profileAxisCasesLevel(int player, int opponents) {
    return 'Calculé sur $player situations pour toi et $opponents pour les joueurs de ton niveau';
  }

  @override
  String get moveQualityLevelSoon =>
      'Joueurs de ton niveau indisponibles pour l\'instant : comparaison avec tes adversaires.';

  @override
  String get comparisonNone => 'Aucune';

  @override
  String get comparisonSummaryNone => 'sans comparaison';

  @override
  String get comparisonHint =>
      'Touche le choix sélectionné pour n\'afficher que toi.';

  @override
  String get profileIntroAlone =>
      'Ta note sur 100 pour la précision de tes coups dans chaque phase et dans les moments décisifs (conversion, défense, tactique, gaffes, temps).';

  @override
  String profileAxisScoreAlone(String player) {
    return 'Toi : $player';
  }

  @override
  String profileBlunderRateAlone(String mine) {
    return 'Toi : $mine';
  }

  @override
  String profileAxisCasesAlone(int player) {
    return 'Calculé sur $player situations';
  }

  @override
  String get moveQualityLevelShort => 'Niv.';

  @override
  String get moveQualityLevelRing =>
      'Anneau extérieur : joueurs de ton niveau (moyenne)';

  @override
  String get moveQualityLevelNoTimeClass =>
      'Choisis une cadence pour te comparer aux joueurs de ton niveau : en attendant, comparaison avec tes adversaires.';

  @override
  String moveQualityLevelBase(
      int players, int games, int min, int max, String timeClass) {
    return 'Joueurs de ton niveau : $players joueurs dont la médiane des classements en $timeClass sur 3 mois est entre $min et $max, sur $games parties.';
  }

  @override
  String moveQualityLevelTooFew(
      int players, int needed, int min, int max, String timeClass) {
    String _temp0 = intl.Intl.pluralLogic(
      players,
      locale: localeName,
      other: 'seulement $players joueurs',
      one: '1 seul joueur',
      zero: 'aucun joueur',
    );
    return 'Joueurs de ton niveau ($min–$max en $timeClass) : $_temp0 avec ces données pour l\'instant, il en faut $needed. En attendant, comparaison avec tes adversaires.';
  }

  @override
  String get qualityTrendTitle => 'Évolution de ta qualité de jeu';

  @override
  String qualityTrendIntro(int weeks, int perWeek) {
    return 'Ta précision et celle de tes adversaires sur les $weeks dernières semaines, selon les filtres. Les parties déjà analysées sont reprises ; $perWeek par semaine suffisent pour voir une tendance.';
  }

  @override
  String qualityTrendMainTimeClass(String timeClass) {
    return 'Une seule cadence à la fois, la précision ne se comparant pas d\'une cadence à l\'autre : ici ta cadence la plus jouée ($timeClass). Pour une autre, choisis-la dans le filtre « Cadence ».';
  }

  @override
  String get qualityTrendNoGames => 'Aucune partie pour ces filtres.';

  @override
  String get qualityTrendLoading => 'Lecture des parties déjà analysées…';

  @override
  String get qualityTrendYourAccuracy => 'Ta précision';

  @override
  String get qualityTrendOpponentAccuracy => 'Précision de tes adversaires';

  @override
  String get qualityTrendOpponentRating => 'Leur classement moyen';

  @override
  String get qualityTrendStable => 'stable';

  @override
  String get qualityTrendNoTrend => 'pas assez de semaines';

  @override
  String get qualityTrendYou => 'Toi';

  @override
  String get qualityTrendOpponents => 'Adversaires';

  @override
  String qualityTrendFewGames(int count) {
    return 'Moins de $count parties';
  }

  @override
  String get qualityTrendRatingTitle => 'Classement moyen de tes adversaires';

  @override
  String qualityTrendWeek(String date, int games) {
    String _temp0 = intl.Intl.pluralLogic(
      games,
      locale: localeName,
      other: '$games parties',
      one: '1 partie',
    );
    return 'Semaine du $date · $_temp0';
  }

  @override
  String qualityTrendGames(int analysed, int reused) {
    String _temp0 = intl.Intl.pluralLogic(
      analysed,
      locale: localeName,
      other: '$analysed parties analysées',
      one: '1 partie analysée',
    );
    return '$_temp0 sur la période, dont $reused déjà analysées avant.';
  }

  @override
  String qualityTrendAnalyse(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count parties',
      one: '1 partie',
    );
    return 'Analyser $_temp0 pour compléter les semaines';
  }

  @override
  String get qualityTrendPlayerDown =>
      'Ton jeu baisse depuis le début de la période.';

  @override
  String get qualityTrendPlayerStable =>
      'Ton jeu ne bouge pas nettement sur la période.';

  @override
  String get qualityTrendPlayerUp =>
      'Tu joues mieux qu\'au début de la période.';

  @override
  String get qualityTrendOpponentsUpRatingUp =>
      'Tes adversaires jouent mieux, mais leur classement a aussi monté : rien d\'anormal.';

  @override
  String get qualityTrendOpponentsUpRatingStable =>
      'Tes adversaires jouent mieux à classement égal : ils sont plus forts qu\'avant.';

  @override
  String get qualityTrendOpponentsUpRatingDown =>
      'Tes adversaires ont un classement plus bas mais jouent mieux : à classement égal, ils sont nettement plus forts.';

  @override
  String get qualityTrendOpponentsStableRatingUp =>
      'Tes adversaires ont un classement plus haut mais ne jouent pas mieux : à classement égal, ils sont un peu moins forts.';

  @override
  String get qualityTrendOpponentsStableRatingStable =>
      'Tes adversaires jouent comme au début de la période, à classement égal.';

  @override
  String get qualityTrendOpponentsStableRatingDown =>
      'Tes adversaires ont un classement plus bas mais jouent aussi bien : à classement égal, ils sont plus forts qu\'avant.';

  @override
  String get qualityTrendOpponentsDownRatingUp =>
      'Tes adversaires ont un classement plus haut mais jouent moins bien : à classement égal, ils sont nettement moins forts.';

  @override
  String get qualityTrendOpponentsDownRatingStable =>
      'Tes adversaires jouent moins bien à classement égal : ils sont moins forts qu\'avant.';

  @override
  String get qualityTrendOpponentsDownRatingDown =>
      'Tes adversaires jouent moins bien, mais leur classement a aussi baissé : rien d\'anormal.';

  @override
  String qualityTrendVerdictUnknown(int weeks) {
    return 'Il faut des parties analysées sur au moins $weeks semaines pour voir une tendance.';
  }

  @override
  String get moveQualityTitle => 'Qualité des coups';

  @override
  String moveQualityIntro(int count) {
    return 'Vos dernières parties selon les filtres, analysées par tranches de $count par le moteur Stockfish, directement dans votre navigateur.';
  }

  @override
  String moveQualityProgress(int current, int total, String percent) {
    return 'Analyse de la partie $current sur $total… $percent';
  }

  @override
  String get moveQualityNoGames => 'Aucune partie pour ces filtres.';

  @override
  String get moveQualityError => 'L\'analyse a été interrompue.';

  @override
  String moveQualityMoves(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'coups',
      one: 'coup',
    );
    return '$_temp0';
  }

  @override
  String moveQualityGames(int analysed, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total parties analysées',
      one: '$total partie analysée',
    );
    return '$analysed sur $_temp0';
  }

  @override
  String get moveQualitySource =>
      'Moteur : Stockfish 19 lite (licence GPL v3), et base d\'ouvertures de Lichess.';

  @override
  String get moveQualityTheory => 'Théorie';

  @override
  String get moveQualityGenius => 'Génial';

  @override
  String get moveQualityGreat => 'Remarquable';

  @override
  String get moveQualityOnlyMove => 'Seul coup';

  @override
  String get moveQualityPerfect => 'Parfait';

  @override
  String get moveQualityVeryGood => 'Très bon';

  @override
  String get moveQualityDecent => 'Correct';

  @override
  String get moveQualityImprecise => 'Imprécis';

  @override
  String get moveQualityMistake => 'Erreur';

  @override
  String get moveQualityMiss => 'Occasion manquée';

  @override
  String get moveQualityBlunder => 'Gaffe';

  @override
  String get moveQualityViewSimple => 'Simple';

  @override
  String get moveQualityViewDetailed => 'Détaillé';

  @override
  String get moveQualityGroupGood => 'Bons coups';

  @override
  String get moveQualityGroupBad => 'Imprécisions et erreurs';

  @override
  String get moveQualityGroupBlunder => 'Gaffes';

  @override
  String moveQualityBlundersPerGame(int blunders, int games, String perGame) {
    String _temp0 = intl.Intl.pluralLogic(
      blunders,
      locale: localeName,
      other: '$blunders gaffes',
      one: '1 gaffe',
    );
    String _temp1 = intl.Intl.pluralLogic(
      games,
      locale: localeName,
      other: '$games parties',
      one: '1 partie',
    );
    return '$_temp0 en $_temp1 : $perGame par partie';
  }

  @override
  String moveQualityNoBlunders(int games) {
    String _temp0 = intl.Intl.pluralLogic(
      games,
      locale: localeName,
      other: '$games parties',
      one: '1 partie',
    );
    return 'Aucune gaffe en $_temp0';
  }

  @override
  String moveQualityMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count parties supplémentaires',
      one: '1 partie supplémentaire',
    );
    return 'Analyser $_temp0';
  }

  @override
  String get moveQualityStop => 'Interrompre';

  @override
  String get moveQualityResume => 'Reprendre l\'analyse';

  @override
  String get comparisonPlayer => 'Un autre joueur';

  @override
  String get comparisonPlayerField => 'Pseudo chess.com';

  @override
  String get comparisonPlayerSearch => 'Chercher ce joueur';

  @override
  String get comparisonPlayerChange => 'Changer de joueur';

  @override
  String comparisonPlayerFound(int games) {
    String _temp0 = intl.Intl.pluralLogic(
      games,
      locale: localeName,
      other: '$games parties récentes',
      one: '1 partie récente',
    );
    return '$_temp0';
  }

  @override
  String comparisonPlayerNotFound(String name) {
    return 'Aucun joueur « $name » sur chess.com.';
  }

  @override
  String comparisonPlayerNoGames(String name) {
    return '$name n\'a joué aucune partie ces derniers mois.';
  }

  @override
  String get comparisonPlayerSame =>
      'C\'est le joueur déjà affiché : choisis-en un autre.';

  @override
  String get comparisonPlayerUnavailable =>
      'chess.com ne répond pas pour l\'instant. Réessaie dans un moment.';

  @override
  String comparisonSummaryPlayer(String name) {
    return 'vs $name';
  }

  @override
  String get comparedPlayerMissing =>
      'Cherche un joueur dans « Comparer à » : en attendant, comparaison avec tes adversaires.';

  @override
  String comparedPlayerNoTimeClass(String name) {
    return 'Choisis une cadence pour te comparer à $name : en attendant, comparaison avec tes adversaires.';
  }

  @override
  String comparedPlayerNoGames(String name, String timeClass) {
    return '$name n\'a pas de partie en $timeClass pour ces filtres : comparaison avec tes adversaires.';
  }

  @override
  String comparedPlayerBase(
      String name, String rating, String mine, String timeClass, int games) {
    String _temp0 = intl.Intl.pluralLogic(
      games,
      locale: localeName,
      other: '$games parties analysées',
      one: '1 partie analysée',
    );
    return '$name : classement $rating en $timeClass (toi : $mine), médianes sur 3 mois. $_temp0, toutes ouvertures.';
  }

  @override
  String comparedPlayerLoading(String name, int done, int total) {
    return 'Analyse des parties de $name… $done sur $total';
  }

  @override
  String comparedPlayerWaiting(String name) {
    return 'Les parties de $name seront analysées après les tiennes.';
  }

  @override
  String comparedPlayerUnreadable(String name) {
    return 'Les parties de $name n\'ont pas pu être analysées : comparaison avec tes adversaires.';
  }

  @override
  String comparedPlayerRing(String name) {
    return 'Anneau extérieur : $name';
  }

  @override
  String comparedPlayerValues(String mine, String name, String theirs) {
    return 'Toi : $mine · $name : $theirs';
  }

  @override
  String comparedPlayerCases(int mine, int theirs, String name) {
    return 'Calculé sur $mine situations pour toi et $theirs pour $name';
  }

  @override
  String comparedPlayerHow(String name, int games) {
    return '$name : même calcul sur ses $games dernières parties classées au plus dans la même cadence, sur 3 mois, toutes ouvertures. Vous n\'affrontez pas les mêmes adversaires : tiens compte de vos classements.';
  }
}
