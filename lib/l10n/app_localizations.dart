import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    ...GlobalMaterialLocalizations.delegates,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fr')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Chess Stats'**
  String get appTitle;

  /// No description provided for @appLogo.
  ///
  /// In en, this message translates to:
  /// **'Chess Stats logo'**
  String get appLogo;

  /// Titre de la page de statistiques, avec le pseudo du joueur
  ///
  /// In en, this message translates to:
  /// **'Chess Stats: {username}'**
  String statsTitle(String username);

  /// No description provided for @enterUsername.
  ///
  /// In en, this message translates to:
  /// **'Enter your Chess.com username'**
  String get enterUsername;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Hikaru'**
  String get searchHint;

  /// Tooltip of the cross next to an already viewed player, under the search field
  ///
  /// In en, this message translates to:
  /// **'Remove {username} from the list'**
  String removeRecentPlayer(String username);

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @periodOneMonth.
  ///
  /// In en, this message translates to:
  /// **'1 month'**
  String get periodOneMonth;

  /// No description provided for @periodThreeMonths.
  ///
  /// In en, this message translates to:
  /// **'3 months'**
  String get periodThreeMonths;

  /// Exact dates of the selected period, under the period selector
  ///
  /// In en, this message translates to:
  /// **'from {start} to {end}'**
  String periodRange(String start, String end);

  /// No description provided for @switchToDarkMode.
  ///
  /// In en, this message translates to:
  /// **'Switch to dark mode'**
  String get switchToDarkMode;

  /// No description provided for @switchToLightMode.
  ///
  /// In en, this message translates to:
  /// **'Switch to light mode'**
  String get switchToLightMode;

  /// No description provided for @errorFetchingStats.
  ///
  /// In en, this message translates to:
  /// **'Error fetching statistics'**
  String get errorFetchingStats;

  /// No description provided for @playedOpenings.
  ///
  /// In en, this message translates to:
  /// **'Played openings'**
  String get playedOpenings;

  /// No description provided for @gamesPlayed.
  ///
  /// In en, this message translates to:
  /// **'Games Played'**
  String get gamesPlayed;

  /// No description provided for @wins.
  ///
  /// In en, this message translates to:
  /// **'Wins'**
  String get wins;

  /// No description provided for @losses.
  ///
  /// In en, this message translates to:
  /// **'Losses'**
  String get losses;

  /// No description provided for @draws.
  ///
  /// In en, this message translates to:
  /// **'Draws'**
  String get draws;

  /// No description provided for @colorStats.
  ///
  /// In en, this message translates to:
  /// **'Win statistics'**
  String get colorStats;

  /// No description provided for @colorStatsComparedRatings.
  ///
  /// In en, this message translates to:
  /// **'Rating in {timeClass}: {theirs} for {name}, {mine} for you (3-month medians).'**
  String colorStatsComparedRatings(
      String name, String theirs, String mine, String timeClass);

  /// No description provided for @colorStatsNamed.
  ///
  /// In en, this message translates to:
  /// **'{name}: {rates}'**
  String colorStatsNamed(String name, String rates);

  /// No description provided for @colorStatsComparedHow.
  ///
  /// In en, this message translates to:
  /// **'Same filters for {name}, opening included. You do not face the same opponents: the win rate does not tell who is stronger.'**
  String colorStatsComparedHow(String name);

  /// No description provided for @withWhite.
  ///
  /// In en, this message translates to:
  /// **'With White'**
  String get withWhite;

  /// No description provided for @withBlack.
  ///
  /// In en, this message translates to:
  /// **'With Black'**
  String get withBlack;

  /// No description provided for @countryStats.
  ///
  /// In en, this message translates to:
  /// **'Statistics by Country'**
  String get countryStats;

  /// No description provided for @played.
  ///
  /// In en, this message translates to:
  /// **'Games Played: {count}'**
  String played(int count);

  /// No description provided for @countryRankColumn.
  ///
  /// In en, this message translates to:
  /// **'#'**
  String get countryRankColumn;

  /// No description provided for @countryColumn.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get countryColumn;

  /// No description provided for @opponentsColumn.
  ///
  /// In en, this message translates to:
  /// **'Opponents'**
  String get opponentsColumn;

  /// No description provided for @timeClassLabel.
  ///
  /// In en, this message translates to:
  /// **'Time control'**
  String get timeClassLabel;

  /// No description provided for @timeClassAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get timeClassAll;

  /// No description provided for @timeClassBullet.
  ///
  /// In en, this message translates to:
  /// **'Bullet'**
  String get timeClassBullet;

  /// No description provided for @timeClassBlitz.
  ///
  /// In en, this message translates to:
  /// **'Blitz'**
  String get timeClassBlitz;

  /// No description provided for @timeClassRapid.
  ///
  /// In en, this message translates to:
  /// **'Rapid'**
  String get timeClassRapid;

  /// No description provided for @noCountryData.
  ///
  /// In en, this message translates to:
  /// **'No games for this time control'**
  String get noCountryData;

  /// No description provided for @countryStatsLoading.
  ///
  /// In en, this message translates to:
  /// **'Looking up your opponents\' countries…'**
  String get countryStatsLoading;

  /// No description provided for @openingColumn.
  ///
  /// In en, this message translates to:
  /// **'Opening'**
  String get openingColumn;

  /// No description provided for @ratingEvolution.
  ///
  /// In en, this message translates to:
  /// **'Rating progress'**
  String get ratingEvolution;

  /// No description provided for @ratingCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current rating'**
  String get ratingCurrent;

  /// No description provided for @ratingSincePeriodStart.
  ///
  /// In en, this message translates to:
  /// **'since the start of the period'**
  String get ratingSincePeriodStart;

  /// No description provided for @noRatingData.
  ///
  /// In en, this message translates to:
  /// **'No rated games for this time control'**
  String get noRatingData;

  /// No description provided for @countryResultRates.
  ///
  /// In en, this message translates to:
  /// **'W {win} · D {draw} · L {loss}'**
  String countryResultRates(String win, String draw, String loss);

  /// No description provided for @noLossData.
  ///
  /// In en, this message translates to:
  /// **'No losses for this time control'**
  String get noLossData;

  /// No description provided for @lossCauseValue.
  ///
  /// In en, this message translates to:
  /// **'{count} ({percent})'**
  String lossCauseValue(int count, String percent);

  /// No description provided for @timeManagement.
  ///
  /// In en, this message translates to:
  /// **'Time management in losses'**
  String get timeManagement;

  /// No description provided for @timeGapAverage.
  ///
  /// In en, this message translates to:
  /// **'When you lose, this is your average clock gap with the opponent at the end of the game:'**
  String get timeGapAverage;

  /// No description provided for @timeTimeout.
  ///
  /// In en, this message translates to:
  /// **'Lost on time'**
  String get timeTimeout;

  /// No description provided for @timeBehind.
  ///
  /// In en, this message translates to:
  /// **'Behind on the clock'**
  String get timeBehind;

  /// No description provided for @timeBalanced.
  ///
  /// In en, this message translates to:
  /// **'Even on the clock'**
  String get timeBalanced;

  /// No description provided for @timeAhead.
  ///
  /// In en, this message translates to:
  /// **'Ahead on the clock'**
  String get timeAhead;

  /// No description provided for @timeThresholdNote.
  ///
  /// In en, this message translates to:
  /// **'Significant gap: more than 10% of the initial time'**
  String get timeThresholdNote;

  /// No description provided for @drawStats.
  ///
  /// In en, this message translates to:
  /// **'Draws'**
  String get drawStats;

  /// No description provided for @noDrawData.
  ///
  /// In en, this message translates to:
  /// **'No draws with these filters'**
  String get noDrawData;

  /// No description provided for @drawTotal.
  ///
  /// In en, this message translates to:
  /// **'{draws, plural, =1{1 draw} other{{draws} draws}} out of {games, plural, =1{1 game} other{{games} games}} ({percent})'**
  String drawTotal(int draws, int games, String percent);

  /// No description provided for @drawRepetition.
  ///
  /// In en, this message translates to:
  /// **'Repetition'**
  String get drawRepetition;

  /// No description provided for @drawAgreement.
  ///
  /// In en, this message translates to:
  /// **'Mutual agreement'**
  String get drawAgreement;

  /// No description provided for @drawStalemate.
  ///
  /// In en, this message translates to:
  /// **'Stalemate'**
  String get drawStalemate;

  /// No description provided for @drawPlayerOutOfTime.
  ///
  /// In en, this message translates to:
  /// **'Out of time, but the opponent could no longer checkmate'**
  String get drawPlayerOutOfTime;

  /// No description provided for @drawOpponentOutOfTime.
  ///
  /// In en, this message translates to:
  /// **'Opponent out of time, but no material left to checkmate them'**
  String get drawOpponentOutOfTime;

  /// No description provided for @drawWinMissed.
  ///
  /// In en, this message translates to:
  /// **'Wins missed'**
  String get drawWinMissed;

  /// No description provided for @drawDefeatAvoided.
  ///
  /// In en, this message translates to:
  /// **'Losses avoided'**
  String get drawDefeatAvoided;

  /// No description provided for @drawBalanced.
  ///
  /// In en, this message translates to:
  /// **'Balanced draws'**
  String get drawBalanced;

  /// No description provided for @drawCausesTitle.
  ///
  /// In en, this message translates to:
  /// **'Reasons'**
  String get drawCausesTitle;

  /// No description provided for @drawBalanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Good or bad news'**
  String get drawBalanceTitle;

  /// No description provided for @drawBalanceNote.
  ///
  /// In en, this message translates to:
  /// **'Based on the position at the end of the game: winning from 75% winning chances, losing at 25% or less.'**
  String get drawBalanceNote;

  /// No description provided for @drawBalancePending.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 draw left to assess…} other{{count} draws left to assess…}}'**
  String drawBalancePending(int count);

  /// No description provided for @drawBalanceUnknown.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 draw could not be assessed} other{{count} draws could not be assessed}}'**
  String drawBalanceUnknown(int count);

  /// No description provided for @drawInsufficientMaterial.
  ///
  /// In en, this message translates to:
  /// **'Insufficient material on both sides'**
  String get drawInsufficientMaterial;

  /// No description provided for @drawFiftyMoves.
  ///
  /// In en, this message translates to:
  /// **'50-move rule'**
  String get drawFiftyMoves;

  /// No description provided for @drawOther.
  ///
  /// In en, this message translates to:
  /// **'Other reason'**
  String get drawOther;

  /// No description provided for @countryUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown country'**
  String get countryUnknown;

  /// Nom du pays à partir de son code chess.com (ISO 3166-1 ou code spécial X…).
  ///
  /// In en, this message translates to:
  /// **'{code, select, AD{Andorra} AE{United Arab Emirates} AF{Afghanistan} AG{Antigua and Barbuda} AI{Anguilla} AL{Albania} AM{Armenia} AO{Angola} AQ{Antarctica} AR{Argentina} AS{American Samoa} AT{Austria} AU{Australia} AW{Aruba} AX{Åland Islands} AZ{Azerbaijan} BA{Bosnia and Herzegovina} BB{Barbados} BD{Bangladesh} BE{Belgium} BF{Burkina Faso} BG{Bulgaria} BH{Bahrain} BI{Burundi} BJ{Benin} BL{Saint Barthélemy} BM{Bermuda} BN{Brunei} BO{Bolivia} BQ{Caribbean Netherlands} BR{Brazil} BS{Bahamas} BT{Bhutan} BV{Bouvet Island} BW{Botswana} BY{Belarus} BZ{Belize} CA{Canada} CC{Cocos (Keeling) Islands} CD{DR Congo} CF{Central African Republic} CG{Congo} CH{Switzerland} CI{Côte d\'Ivoire} CK{Cook Islands} CL{Chile} CM{Cameroon} CN{China} CO{Colombia} CR{Costa Rica} CU{Cuba} CV{Cape Verde} CW{Curaçao} CX{Christmas Island} CY{Cyprus} CZ{Czechia} DE{Germany} DJ{Djibouti} DK{Denmark} DM{Dominica} DO{Dominican Republic} DZ{Algeria} EC{Ecuador} EE{Estonia} EG{Egypt} EH{Western Sahara} ER{Eritrea} ES{Spain} ET{Ethiopia} FI{Finland} FJ{Fiji} FK{Falkland Islands} FM{Micronesia} FO{Faroe Islands} FR{France} GA{Gabon} GB{United Kingdom} GD{Grenada} GE{Georgia} GF{French Guiana} GG{Guernsey} GH{Ghana} GI{Gibraltar} GL{Greenland} GM{Gambia} GN{Guinea} GP{Guadeloupe} GQ{Equatorial Guinea} GR{Greece} GS{South Georgia and the South Sandwich Islands} GT{Guatemala} GU{Guam} GW{Guinea-Bissau} GY{Guyana} HK{Hong Kong} HM{Heard Island and McDonald Islands} HN{Honduras} HR{Croatia} HT{Haiti} HU{Hungary} ID{Indonesia} IE{Ireland} IL{Israel} IM{Isle of Man} IN{India} IO{British Indian Ocean Territory} IQ{Iraq} IR{Iran} IS{Iceland} IT{Italy} JE{Jersey} JM{Jamaica} JO{Jordan} JP{Japan} KE{Kenya} KG{Kyrgyzstan} KH{Cambodia} KI{Kiribati} KM{Comoros} KN{Saint Kitts and Nevis} KP{North Korea} KR{South Korea} KW{Kuwait} KY{Cayman Islands} KZ{Kazakhstan} LA{Laos} LB{Lebanon} LC{Saint Lucia} LI{Liechtenstein} LK{Sri Lanka} LR{Liberia} LS{Lesotho} LT{Lithuania} LU{Luxembourg} LV{Latvia} LY{Libya} MA{Morocco} MC{Monaco} MD{Moldova} ME{Montenegro} MF{Saint Martin} MG{Madagascar} MH{Marshall Islands} MK{North Macedonia} ML{Mali} MM{Myanmar} MN{Mongolia} MO{Macao} MP{Northern Mariana Islands} MQ{Martinique} MR{Mauritania} MS{Montserrat} MT{Malta} MU{Mauritius} MV{Maldives} MW{Malawi} MX{Mexico} MY{Malaysia} MZ{Mozambique} NA{Namibia} NC{New Caledonia} NE{Niger} NF{Norfolk Island} NG{Nigeria} NI{Nicaragua} NL{Netherlands} NO{Norway} NP{Nepal} NR{Nauru} NU{Niue} NZ{New Zealand} OM{Oman} PA{Panama} PE{Peru} PF{French Polynesia} PG{Papua New Guinea} PH{Philippines} PK{Pakistan} PL{Poland} PM{Saint Pierre and Miquelon} PN{Pitcairn Islands} PR{Puerto Rico} PS{Palestine} PT{Portugal} PW{Palau} PY{Paraguay} QA{Qatar} RE{Réunion} RO{Romania} RS{Serbia} RU{Russia} RW{Rwanda} SA{Saudi Arabia} SB{Solomon Islands} SC{Seychelles} SD{Sudan} SE{Sweden} SG{Singapore} SH{Saint Helena} SI{Slovenia} SJ{Svalbard and Jan Mayen} SK{Slovakia} SL{Sierra Leone} SM{San Marino} SN{Senegal} SO{Somalia} SR{Suriname} SS{South Sudan} ST{São Tomé and Príncipe} SV{El Salvador} SX{Sint Maarten} SY{Syria} SZ{Eswatini} TC{Turks and Caicos Islands} TD{Chad} TF{French Southern Territories} TG{Togo} TH{Thailand} TJ{Tajikistan} TK{Tokelau} TL{Timor-Leste} TM{Turkmenistan} TN{Tunisia} TO{Tonga} TR{Turkey} TT{Trinidad and Tobago} TV{Tuvalu} TW{Taiwan} TZ{Tanzania} UA{Ukraine} UG{Uganda} UM{U.S. Outlying Islands} US{United States} UY{Uruguay} UZ{Uzbekistan} VA{Vatican City} VC{Saint Vincent and the Grenadines} VE{Venezuela} VG{British Virgin Islands} VI{U.S. Virgin Islands} VN{Vietnam} VU{Vanuatu} WF{Wallis and Futuna} WS{Samoa} YE{Yemen} YT{Mayotte} ZA{South Africa} ZM{Zambia} ZW{Zimbabwe} EU{European Union} XA{Canary Islands} XB{Basque Country} XC{Catalonia} XE{England} XG{Galicia} XK{Kosovo} XP{Palestine} XS{Scotland} XW{Wales} XX{International} other{{code}}}'**
  String countryName(String code);

  /// No description provided for @countryMapHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a country to see how many games you played against it. Pinch or use the buttons to zoom.'**
  String get countryMapHint;

  /// Bulle d’un pays de la carte, 2e ligne : nombre de parties.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{0 games} =1{1 game} other{{count} games}}'**
  String countryMapGames(int count);

  /// No description provided for @countryMapLegend.
  ///
  /// In en, this message translates to:
  /// **'Games played'**
  String get countryMapLegend;

  /// No description provided for @countryMapZoomIn.
  ///
  /// In en, this message translates to:
  /// **'Zoom in'**
  String get countryMapZoomIn;

  /// No description provided for @countryMapZoomOut.
  ///
  /// In en, this message translates to:
  /// **'Zoom out'**
  String get countryMapZoomOut;

  /// No description provided for @countryMapReset.
  ///
  /// In en, this message translates to:
  /// **'Reset view'**
  String get countryMapReset;

  /// Pays joués qui ne figurent pas sur la carte (International, pays inconnu…).
  ///
  /// In en, this message translates to:
  /// **'Not shown on the map: {countries}'**
  String countryMapNotShown(String countries);

  /// Un pays hors carte avec son nombre de parties, ex. International (3 parties).
  ///
  /// In en, this message translates to:
  /// **'{country} ({count, plural, =0{0 games} =1{1 game} other{{count} games}})'**
  String countryMapNotShownItem(String country, int count);

  /// Infobulle du marqueur posé sur les 3 pays les plus rencontrés (rang 1 à 3).
  ///
  /// In en, this message translates to:
  /// **'{rank, select, 1{Most played country} 2{2nd most played country} 3{3rd most played country} other{No. {rank} most played country}}'**
  String countryMapTopRank(String rank);

  /// Bouton de choix de la carte : nombre de parties par pays.
  ///
  /// In en, this message translates to:
  /// **'Games played'**
  String get countryMapModeGames;

  /// Bouton de choix de la carte : performance par pays, (victoires + ½ nulles) / parties.
  ///
  /// In en, this message translates to:
  /// **'Performance'**
  String get countryMapModePerformance;

  /// No description provided for @countryMapPerformanceHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a country to see your performance against it. Pinch or use the buttons to zoom.'**
  String get countryMapPerformanceHint;

  /// No description provided for @countryMapPerformanceLegend.
  ///
  /// In en, this message translates to:
  /// **'Performance'**
  String get countryMapPerformanceLegend;

  /// No description provided for @countryMapPercent.
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String countryMapPercent(int percent);

  /// Bulle d'un pays sur la carte Performance, 1re ligne (en gras).
  ///
  /// In en, this message translates to:
  /// **'{country} · {percent}%'**
  String countryMapPerformanceTitle(String country, int percent);

  /// Bulle d'un pays sur la carte Performance, 2e ligne (chiffres en gras).
  ///
  /// In en, this message translates to:
  /// **'{games, plural, =1{1 game} other{{games} games}} · W {wins} · D {draws} · L {losses}'**
  String countryMapPerformanceDetail(
      int games, int wins, int draws, int losses);

  /// Bulle d'un pays trop peu joué sur la carte Performance, 2e ligne.
  ///
  /// In en, this message translates to:
  /// **'{games, plural, =0{0 games} =1{1 game} other{{games} games}} · not enough to rate'**
  String countryMapNotEnoughDetail(int games);

  /// Infobulle d'un marqueur regroupant plusieurs pays proches.
  ///
  /// In en, this message translates to:
  /// **'{countries}: tap to zoom in'**
  String countryMapGroup(String countries);

  /// No description provided for @countryMapNotEnoughLegend.
  ///
  /// In en, this message translates to:
  /// **'Fewer than {minGames} games: not enough to rate'**
  String countryMapNotEnoughLegend(int minGames);

  /// No description provided for @countryMapNoneJudged.
  ///
  /// In en, this message translates to:
  /// **'No country has enough games yet to rate the performance ({minGames} minimum).'**
  String countryMapNoneJudged(int minGames);

  /// No description provided for @countryMapStrengths.
  ///
  /// In en, this message translates to:
  /// **'Strengths: '**
  String get countryMapStrengths;

  /// No description provided for @countryMapWeaknesses.
  ///
  /// In en, this message translates to:
  /// **'Weaknesses: '**
  String get countryMapWeaknesses;

  /// No description provided for @countryMapNoStrength.
  ///
  /// In en, this message translates to:
  /// **'none in this period'**
  String get countryMapNoStrength;

  /// No description provided for @countryMapNoWeakness.
  ///
  /// In en, this message translates to:
  /// **'none in this period'**
  String get countryMapNoWeakness;

  /// No description provided for @countryMapSummaryItem.
  ///
  /// In en, this message translates to:
  /// **'{country} {percent}%'**
  String countryMapSummaryItem(String country, int percent);

  /// Infobulle du marqueur d'un point fort (rang 1 à 3).
  ///
  /// In en, this message translates to:
  /// **'{rank, select, 1{Best performance} 2{2nd best performance} 3{3rd best performance} other{No. {rank} best performance}}'**
  String countryMapStrengthRank(String rank);

  /// Infobulle du marqueur d'un point faible (rang 1 à 3).
  ///
  /// In en, this message translates to:
  /// **'{rank, select, 1{Weakest performance} 2{2nd weakest performance} 3{3rd weakest performance} other{No. {rank} weakest performance}}'**
  String countryMapWeaknessRank(String rank);

  /// Sous un tableau paginé : lignes affichées et total, ex. 11–20 of 37.
  ///
  /// In en, this message translates to:
  /// **'{first}–{last} of {total}'**
  String paginationRange(int first, int last, int total);

  /// No description provided for @previousPage.
  ///
  /// In en, this message translates to:
  /// **'Previous page'**
  String get previousPage;

  /// No description provided for @nextPage.
  ///
  /// In en, this message translates to:
  /// **'Next page'**
  String get nextPage;

  /// Pied de page : numéro de version de l'application.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String appVersion(String version);

  /// Lien du pied de page et titre du journal des versions.
  ///
  /// In en, this message translates to:
  /// **'What\'s new'**
  String get whatsNew;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// Titre d'une version dans le journal, ex. Version 1.1.0 – November 12, 2026.
  ///
  /// In en, this message translates to:
  /// **'Version {version} – {date}'**
  String changelogVersionTitle(String version, String date);

  /// No description provided for @changelogV180.
  ///
  /// In en, this message translates to:
  /// **'Filters grouped in a menu, each with its own title\nSummary of your chosen filters always visible on mobile\nA lighter top bar on mobile and tablet\nOn desktop, filters stay visible on the left'**
  String get changelogV180;

  /// No description provided for @changelogV170.
  ///
  /// In en, this message translates to:
  /// **'Share a player\'s stats with a simple link\nStats on rated games, or on all games if you prefer\nLosses on time shown in time management\nA clearer monthly recap'**
  String get changelogV170;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @shareText.
  ///
  /// In en, this message translates to:
  /// **'{username}\'s stats on Chess Stats'**
  String shareText(String username);

  /// No description provided for @shareRecapText.
  ///
  /// In en, this message translates to:
  /// **'{username}\'s monthly recap on Chess Stats'**
  String shareRecapText(String username);

  /// No description provided for @shareScoutText.
  ///
  /// In en, this message translates to:
  /// **'How to beat {username} on Chess Stats'**
  String shareScoutText(String username);

  /// No description provided for @shareImprovementText.
  ///
  /// In en, this message translates to:
  /// **'{username}\'s improvement areas on Chess Stats'**
  String shareImprovementText(String username);

  /// No description provided for @shareCopied.
  ///
  /// In en, this message translates to:
  /// **'Link copied'**
  String get shareCopied;

  /// No description provided for @shareLinkTitle.
  ///
  /// In en, this message translates to:
  /// **'Link to share'**
  String get shareLinkTitle;

  /// No description provided for @playerLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading games…'**
  String get playerLoading;

  /// Nouveautés de la version 1.6.0, une par ligne.
  ///
  /// In en, this message translates to:
  /// **'Your monthly recap as slides, the first time you look up a player, and to replay from the stats page\nShared filters at the top of the page: time control, colour and opening\nOpening names translated and grouped more accurately\nOne rating curve per time control, and by colour'**
  String get changelogV160;

  /// Nouveautés de la version 1.5.0, une par ligne.
  ///
  /// In en, this message translates to:
  /// **'New \"Game phases\" card: see where your games are decided, from the opening to the endgame\nYour time left against your opponent\'s, at a glance, after the opening and in the endgame\nYour endgame results by material and by type of endgame\nFaster page: the longest stats show up a moment later'**
  String get changelogV150;

  /// Nouveautés de la version 1.4.0, une par ligne.
  ///
  /// In en, this message translates to:
  /// **'Stats for the last month or the last 3 months, your choice\nFaster display: each player\'s games are kept in your browser\nSearch: players you already looked up are suggested\nCleaner, more compact page, especially on mobile'**
  String get changelogV140;

  /// Nouveautés de la version 1.3.0, une par ligne.
  ///
  /// In en, this message translates to:
  /// **'New \"Playing hours\" card: a 24-hour dial of this month\'s games by start time, in your local time\n\"Activity\" mode: number of games per hour, in shades of blue\n\"Performance\" mode: score per hour, from red to green through yellow (at least 5 games per hour)\nBest and weakest time slots: one click shows them on the dial\nTap an hour to see its details in a bubble'**
  String get changelogV130;

  /// Nouveautés de la version 1.2.1, une par ligne.
  ///
  /// In en, this message translates to:
  /// **'Faster loading: each opponent\'s country is requested only once, several at a time, and remembered for a month in your browser'**
  String get changelogV121;

  /// Nouveautés de la version 1.2.0, une par ligne.
  ///
  /// In en, this message translates to:
  /// **'Countries map: new \"Performance\" map, from red (losses) to green (wins) through yellow (even)\nCountries with too few games in grey: 2 games minimum, 3 above 40 games in the month\nStrengths and weaknesses: markers on the map and a summary under the legend'**
  String get changelogV120;

  /// Nouveautés de la version 1.1.0, une par ligne.
  ///
  /// In en, this message translates to:
  /// **'Desktop display: statistics on two columns on large screens\nPage title centered on every page\nPlayed openings and opponents\' countries: paginated tables, 5 rows per page\nFooter with the version number and what\'s new'**
  String get changelogV110;

  /// Nouveautés de la version 1.0.0, une par ligne.
  ///
  /// In en, this message translates to:
  /// **'Current month statistics: by color, by opening, rating history, time management, loss causes\nStatistics by opponents\' country, with a world map\nLight / dark mode\nApp in English and French'**
  String get changelogV100;

  /// No description provided for @playingHours.
  ///
  /// In en, this message translates to:
  /// **'Playing hours'**
  String get playingHours;

  /// No description provided for @playingHoursModeActivity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get playingHoursModeActivity;

  /// No description provided for @playingHoursModePerformance.
  ///
  /// In en, this message translates to:
  /// **'Performance'**
  String get playingHoursModePerformance;

  /// No description provided for @playingHoursHint.
  ///
  /// In en, this message translates to:
  /// **'Each slice is one hour, by the time the game started (your local time). Tap an hour to see the details.'**
  String get playingHoursHint;

  /// Heure autour du cadran, ex. 15 h.
  ///
  /// In en, this message translates to:
  /// **'{hour}:00'**
  String playingHoursHourLabel(int hour);

  /// Tranche d'une heure, ex. 15 h – 16 h.
  ///
  /// In en, this message translates to:
  /// **'{start}:00–{end}:00'**
  String playingHoursRange(int start, int end);

  /// Détail de l'heure touchée : tranche, puis chiffres.
  ///
  /// In en, this message translates to:
  /// **'{range} · {detail}'**
  String playingHoursDetail(String range, String detail);

  /// No description provided for @playingHoursPerformanceDetail.
  ///
  /// In en, this message translates to:
  /// **'{percent}% · {games, plural, =1{1 game} other{{games} games}} · W {wins} · D {draws} · L {losses}'**
  String playingHoursPerformanceDetail(
      int percent, int games, int wins, int draws, int losses);

  /// No description provided for @playingHoursNotEnoughDetail.
  ///
  /// In en, this message translates to:
  /// **'{games, plural, =0{0 games} =1{1 game} other{{games} games}}, not enough to rate ({minGames} minimum)'**
  String playingHoursNotEnoughDetail(int games, int minGames);

  /// No description provided for @playingHoursBandVeryLow.
  ///
  /// In en, this message translates to:
  /// **'Below 40%'**
  String get playingHoursBandVeryLow;

  /// No description provided for @playingHoursBandLow.
  ///
  /// In en, this message translates to:
  /// **'40–46%'**
  String get playingHoursBandLow;

  /// No description provided for @playingHoursBandEven.
  ///
  /// In en, this message translates to:
  /// **'46–54%'**
  String get playingHoursBandEven;

  /// No description provided for @playingHoursBandHigh.
  ///
  /// In en, this message translates to:
  /// **'54–60%'**
  String get playingHoursBandHigh;

  /// No description provided for @playingHoursBandVeryHigh.
  ///
  /// In en, this message translates to:
  /// **'Above 60%'**
  String get playingHoursBandVeryHigh;

  /// No description provided for @playingHoursBest.
  ///
  /// In en, this message translates to:
  /// **'Best time slot:'**
  String get playingHoursBest;

  /// No description provided for @playingHoursWorst.
  ///
  /// In en, this message translates to:
  /// **'Weakest time slot:'**
  String get playingHoursWorst;

  /// Meilleur ou moins bon créneau, ex. 14 h – 15 h (62 %, 34 parties).
  ///
  /// In en, this message translates to:
  /// **'{range} ({percent}%, {games, plural, =1{1 game} other{{games} games}})'**
  String playingHoursSlot(String range, int percent, int games);

  /// No description provided for @playingHoursNoneJudged.
  ///
  /// In en, this message translates to:
  /// **'No hour has enough games yet to rate your performance ({minGames} minimum).'**
  String playingHoursNoneJudged(int minGames);

  /// No description provided for @playingDays.
  ///
  /// In en, this message translates to:
  /// **'Playing days'**
  String get playingDays;

  /// No description provided for @playingDaysHint.
  ///
  /// In en, this message translates to:
  /// **'One square per day (by the local start time of the games), one column per week. The last column sums up each day of the week. Tap a square to see the details.'**
  String get playingDaysHint;

  /// Titre de la colonne finale (moyenne de chaque ligne), très court.
  ///
  /// In en, this message translates to:
  /// **'Avg'**
  String get playingDaysAverageHeader;

  /// Bulle de la colonne finale, ex. Tous les lundis.
  ///
  /// In en, this message translates to:
  /// **'All {weekday}s'**
  String playingDaysWeekdayTitle(String weekday);

  /// Bulle de la colonne finale en mode Activité ; average est déjà formaté (ex. 3,5).
  ///
  /// In en, this message translates to:
  /// **'{average} games per day on average · {games} in total'**
  String playingDaysAverageDetail(String average, int games);

  /// No description provided for @playingDaysBest.
  ///
  /// In en, this message translates to:
  /// **'Best day:'**
  String get playingDaysBest;

  /// No description provided for @playingDaysWorst.
  ///
  /// In en, this message translates to:
  /// **'Weakest day:'**
  String get playingDaysWorst;

  /// No description provided for @playingDaysWeekendBetter.
  ///
  /// In en, this message translates to:
  /// **'You play better at the weekend: {weekend}% vs {week}% on weekdays.'**
  String playingDaysWeekendBetter(int weekend, int week);

  /// No description provided for @playingDaysWeekBetter.
  ///
  /// In en, this message translates to:
  /// **'You play better on weekdays: {week}% vs {weekend}% at the weekend.'**
  String playingDaysWeekBetter(int weekend, int week);

  /// No description provided for @playingDaysEven.
  ///
  /// In en, this message translates to:
  /// **'Your results are about the same whatever the day of the week.'**
  String get playingDaysEven;

  /// No description provided for @playingDaysNoneJudged.
  ///
  /// In en, this message translates to:
  /// **'Not enough games yet on each day of the week to compare them ({minGames} minimum per day).'**
  String playingDaysNoneJudged(int minGames);

  /// No description provided for @gamePhases.
  ///
  /// In en, this message translates to:
  /// **'Game phases'**
  String get gamePhases;

  /// No description provided for @gamePhasesLoading.
  ///
  /// In en, this message translates to:
  /// **'Analysing your games… {percent}'**
  String gamePhasesLoading(String percent);

  /// No description provided for @noPhaseData.
  ///
  /// In en, this message translates to:
  /// **'No analysed games for this time control'**
  String get noPhaseData;

  /// No description provided for @phaseEndTitle.
  ///
  /// In en, this message translates to:
  /// **'Where your games end'**
  String get phaseEndTitle;

  /// No description provided for @phaseOpening.
  ///
  /// In en, this message translates to:
  /// **'In the opening'**
  String get phaseOpening;

  /// No description provided for @phaseMiddlegame.
  ///
  /// In en, this message translates to:
  /// **'In the middlegame'**
  String get phaseMiddlegame;

  /// No description provided for @phaseEndgame.
  ///
  /// In en, this message translates to:
  /// **'In the endgame'**
  String get phaseEndgame;

  /// No description provided for @phaseTimeoutLosses.
  ///
  /// In en, this message translates to:
  /// **'Including {count} lost on time'**
  String phaseTimeoutLosses(int count);

  /// No description provided for @phaseClockTitle.
  ///
  /// In en, this message translates to:
  /// **'Time left'**
  String get phaseClockTitle;

  /// No description provided for @phaseClockMiddlegame.
  ///
  /// In en, this message translates to:
  /// **'End of the opening'**
  String get phaseClockMiddlegame;

  /// No description provided for @phaseClockEndgame.
  ///
  /// In en, this message translates to:
  /// **'Reaching the endgame'**
  String get phaseClockEndgame;

  /// No description provided for @phaseClockPlayer.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get phaseClockPlayer;

  /// No description provided for @phaseClockOpponent.
  ///
  /// In en, this message translates to:
  /// **'Opponent'**
  String get phaseClockOpponent;

  /// No description provided for @phaseClockNote.
  ///
  /// In en, this message translates to:
  /// **'Average, as a share of the starting time (timed games only).'**
  String get phaseClockNote;

  /// No description provided for @endgameMaterialTitle.
  ///
  /// In en, this message translates to:
  /// **'Your endgames by material'**
  String get endgameMaterialTitle;

  /// No description provided for @endgameMaterialAhead.
  ///
  /// In en, this message translates to:
  /// **'Material up'**
  String get endgameMaterialAhead;

  /// No description provided for @endgameMaterialEqual.
  ///
  /// In en, this message translates to:
  /// **'Material equal'**
  String get endgameMaterialEqual;

  /// No description provided for @endgameMaterialBehind.
  ///
  /// In en, this message translates to:
  /// **'Material down'**
  String get endgameMaterialBehind;

  /// No description provided for @endgameTypeTitle.
  ///
  /// In en, this message translates to:
  /// **'By endgame type'**
  String get endgameTypeTitle;

  /// No description provided for @endgameTypePawn.
  ///
  /// In en, this message translates to:
  /// **'Pawn endgames'**
  String get endgameTypePawn;

  /// No description provided for @endgameTypeMinor.
  ///
  /// In en, this message translates to:
  /// **'Minor piece endgames'**
  String get endgameTypeMinor;

  /// No description provided for @endgameTypeRook.
  ///
  /// In en, this message translates to:
  /// **'Rook endgames'**
  String get endgameTypeRook;

  /// No description provided for @endgameTypeRookMinor.
  ///
  /// In en, this message translates to:
  /// **'Rooks and minor pieces'**
  String get endgameTypeRookMinor;

  /// No description provided for @endgameTypeQueen.
  ///
  /// In en, this message translates to:
  /// **'Queen endgames'**
  String get endgameTypeQueen;

  /// No description provided for @endgameTypeQueenOther.
  ///
  /// In en, this message translates to:
  /// **'Queens and other pieces'**
  String get endgameTypeQueenOther;

  /// No description provided for @phaseClockLegendPlayer.
  ///
  /// In en, this message translates to:
  /// **'Your time left (top half):'**
  String get phaseClockLegendPlayer;

  /// No description provided for @phaseClockLegendOpponent.
  ///
  /// In en, this message translates to:
  /// **'Opponent\'s time left (bottom half)'**
  String get phaseClockLegendOpponent;

  /// No description provided for @phaseClockLegendElapsed.
  ///
  /// In en, this message translates to:
  /// **'Time used'**
  String get phaseClockLegendElapsed;

  /// No description provided for @phaseClockLegendAhead.
  ///
  /// In en, this message translates to:
  /// **'More than your opponent (gap above 10% of the starting time)'**
  String get phaseClockLegendAhead;

  /// No description provided for @phaseClockLegendBalanced.
  ///
  /// In en, this message translates to:
  /// **'About the same as your opponent (gap of 10% or less)'**
  String get phaseClockLegendBalanced;

  /// No description provided for @phaseClockLegendBehind.
  ///
  /// In en, this message translates to:
  /// **'Less than your opponent (gap above 10% of the starting time)'**
  String get phaseClockLegendBehind;

  /// No description provided for @ratedFilterLabel.
  ///
  /// In en, this message translates to:
  /// **'Games included'**
  String get ratedFilterLabel;

  /// No description provided for @ratedFilterRated.
  ///
  /// In en, this message translates to:
  /// **'Rated games'**
  String get ratedFilterRated;

  /// No description provided for @ratedFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All games'**
  String get ratedFilterAll;

  /// No description provided for @colorFilterLabel.
  ///
  /// In en, this message translates to:
  /// **'Color played'**
  String get colorFilterLabel;

  /// No description provided for @colorFilterBoth.
  ///
  /// In en, this message translates to:
  /// **'Both'**
  String get colorFilterBoth;

  /// No description provided for @colorFilterWhite.
  ///
  /// In en, this message translates to:
  /// **'White'**
  String get colorFilterWhite;

  /// No description provided for @colorFilterBlack.
  ///
  /// In en, this message translates to:
  /// **'Black'**
  String get colorFilterBlack;

  /// No description provided for @allGames.
  ///
  /// In en, this message translates to:
  /// **'All games'**
  String get allGames;

  /// No description provided for @resultRateWithCount.
  ///
  /// In en, this message translates to:
  /// **'{rate} ({count})'**
  String resultRateWithCount(String rate, int count);

  /// No description provided for @ratingTrendWhite.
  ///
  /// In en, this message translates to:
  /// **'Rating points won or lost with white'**
  String get ratingTrendWhite;

  /// No description provided for @ratingTrendBlack.
  ///
  /// In en, this message translates to:
  /// **'Rating points won or lost with black'**
  String get ratingTrendBlack;

  /// No description provided for @ratingTrendPoints.
  ///
  /// In en, this message translates to:
  /// **'{points} pts'**
  String ratingTrendPoints(String points);

  /// No description provided for @ratingTrendGames.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{over 1 game} other{over {count} games}}'**
  String ratingTrendGames(int count);

  /// No description provided for @ratingTrendNotEnough.
  ///
  /// In en, this message translates to:
  /// **'Not enough rated games to compute the trend'**
  String get ratingTrendNotEnough;

  /// Nom d'une famille d'ouvertures ; family = famille sans tirets (ex. SicilianDefense), fallback = nom anglais lisible si la famille n'est pas connue.
  ///
  /// In en, this message translates to:
  /// **'{family, select, QueensPawn{Queen\'s Pawn Game} QueensGambit{Queen\'s Gambit} SicilianDefense{Sicilian Defense} RuyLopez{Ruy Lopez} EnglishOpening{English Opening} FrenchDefense{French Defense} DutchDefense{Dutch Defense} KingsGambit{King\'s Gambit} CaroKann{Caro-Kann Defense} ViennaGame{Vienna Game} TwoKnights{Two Knights Defense} GiuocoPiano{Giuoco Piano} ItalianGame{Italian Game} AlekhinesDefense{Alekhine\'s Defense} RetiOpening{Réti Opening} RetiAccepted{Réti Accepted} PircDefense{Pirc Defense} KingsPawn{King\'s Pawn Game} FourKnights{Four Knights Game} PetrovDefense{Petrov\'s Defense} PetrovsDefense{Petrov\'s Defense} KingsKnights{King\'s Knight Opening} KingsIndian{King\'s Indian} QueensIndian{Queen\'s Indian Defense} NimzoIndian{Nimzo-Indian Defense} BogoIndian{Bogo-Indian Defense} IndianGame{Indian Game} CenterGame{Center Game} BishopsOpening{Bishop\'s Opening} BirdsOpening{Bird\'s Opening} ScotchGame{Scotch Game} ScandinavianDefense{Scandinavian Defense} RobatschDefense{Modern Defense (Robatsch)} ModernDefense{Modern Defense} PhilidorDefense{Philidor Defense} NimzowitschLarsen{Nimzowitsch-Larsen Attack} AnderssenOpening{Anderssen\'s Opening} LondonSystem{London System} ColleSystem{Colle System} TrompowskyAttack{Trompowsky Attack} GrunfeldDefense{Grünfeld Defense} SlavDefense{Slav Defense} SemiSlav{Semi-Slav Defense} CatalanOpening{Catalan Opening} BenoniDefense{Benoni Defense} BenkoGambit{Benko Gambit} OwensDefense{Owen\'s Defense} PolishOpening{Polish Opening} ZukertortOpening{Zukertort Opening} PonzianiOpening{Ponziani Opening} EvansGambit{Evans Gambit} DanishGambit{Danish Gambit} UnknownOpening{Unknown opening} UncommonOpening{Uncommon Opening} KingsIndianAttack{King\'s Indian Attack} BudapestGambit{Budapest Gambit} OldIndian{Old Indian Defense} KingsKnight{King\'s Knight Opening} ThreeKnights{Three Knights Game} VeresovAttack{Veresov Attack} TorreAttack{Torre Attack} OpenGame{Open Game} ClosedGame{Closed Game} HorwitzDefense{Horwitz Defense} EnglundGambit{Englund Gambit} NimzowitschDefense{Nimzowitsch Defense} OldBenoni{Old Benoni Defense} ReversedSicilian{Reversed Sicilian} SymmetricalEnglish{Symmetrical English} AngloIndian{Anglo-Indian Defense} KingsFianchetto{King\'s Fianchetto Opening} other{{fallback}}}'**
  String openingFamilyName(String family, String fallback);

  /// No description provided for @openingFilterLabel.
  ///
  /// In en, this message translates to:
  /// **'Opening'**
  String get openingFilterLabel;

  /// No description provided for @openingFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All openings'**
  String get openingFilterAll;

  /// No description provided for @openingFilterOthers.
  ///
  /// In en, this message translates to:
  /// **'Other openings'**
  String get openingFilterOthers;

  /// No description provided for @openingOptionCount.
  ///
  /// In en, this message translates to:
  /// **'{name} ({count})'**
  String openingOptionCount(String name, int count);

  /// No description provided for @ratingTrendSelection.
  ///
  /// In en, this message translates to:
  /// **'Rating points won or lost in the selected games'**
  String get ratingTrendSelection;

  /// No description provided for @slidesPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get slidesPrevious;

  /// No description provided for @slidesNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get slidesNext;

  /// No description provided for @recapSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get recapSkip;

  /// No description provided for @recapSeeStats.
  ///
  /// In en, this message translates to:
  /// **'See all stats'**
  String get recapSeeStats;

  /// No description provided for @recapIntroLabel.
  ///
  /// In en, this message translates to:
  /// **'Your month on chess.com'**
  String get recapIntroLabel;

  /// No description provided for @recapIntroTitle.
  ///
  /// In en, this message translates to:
  /// **'{username}, here are your last 30 days'**
  String recapIntroTitle(String username);

  /// No description provided for @recapIntroHint.
  ///
  /// In en, this message translates to:
  /// **'Tap or swipe to continue'**
  String get recapIntroHint;

  /// No description provided for @recapTileActiveDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{active day} other{active days}}'**
  String recapTileActiveDays(int count);

  /// No description provided for @recapTileActiveRun.
  ///
  /// In en, this message translates to:
  /// **'days in a row'**
  String get recapTileActiveRun;

  /// No description provided for @recapTilePlayTime.
  ///
  /// In en, this message translates to:
  /// **'of play'**
  String get recapTilePlayTime;

  /// No description provided for @recapTileHours.
  ///
  /// In en, this message translates to:
  /// **'≈ {hours} h'**
  String recapTileHours(int hours);

  /// No description provided for @recapTileMinutes.
  ///
  /// In en, this message translates to:
  /// **'≈ {minutes} min'**
  String recapTileMinutes(int minutes);

  /// No description provided for @recapGamesLabel.
  ///
  /// In en, this message translates to:
  /// **'Games played'**
  String get recapGamesLabel;

  /// No description provided for @recapWins.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} win} other{{count} wins}}'**
  String recapWins(num count);

  /// No description provided for @recapDraws.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} draw} other{{count} draws}}'**
  String recapDraws(num count);

  /// No description provided for @recapLosses.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} loss} other{{count} losses}}'**
  String recapLosses(num count);

  /// No description provided for @recapScoreLabel.
  ///
  /// In en, this message translates to:
  /// **'Your results'**
  String get recapScoreLabel;

  /// No description provided for @recapScoreCaption.
  ///
  /// In en, this message translates to:
  /// **'of games won'**
  String get recapScoreCaption;

  /// No description provided for @recapReplay.
  ///
  /// In en, this message translates to:
  /// **'Replay the monthly recap'**
  String get recapReplay;

  /// No description provided for @recapTimeClassLabel.
  ///
  /// In en, this message translates to:
  /// **'Your favourite time control'**
  String get recapTimeClassLabel;

  /// No description provided for @recapTimeClassDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get recapTimeClassDaily;

  /// No description provided for @recapGamesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} game} other{{count} games}}'**
  String recapGamesCount(num count);

  /// No description provided for @recapRatingChange.
  ///
  /// In en, this message translates to:
  /// **'Rating: {change} over the month'**
  String recapRatingChange(String change);

  /// No description provided for @recapPeakRating.
  ///
  /// In en, this message translates to:
  /// **'Peak: {rating}'**
  String recapPeakRating(int rating);

  /// No description provided for @recapOpponentLevel.
  ///
  /// In en, this message translates to:
  /// **'You face players around {rating}'**
  String recapOpponentLevel(int rating);

  /// No description provided for @recapStrongestOpponent.
  ///
  /// In en, this message translates to:
  /// **'Your strongest opponent: {rating}'**
  String recapStrongestOpponent(int rating);

  /// No description provided for @recapRatingCurve.
  ///
  /// In en, this message translates to:
  /// **'Rating from {start} to {end}, between {low} and {peak}'**
  String recapRatingCurve(int start, int end, int low, int peak);

  /// No description provided for @recapStreakLabel.
  ///
  /// In en, this message translates to:
  /// **'Longest winning streak'**
  String get recapStreakLabel;

  /// No description provided for @recapStreakTier0.
  ///
  /// In en, this message translates to:
  /// **'wins in a row. Double!'**
  String get recapStreakTier0;

  /// No description provided for @recapStreakTier1.
  ///
  /// In en, this message translates to:
  /// **'wins in a row. Bullseye!'**
  String get recapStreakTier1;

  /// No description provided for @recapStreakTier2.
  ///
  /// In en, this message translates to:
  /// **'wins in a row. Heating up!'**
  String get recapStreakTier2;

  /// No description provided for @recapStreakTier3.
  ///
  /// In en, this message translates to:
  /// **'wins in a row. Lift-off!'**
  String get recapStreakTier3;

  /// No description provided for @recapStreakTier4.
  ///
  /// In en, this message translates to:
  /// **'wins in a row. Unstoppable!'**
  String get recapStreakTier4;

  /// No description provided for @recapStreakTier5.
  ///
  /// In en, this message translates to:
  /// **'wins in a row. Eruption!'**
  String get recapStreakTier5;

  /// No description provided for @recapStreakTier6.
  ///
  /// In en, this message translates to:
  /// **'wins in a row. King of the board!'**
  String get recapStreakTier6;

  /// No description provided for @recapStreakNextTier.
  ///
  /// In en, this message translates to:
  /// **'Next level: {emoji} at {wins} wins in a row'**
  String recapStreakNextTier(String emoji, int wins);

  /// No description provided for @recapStreakDays.
  ///
  /// In en, this message translates to:
  /// **'From {start} to {end}'**
  String recapStreakDays(String start, String end);

  /// No description provided for @recapStreakDay.
  ///
  /// In en, this message translates to:
  /// **'On {date}'**
  String recapStreakDay(String date);

  /// No description provided for @recapStreakOngoing.
  ///
  /// In en, this message translates to:
  /// **'And the streak goes on!'**
  String get recapStreakOngoing;

  /// No description provided for @recapStreakGain.
  ///
  /// In en, this message translates to:
  /// **'{gain} rating points'**
  String recapStreakGain(String gain);

  /// No description provided for @recapBestWinLabel.
  ///
  /// In en, this message translates to:
  /// **'Strongest opponent beaten'**
  String get recapBestWinLabel;

  /// No description provided for @recapBestWinOpenGame.
  ///
  /// In en, this message translates to:
  /// **'View the game on chess.com'**
  String get recapBestWinOpenGame;

  /// No description provided for @recapBestWinRating.
  ///
  /// In en, this message translates to:
  /// **'{rating} in {timeClass}'**
  String recapBestWinRating(int rating, String timeClass);

  /// No description provided for @recapBestWinGap.
  ///
  /// In en, this message translates to:
  /// **'{gap} points above you'**
  String recapBestWinGap(int gap);

  /// No description provided for @recapOpeningLabel.
  ///
  /// In en, this message translates to:
  /// **'Your go-to openings'**
  String get recapOpeningLabel;

  /// No description provided for @recapOpeningMoves.
  ///
  /// In en, this message translates to:
  /// **'First moves: {moves}'**
  String recapOpeningMoves(String moves);

  /// No description provided for @recapAvatar.
  ///
  /// In en, this message translates to:
  /// **'{username}\'s profile picture'**
  String recapAvatar(String username);

  /// No description provided for @recapWinRateBadge.
  ///
  /// In en, this message translates to:
  /// **'{percent} won'**
  String recapWinRateBadge(String percent);

  /// No description provided for @recapBestOpeningLabel.
  ///
  /// In en, this message translates to:
  /// **'Your secret weapon'**
  String get recapBestOpeningLabel;

  /// No description provided for @recapHourLabel.
  ///
  /// In en, this message translates to:
  /// **'Your favourite time to play'**
  String get recapHourLabel;

  /// No description provided for @recapHourValue.
  ///
  /// In en, this message translates to:
  /// **'{hour}:00'**
  String recapHourValue(int hour);

  /// No description provided for @recapTileBestHour.
  ///
  /// In en, this message translates to:
  /// **'best hour · {score}'**
  String recapTileBestHour(String score);

  /// No description provided for @recapTileWorstHour.
  ///
  /// In en, this message translates to:
  /// **'hour to avoid · {score}'**
  String recapTileWorstHour(String score);

  /// No description provided for @recapTileFavoriteWeekday.
  ///
  /// In en, this message translates to:
  /// **'your favourite day'**
  String get recapTileFavoriteWeekday;

  /// No description provided for @recapTileBusiestDay.
  ///
  /// In en, this message translates to:
  /// **'games on {date}'**
  String recapTileBusiestDay(String date);

  /// No description provided for @recapOpponentLabel.
  ///
  /// In en, this message translates to:
  /// **'Your most-faced opponent'**
  String get recapOpponentLabel;

  /// No description provided for @recapOpponentGames.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 game together} other{{count} games together}}'**
  String recapOpponentGames(int count);

  /// No description provided for @recapRivalYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get recapRivalYou;

  /// No description provided for @recapRivalOpenProfile.
  ///
  /// In en, this message translates to:
  /// **'View their chess.com profile'**
  String get recapRivalOpenProfile;

  /// No description provided for @recapRivalDominating.
  ///
  /// In en, this message translates to:
  /// **'You rule this rivalry!'**
  String get recapRivalDominating;

  /// No description provided for @recapRivalAhead.
  ///
  /// In en, this message translates to:
  /// **'You have the edge'**
  String get recapRivalAhead;

  /// No description provided for @recapRivalEven.
  ///
  /// In en, this message translates to:
  /// **'Neck and neck'**
  String get recapRivalEven;

  /// No description provided for @recapRivalBehind.
  ///
  /// In en, this message translates to:
  /// **'Your opponent has the edge'**
  String get recapRivalBehind;

  /// No description provided for @recapRivalNemesis.
  ///
  /// In en, this message translates to:
  /// **'Your nemesis…'**
  String get recapRivalNemesis;

  /// No description provided for @recapWeakOpeningLabel.
  ///
  /// In en, this message translates to:
  /// **'The opening that gives you trouble'**
  String get recapWeakOpeningLabel;

  /// No description provided for @recapOutroLabel.
  ///
  /// In en, this message translates to:
  /// **'That\'s your month'**
  String get recapOutroLabel;

  /// No description provided for @recapOutroTitle.
  ///
  /// In en, this message translates to:
  /// **'Want to dig deeper?'**
  String get recapOutroTitle;

  /// No description provided for @recapEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No games in the last 30 days'**
  String get recapEmptyTitle;

  /// No description provided for @recapHourEarlyBird.
  ///
  /// In en, this message translates to:
  /// **'Early bird: chess before coffee!'**
  String get recapHourEarlyBird;

  /// No description provided for @recapHourMorning.
  ///
  /// In en, this message translates to:
  /// **'You start the day with a game.'**
  String get recapHourMorning;

  /// No description provided for @recapHourLunch.
  ///
  /// In en, this message translates to:
  /// **'A game over your lunch break?'**
  String get recapHourLunch;

  /// No description provided for @recapHourAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Afternoons are your time.'**
  String get recapHourAfternoon;

  /// No description provided for @recapHourEvening.
  ///
  /// In en, this message translates to:
  /// **'Your evening game is sacred.'**
  String get recapHourEvening;

  /// No description provided for @recapHourNightOwl.
  ///
  /// In en, this message translates to:
  /// **'A true night owl!'**
  String get recapHourNightOwl;

  /// No description provided for @recapVolumeCasual.
  ///
  /// In en, this message translates to:
  /// **'Easy does it: a game now and then.'**
  String get recapVolumeCasual;

  /// No description provided for @recapVolumeRegular.
  ///
  /// In en, this message translates to:
  /// **'A steady pace, about {count} a week.'**
  String recapVolumeRegular(int count);

  /// No description provided for @recapVolumeEveryDay.
  ///
  /// In en, this message translates to:
  /// **'You play almost every day!'**
  String get recapVolumeEveryDay;

  /// No description provided for @recapVolumeEnthusiast.
  ///
  /// In en, this message translates to:
  /// **'A real enthusiast: {count} games a day on average.'**
  String recapVolumeEnthusiast(int count);

  /// No description provided for @recapVolumeNonStop.
  ///
  /// In en, this message translates to:
  /// **'Your board never gets cold.'**
  String get recapVolumeNonStop;

  /// No description provided for @recapScoreDominant.
  ///
  /// In en, this message translates to:
  /// **'You\'re crushing the competition.'**
  String get recapScoreDominant;

  /// No description provided for @recapScoreWinning.
  ///
  /// In en, this message translates to:
  /// **'More wins than losses: well played!'**
  String get recapScoreWinning;

  /// No description provided for @recapScoreBalanced.
  ///
  /// In en, this message translates to:
  /// **'Evenly matched: every game comes down to the wire.'**
  String get recapScoreBalanced;

  /// No description provided for @recapScoreTough.
  ///
  /// In en, this message translates to:
  /// **'A tough month, the next one will be better.'**
  String get recapScoreTough;

  /// No description provided for @recapScoreLearning.
  ///
  /// In en, this message translates to:
  /// **'A month for learning: every loss is a lesson.'**
  String get recapScoreLearning;

  /// No description provided for @filtersTitle.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filtersTitle;

  /// No description provided for @filtersOpen.
  ///
  /// In en, this message translates to:
  /// **'Open menu'**
  String get filtersOpen;

  /// No description provided for @filtersReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get filtersReset;

  /// No description provided for @filtersDone.
  ///
  /// In en, this message translates to:
  /// **'See stats'**
  String get filtersDone;

  /// No description provided for @periodLabel.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get periodLabel;

  /// No description provided for @menuTitle.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get menuTitle;

  /// No description provided for @menuMoreSection.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get menuMoreSection;

  /// No description provided for @showStats.
  ///
  /// In en, this message translates to:
  /// **'Show stats'**
  String get showStats;

  /// No description provided for @scoutButton.
  ///
  /// In en, this message translates to:
  /// **'How to beat this player'**
  String get scoutButton;

  /// No description provided for @scoutIntroLabel.
  ///
  /// In en, this message translates to:
  /// **'How to beat'**
  String get scoutIntroLabel;

  /// No description provided for @scoutEmpty.
  ///
  /// In en, this message translates to:
  /// **'Not enough games to analyze this player'**
  String get scoutEmpty;

  /// No description provided for @scoutSeeStats.
  ///
  /// In en, this message translates to:
  /// **'See their stats'**
  String get scoutSeeStats;

  /// No description provided for @scoutFormLabel.
  ///
  /// In en, this message translates to:
  /// **'Current form'**
  String get scoutFormLabel;

  /// No description provided for @scoutFormCollapse.
  ///
  /// In en, this message translates to:
  /// **'In crisis'**
  String get scoutFormCollapse;

  /// No description provided for @scoutFormSlump.
  ///
  /// In en, this message translates to:
  /// **'Struggling'**
  String get scoutFormSlump;

  /// No description provided for @scoutFormSteady.
  ///
  /// In en, this message translates to:
  /// **'Steady'**
  String get scoutFormSteady;

  /// No description provided for @scoutFormGood.
  ///
  /// In en, this message translates to:
  /// **'In form'**
  String get scoutFormGood;

  /// No description provided for @scoutFormLegendary.
  ///
  /// In en, this message translates to:
  /// **'Legendary'**
  String get scoutFormLegendary;

  /// No description provided for @scoutFormCurrentRating.
  ///
  /// In en, this message translates to:
  /// **'Current {timeClass} Elo rating: {rating}'**
  String scoutFormCurrentRating(String timeClass, int rating);

  /// Rating points won or lost over the recent games, in a colored badge; change = signed number (+12, -5), points = its absolute value
  ///
  /// In en, this message translates to:
  /// **'{points, plural, =1{{change} Elo point} other{{change} Elo points}}'**
  String scoutFormPointsBadge(String change, int points);

  /// No description provided for @scoutFormRecentGames.
  ///
  /// In en, this message translates to:
  /// **'{games, plural, =1{In their last game} other{Over their last {games} games}}'**
  String scoutFormRecentGames(int games);

  /// No description provided for @scoutFormTipCollapse.
  ///
  /// In en, this message translates to:
  /// **'Your opponent is in crisis: put on pressure from the opening, confidence is low.'**
  String get scoutFormTipCollapse;

  /// No description provided for @scoutFormTipSlump.
  ///
  /// In en, this message translates to:
  /// **'Going through a rough patch: impose your game and pose problems early.'**
  String get scoutFormTipSlump;

  /// No description provided for @scoutFormTipSteady.
  ///
  /// In en, this message translates to:
  /// **'Steady form: nothing to exploit here, it will all be decided on the board.'**
  String get scoutFormTipSteady;

  /// No description provided for @scoutFormTipGood.
  ///
  /// In en, this message translates to:
  /// **'Your opponent is confident: play solid and don\'t hand over the initiative.'**
  String get scoutFormTipGood;

  /// No description provided for @scoutFormTipLegendary.
  ///
  /// In en, this message translates to:
  /// **'Legendary streak: expect a tough game, stay solid and pounce on any mistake.'**
  String get scoutFormTipLegendary;

  /// No description provided for @scoutCadenceTipSame.
  ///
  /// In en, this message translates to:
  /// **'Challenge them in {timeClass}: that\'s where their score is lowest.'**
  String scoutCadenceTipSame(String timeClass);

  /// No description provided for @scoutCadenceTipOther.
  ///
  /// In en, this message translates to:
  /// **'If you can choose the time control, play {timeClass}.'**
  String scoutCadenceTipOther(String timeClass);

  /// No description provided for @scoutCadenceTipFewGames.
  ///
  /// In en, this message translates to:
  /// **'If you can choose the time control, give {timeClass} a try.'**
  String scoutCadenceTipFewGames(String timeClass);

  /// No description provided for @scoutBlundersLabel.
  ///
  /// In en, this message translates to:
  /// **'Their most frequent blunders'**
  String get scoutBlundersLabel;

  /// No description provided for @scoutBlunderHangingPiece.
  ///
  /// In en, this message translates to:
  /// **'Hanging pieces'**
  String get scoutBlunderHangingPiece;

  /// No description provided for @scoutBlunderFork.
  ///
  /// In en, this message translates to:
  /// **'Forks'**
  String get scoutBlunderFork;

  /// No description provided for @scoutBlunderBackRank.
  ///
  /// In en, this message translates to:
  /// **'Back-rank mates'**
  String get scoutBlunderBackRank;

  /// No description provided for @scoutBlunderThrownWin.
  ///
  /// In en, this message translates to:
  /// **'Won games thrown away'**
  String get scoutBlunderThrownWin;

  /// No description provided for @scoutBlundersPerGame.
  ///
  /// In en, this message translates to:
  /// **'{perGame} blunders per game on average'**
  String scoutBlundersPerGame(String perGame);

  /// No description provided for @scoutBlundersCount.
  ///
  /// In en, this message translates to:
  /// **'{blunders, plural, =1{1 blunder in their last {games} games} other{{blunders} blunders in their last {games} games}}'**
  String scoutBlundersCount(int blunders, int games);

  /// No description provided for @scoutBlundersFocusCount.
  ///
  /// In en, this message translates to:
  /// **'{count} of their {blunders} blunders in their last {games} games'**
  String scoutBlundersFocusCount(int count, int blunders, int games);

  /// No description provided for @scoutBlunderPlayed.
  ///
  /// In en, this message translates to:
  /// **'Their blunder: {move}'**
  String scoutBlunderPlayed(String move);

  /// No description provided for @scoutBlunderPunish.
  ///
  /// In en, this message translates to:
  /// **'The punishment: {move}'**
  String scoutBlunderPunish(String move);

  /// No description provided for @scoutBlunderBoard.
  ///
  /// In en, this message translates to:
  /// **'Board: their blunder {move} (red arrow) and the reply that punishes it {reply} (green arrow)'**
  String scoutBlunderBoard(String move, String reply);

  /// No description provided for @scoutBlunderTipHangingPiece.
  ///
  /// In en, this message translates to:
  /// **'Every move, check what they just left undefended: they often forget their pieces.'**
  String get scoutBlunderTipHangingPiece;

  /// No description provided for @scoutBlunderTipFork.
  ///
  /// In en, this message translates to:
  /// **'Look for forks: they often leave two targets you can hit with one move.'**
  String get scoutBlunderTipFork;

  /// No description provided for @scoutBlunderTipBackRank.
  ///
  /// In en, this message translates to:
  /// **'Aim at their back rank: they often forget to give their king some air.'**
  String get scoutBlunderTipBackRank;

  /// No description provided for @scoutBlunderTipThrownWin.
  ///
  /// In en, this message translates to:
  /// **'Even when you\'re worse, don\'t give up: they often blunder in winning positions.'**
  String get scoutBlunderTipThrownWin;

  /// No description provided for @scoutBlunderTipNone.
  ///
  /// In en, this message translates to:
  /// **'No type of blunder stands out: watch every mistake they make and punish it.'**
  String get scoutBlunderTipNone;

  /// No description provided for @scoutWhitePlanLabel.
  ///
  /// In en, this message translates to:
  /// **'Your plan against their white'**
  String get scoutWhitePlanLabel;

  /// No description provided for @scoutBlackPlanLabel.
  ///
  /// In en, this message translates to:
  /// **'Your plan against their black'**
  String get scoutBlackPlanLabel;

  /// No description provided for @scoutWhiteLabel.
  ///
  /// In en, this message translates to:
  /// **'The openings they play most with white'**
  String get scoutWhiteLabel;

  /// No description provided for @scoutBlackLabel.
  ///
  /// In en, this message translates to:
  /// **'The openings they play most with black'**
  String get scoutBlackLabel;

  /// No description provided for @scoutOpeningGames.
  ///
  /// In en, this message translates to:
  /// **'{games, plural, =1{1 game with this color} other{{games} games with this color}}'**
  String scoutOpeningGames(int games);

  /// No description provided for @scoutPlanLabel.
  ///
  /// In en, this message translates to:
  /// **'Your game plan'**
  String get scoutPlanLabel;

  /// No description provided for @scoutPlanTitle.
  ///
  /// In en, this message translates to:
  /// **'Key points'**
  String get scoutPlanTitle;

  /// No description provided for @scoutPlanTopicCadence.
  ///
  /// In en, this message translates to:
  /// **'Time control'**
  String get scoutPlanTopicCadence;

  /// No description provided for @scoutPlanTopicAsBlack.
  ///
  /// In en, this message translates to:
  /// **'When they play white'**
  String get scoutPlanTopicAsBlack;

  /// No description provided for @scoutPlanTopicAsWhite.
  ///
  /// In en, this message translates to:
  /// **'When they play black'**
  String get scoutPlanTopicAsWhite;

  /// No description provided for @scoutPlanTopicBlunders.
  ///
  /// In en, this message translates to:
  /// **'Their blunders'**
  String get scoutPlanTopicBlunders;

  /// No description provided for @scoutPlanTopicPhase.
  ///
  /// In en, this message translates to:
  /// **'Game phase'**
  String get scoutPlanTopicPhase;

  /// No description provided for @scoutPlanTopicTime.
  ///
  /// In en, this message translates to:
  /// **'Clock'**
  String get scoutPlanTopicTime;

  /// No description provided for @scoutPlanTopicTilt.
  ///
  /// In en, this message translates to:
  /// **'After a loss'**
  String get scoutPlanTopicTilt;

  /// No description provided for @scoutPlanTopicHours.
  ///
  /// In en, this message translates to:
  /// **'Time of day'**
  String get scoutPlanTopicHours;

  /// No description provided for @scoutPlanTopicForm.
  ///
  /// In en, this message translates to:
  /// **'Current form'**
  String get scoutPlanTopicForm;

  /// No description provided for @scoutPlanSeeSlide.
  ///
  /// In en, this message translates to:
  /// **'See the details'**
  String get scoutPlanSeeSlide;

  /// No description provided for @scoutIntroBase.
  ///
  /// In en, this message translates to:
  /// **'{games, plural, =1{We analyze their only {timeClass} game from the last {days} days: their main time control.} other{We analyze their {games} {timeClass} games from the last {days} days: their main time control.}}'**
  String scoutIntroBase(int games, String timeClass, int days);

  /// No description provided for @scoutCadenceSingle.
  ///
  /// In en, this message translates to:
  /// **'No other time control played over the period.'**
  String get scoutCadenceSingle;

  /// No description provided for @scoutCadenceSame.
  ///
  /// In en, this message translates to:
  /// **'It\'s also their least successful one ({percent} wins).'**
  String scoutCadenceSame(String percent);

  /// No description provided for @scoutCadenceOther.
  ///
  /// In en, this message translates to:
  /// **'Their least successful time control is {timeClass}: {percent} wins over {games} games.'**
  String scoutCadenceOther(String timeClass, String percent, int games);

  /// No description provided for @scoutCadenceOtherRating.
  ///
  /// In en, this message translates to:
  /// **'{games, plural, =1{Their lowest rating is in {timeClass} (1 game).} other{Their lowest rating is in {timeClass} ({games} games).}}'**
  String scoutCadenceOtherRating(String timeClass, int games);

  /// No description provided for @scoutCadenceFewGames.
  ///
  /// In en, this message translates to:
  /// **'{games, plural, =1{{timeClass} seems harder for them, but from a single game: to be confirmed.} other{{timeClass} seems harder for them, but from only {games} games: to be confirmed.}}'**
  String scoutCadenceFewGames(String timeClass, int games);

  /// No description provided for @scoutMainMove.
  ///
  /// In en, this message translates to:
  /// **'First move: {move} in {percent} of their games.'**
  String scoutMainMove(String move, String percent);

  /// No description provided for @scoutReplyTarget.
  ///
  /// In en, this message translates to:
  /// **'Against {move}, reply {reply}: only {percent} wins for your opponent ({games} games).'**
  String scoutReplyTarget(String move, String reply, String percent, int games);

  /// No description provided for @scoutReplyAvoid.
  ///
  /// In en, this message translates to:
  /// **'Against {move}, avoid {reply}: {percent} wins for your opponent ({games} games).'**
  String scoutReplyAvoid(String move, String reply, String percent, int games);

  /// No description provided for @scoutReplyNone.
  ///
  /// In en, this message translates to:
  /// **'No reply to {move} stands out yet: play the one you know best.'**
  String scoutReplyNone(String move);

  /// No description provided for @scoutFirstMoveTarget.
  ///
  /// In en, this message translates to:
  /// **'Open with {move}: only {percent} wins for your opponent ({games} games).'**
  String scoutFirstMoveTarget(String move, String percent, int games);

  /// No description provided for @scoutFirstMoveAvoid.
  ///
  /// In en, this message translates to:
  /// **'Avoid opening with {move}: {percent} wins for your opponent ({games} games).'**
  String scoutFirstMoveAvoid(String move, String percent, int games);

  /// No description provided for @scoutFirstMoveNone.
  ///
  /// In en, this message translates to:
  /// **'No first move stands out yet: play what you know best.'**
  String get scoutFirstMoveNone;

  /// A move followed by the name of the opening it leads to, e.g. "1…e6 (Horwitz Defense)"
  ///
  /// In en, this message translates to:
  /// **'{move} ({name})'**
  String scoutMoveWithName(String move, String name);

  /// No description provided for @scoutIntroTitle.
  ///
  /// In en, this message translates to:
  /// **'How to beat {username}'**
  String scoutIntroTitle(String username);

  /// Time control analyzed, under the player name; timeClass = chess.com code (bullet, blitz, rapid)
  ///
  /// In en, this message translates to:
  /// **'{timeClass, select, bullet{in bullet} blitz{in blitz} rapid{in rapid} other{in {timeClass}}}'**
  String scoutIntroTimeClass(String timeClass);

  /// Per-opening tip: a move sequence the user can choose, after which the scouted player wins little; moves = numbered SAN line (1.e4 c5 2.Nc3)
  ///
  /// In en, this message translates to:
  /// **'{games, plural, =1{Aim for {moves}: they only win {percent} there (1 game).} other{Aim for {moves}: they only win {percent} there ({games} games).}}'**
  String scoutOpeningAdvicePlay(String moves, String percent, int games);

  /// No description provided for @scoutOpeningAdviceAvoid.
  ///
  /// In en, this message translates to:
  /// **'{games, plural, =1{Avoid {moves}: they win {percent} there (1 game).} other{Avoid {moves}: they win {percent} there ({games} games).}}'**
  String scoutOpeningAdviceAvoid(String moves, String percent, int games);

  /// No description provided for @scoutOpeningStrong.
  ///
  /// In en, this message translates to:
  /// **'This is their territory: come well prepared.'**
  String get scoutOpeningStrong;

  /// No description provided for @scoutOpeningWeak.
  ///
  /// In en, this message translates to:
  /// **'They are less comfortable here.'**
  String get scoutOpeningWeak;

  /// No description provided for @scoutOpeningNothing.
  ///
  /// In en, this message translates to:
  /// **'No move stands out in this opening.'**
  String get scoutOpeningNothing;

  /// No description provided for @scoutOpeningPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous opening'**
  String get scoutOpeningPrevious;

  /// No description provided for @scoutOpeningNext.
  ///
  /// In en, this message translates to:
  /// **'Next opening'**
  String get scoutOpeningNext;

  /// No description provided for @scoutBlunderPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous blunder type'**
  String get scoutBlunderPrevious;

  /// No description provided for @scoutBlunderNext.
  ///
  /// In en, this message translates to:
  /// **'Next blunder type'**
  String get scoutBlunderNext;

  /// No description provided for @scoutBlunderPage.
  ///
  /// In en, this message translates to:
  /// **'Blunder type {index} of {count}'**
  String scoutBlunderPage(int index, int count);

  /// No description provided for @scoutBlunderGroupCount.
  ///
  /// In en, this message translates to:
  /// **'{count} of their {blunders} blunders'**
  String scoutBlunderGroupCount(int count, int blunders);

  /// No description provided for @scoutOpeningPage.
  ///
  /// In en, this message translates to:
  /// **'Opening {index} of {count}'**
  String scoutOpeningPage(int index, int count);

  /// No description provided for @scoutOpeningResults.
  ///
  /// In en, this message translates to:
  /// **'{games, plural, =1{1 game · {percent} wins} other{{games} games · {percent} wins}}'**
  String scoutOpeningResults(int games, String percent);

  /// No description provided for @changelogV190.
  ///
  /// In en, this message translates to:
  /// **'New: “How to beat this player”, their weak spots and tips in slides\nTheir current form shown as a chess piece\nOpening tips on the moves you choose\nHome: “Show stats” or “How to beat this player”'**
  String get changelogV190;

  /// No description provided for @scoutAnalyzing.
  ///
  /// In en, this message translates to:
  /// **'Analyzing games…'**
  String get scoutAnalyzing;

  /// No description provided for @scoutNotEnough.
  ///
  /// In en, this message translates to:
  /// **'Not enough games to tell'**
  String get scoutNotEnough;

  /// No description provided for @scoutPhaseLabel.
  ///
  /// In en, this message translates to:
  /// **'Where your opponent cracks'**
  String get scoutPhaseLabel;

  /// No description provided for @scoutPhaseExplain.
  ///
  /// In en, this message translates to:
  /// **'Games grouped by the phase in which they end.'**
  String get scoutPhaseExplain;

  /// No description provided for @scoutPhaseTipOpening.
  ///
  /// In en, this message translates to:
  /// **'Put on pressure from the opening: that\'s where your opponent wins least.'**
  String get scoutPhaseTipOpening;

  /// No description provided for @scoutPhaseTipMiddlegame.
  ///
  /// In en, this message translates to:
  /// **'Keep pieces on and complicate the middlegame: that\'s where your opponent wins least.'**
  String get scoutPhaseTipMiddlegame;

  /// No description provided for @scoutPhaseTipEndgame.
  ///
  /// In en, this message translates to:
  /// **'Simplify and head for the endgame: that\'s where your opponent wins least.'**
  String get scoutPhaseTipEndgame;

  /// No description provided for @scoutPhaseTipNone.
  ///
  /// In en, this message translates to:
  /// **'No clearly weaker phase: their level is steady from start to finish.'**
  String get scoutPhaseTipNone;

  /// No description provided for @scoutTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Time management'**
  String get scoutTimeLabel;

  /// No description provided for @scoutTimeSlow.
  ///
  /// In en, this message translates to:
  /// **'Slow'**
  String get scoutTimeSlow;

  /// No description provided for @scoutTimeBalanced.
  ///
  /// In en, this message translates to:
  /// **'Balanced'**
  String get scoutTimeBalanced;

  /// No description provided for @scoutTimeFast.
  ///
  /// In en, this message translates to:
  /// **'Fast'**
  String get scoutTimeFast;

  /// No description provided for @scoutTimeMiddlegame.
  ///
  /// In en, this message translates to:
  /// **'End of the opening: {gap} of the starting time compared with their opponent'**
  String scoutTimeMiddlegame(String gap);

  /// No description provided for @scoutTimeEndgame.
  ///
  /// In en, this message translates to:
  /// **'Entering the endgame: {gap} of the starting time'**
  String scoutTimeEndgame(String gap);

  /// No description provided for @scoutTimeTimeouts.
  ///
  /// In en, this message translates to:
  /// **'{percent} of their losses on time'**
  String scoutTimeTimeouts(String percent);

  /// No description provided for @scoutTimeTipSlow.
  ///
  /// In en, this message translates to:
  /// **'Play fast and keep the clock pressure on: time is their weak spot.'**
  String get scoutTimeTipSlow;

  /// No description provided for @scoutTimeTipBalanced.
  ///
  /// In en, this message translates to:
  /// **'Balanced time management: no clock trap, it will all be decided on the board.'**
  String get scoutTimeTipBalanced;

  /// No description provided for @scoutTimeTipFast.
  ///
  /// In en, this message translates to:
  /// **'Your opponent plays fast: take your time and look for complex positions.'**
  String get scoutTimeTipFast;

  /// No description provided for @scoutTiltLabel.
  ///
  /// In en, this message translates to:
  /// **'After a loss'**
  String get scoutTiltLabel;

  /// No description provided for @scoutTiltTilts.
  ///
  /// In en, this message translates to:
  /// **'It rattles them'**
  String get scoutTiltTilts;

  /// No description provided for @scoutTiltSteady.
  ///
  /// In en, this message translates to:
  /// **'No change'**
  String get scoutTiltSteady;

  /// No description provided for @scoutTiltResilient.
  ///
  /// In en, this message translates to:
  /// **'It fires them up'**
  String get scoutTiltResilient;

  /// No description provided for @scoutTiltAfterRow.
  ///
  /// In en, this message translates to:
  /// **'Right after a loss'**
  String get scoutTiltAfterRow;

  /// No description provided for @scoutTiltUsualRow.
  ///
  /// In en, this message translates to:
  /// **'Usually'**
  String get scoutTiltUsualRow;

  /// No description provided for @scoutTiltExplain.
  ///
  /// In en, this message translates to:
  /// **'Games started less than an hour after a loss.'**
  String get scoutTiltExplain;

  /// No description provided for @scoutTiltTipTilts.
  ///
  /// In en, this message translates to:
  /// **'If you win, offer a rematch right away: just after a loss, your opponent wins much less.'**
  String get scoutTiltTipTilts;

  /// No description provided for @scoutTiltTipResilient.
  ///
  /// In en, this message translates to:
  /// **'Beware the rematch: just after a loss, your opponent wins even more.'**
  String get scoutTiltTipResilient;

  /// No description provided for @scoutTiltTipSteady.
  ///
  /// In en, this message translates to:
  /// **'A loss doesn\'t change their game: no rematch effect to expect.'**
  String get scoutTiltTipSteady;

  /// No description provided for @scoutHoursLabel.
  ///
  /// In en, this message translates to:
  /// **'By time of day'**
  String get scoutHoursLabel;

  /// No description provided for @scoutHoursCaption.
  ///
  /// In en, this message translates to:
  /// **'their weakest time of day'**
  String get scoutHoursCaption;

  /// No description provided for @scoutHoursExplain.
  ///
  /// In en, this message translates to:
  /// **'Game start time, in your device\'s time zone.'**
  String get scoutHoursExplain;

  /// No description provided for @scoutDayPartMorning.
  ///
  /// In en, this message translates to:
  /// **'In the morning'**
  String get scoutDayPartMorning;

  /// No description provided for @scoutDayPartAfternoon.
  ///
  /// In en, this message translates to:
  /// **'In the afternoon'**
  String get scoutDayPartAfternoon;

  /// No description provided for @scoutDayPartEvening.
  ///
  /// In en, this message translates to:
  /// **'In the evening'**
  String get scoutDayPartEvening;

  /// No description provided for @scoutDayPartNight.
  ///
  /// In en, this message translates to:
  /// **'At night'**
  String get scoutDayPartNight;

  /// No description provided for @scoutDayPartMorningRow.
  ///
  /// In en, this message translates to:
  /// **'Morning (5 am – 12 pm)'**
  String get scoutDayPartMorningRow;

  /// No description provided for @scoutDayPartAfternoonRow.
  ///
  /// In en, this message translates to:
  /// **'Afternoon (12 pm – 6 pm)'**
  String get scoutDayPartAfternoonRow;

  /// No description provided for @scoutDayPartEveningRow.
  ///
  /// In en, this message translates to:
  /// **'Evening (6 pm – 10 pm)'**
  String get scoutDayPartEveningRow;

  /// No description provided for @scoutDayPartNightRow.
  ///
  /// In en, this message translates to:
  /// **'Night (10 pm – 5 am)'**
  String get scoutDayPartNightRow;

  /// No description provided for @scoutHoursTipMorning.
  ///
  /// In en, this message translates to:
  /// **'If you can, play them in the morning: only {percent} wins for your opponent.'**
  String scoutHoursTipMorning(String percent);

  /// No description provided for @scoutHoursTipAfternoon.
  ///
  /// In en, this message translates to:
  /// **'If you can, play them in the afternoon: only {percent} wins for your opponent.'**
  String scoutHoursTipAfternoon(String percent);

  /// No description provided for @scoutHoursTipEvening.
  ///
  /// In en, this message translates to:
  /// **'If you can, play them in the evening: only {percent} wins for your opponent.'**
  String scoutHoursTipEvening(String percent);

  /// No description provided for @scoutHoursTipNight.
  ///
  /// In en, this message translates to:
  /// **'If you can, play them at night: only {percent} wins for your opponent.'**
  String scoutHoursTipNight(String percent);

  /// No description provided for @scoutHoursTipNone.
  ///
  /// In en, this message translates to:
  /// **'Time of day makes no difference to their level.'**
  String get scoutHoursTipNone;

  /// No description provided for @scoutPhaseNone.
  ///
  /// In en, this message translates to:
  /// **'No weak phase'**
  String get scoutPhaseNone;

  /// No description provided for @scoutHoursNone.
  ///
  /// In en, this message translates to:
  /// **'No weak time of day'**
  String get scoutHoursNone;

  /// No description provided for @changelogV1100.
  ///
  /// In en, this message translates to:
  /// **'“How to beat this player”: the phase where your opponent cracks\nTheir time management and how they react after a loss\nTheir weakest times of day\nA fuller game plan'**
  String get changelogV1100;

  /// No description provided for @changelogV1110.
  ///
  /// In en, this message translates to:
  /// **'Share the monthly recap or “How to beat this player” with their own link\nA shared stats link opens the stats straight away\nThe monthly recap starts on its own only when you search for a player'**
  String get changelogV1110;

  /// No description provided for @scoutIntroBaseChosen.
  ///
  /// In en, this message translates to:
  /// **'{games, plural, =1{We analyze their only {timeClass} game from the last {days} days.} other{We analyze their {games} {timeClass} games from the last {days} days.}}'**
  String scoutIntroBaseChosen(int games, String timeClass, int days);

  /// No description provided for @scoutCadenceSameChosen.
  ///
  /// In en, this message translates to:
  /// **'It\'s their least successful time control ({percent} wins).'**
  String scoutCadenceSameChosen(String percent);

  /// No description provided for @changelogV1120.
  ///
  /// In en, this message translates to:
  /// **'“How to beat this player”: choose the time control to analyze\nA shortcut to their least successful time control\nA link to share for each time control\nShorter slideshow when there are too few games to conclude'**
  String get changelogV1120;

  /// No description provided for @changelogV1130.
  ///
  /// In en, this message translates to:
  /// **'New “Improvement areas” tab, next to the stats\n“Improve your opening”: the move you keep repeating that costs you the advantage, and the better move to play\nA board in the app\'s colours to see the position at a glance\nNothing to fix? The app tells you your opening holds up'**
  String get changelogV1130;

  /// No description provided for @changelogV1150.
  ///
  /// In en, this message translates to:
  /// **'New “Move quality” card: each of your moves rated, from Genius to Blunder\nThe analysis starts on its own and runs right in your browser\nAnalyse more of your games whenever you like'**
  String get changelogV1150;

  /// No description provided for @changelogV1220.
  ///
  /// In en, this message translates to:
  /// **'New \"Your priorities\" card in \"Improvement areas\": personalised advice, most important first\nAn opening that works less well for you? The app shows you where to start\n\"Your goal\": the next Elo milestone to reach, and how to get there\nYour accuracy compared with players stronger than you'**
  String get changelogV1220;

  /// No description provided for @changelogV1210.
  ///
  /// In en, this message translates to:
  /// **'New \"How your play is evolving\" card: your accuracy and your opponents\', week after week\nNew \"Draws\" card: how they come about\nLosses avoided or wins missed? Your draws at a glance\nAborted games no longer count as draws'**
  String get changelogV1210;

  /// No description provided for @changelogV1200.
  ///
  /// In en, this message translates to:
  /// **'Compare yourself with players at your level in \"Your profile\" and \"Move quality\"\nNew \"Compare with\" filter: your opponents, players at your level, or just you\n\"Move quality\": the comparison\'s average as a ring around yours\nA single comparison curve on the radar, easier to read'**
  String get changelogV1200;

  /// No description provided for @changelogV1190.
  ///
  /// In en, this message translates to:
  /// **'\"How to beat this player\" comes alive: their photo, a time-control roulette and their current form, animated\nTheir openings to browse, replayed on the board\nTheir most frequent blunders, with examples\nA clearer game plan: tap a tip to see the details again\nMore accurate rating history, even after a long break'**
  String get changelogV1190;

  /// No description provided for @changelogV1180.
  ///
  /// In en, this message translates to:
  /// **'Monthly recap completely redesigned: more visual and more animated\nYour activity as a calendar and your playing hours on a clock face\nYour winning streaks build up, level after level\nHead-to-head with your most-faced opponent, and your best win to replay'**
  String get changelogV1180;

  /// No description provided for @changelogV1170.
  ///
  /// In en, this message translates to:
  /// **'Your opponents\' countries and your game analysis load much faster\n\"Your profile\": a fairer blunder score, and a category without enough games is no longer scored 0\nYour strength in green, what to work on in red\n\"Improvement areas\": the filters show the games actually analysed\nComing soon: compare yourself with players at your level'**
  String get changelogV1170;

  /// No description provided for @changelogV1160.
  ///
  /// In en, this message translates to:
  /// **'New \"Your profile\" card: your strengths and weaknesses at a glance, compared with your opponents\nNew \"Your blunders\" card: what they cost you and when they happen\n\"Improvement areas\": filters by time control, colour and opening, and a link to share\n\"Move quality\": a simple view, easier to read\nMore reliable opening analysis, even when the service is busy'**
  String get changelogV1160;

  /// No description provided for @changelogV1140.
  ///
  /// In en, this message translates to:
  /// **'New “Playing days” card: your games day by day, calendar style\nFind out whether you play better at the weekend or on weekdays\n“Improve your opening”: replay the moves up to the position to fix\nMuch faster opening analysis from your second visit'**
  String get changelogV1140;

  /// No description provided for @tabStats.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get tabStats;

  /// No description provided for @tabImprovement.
  ///
  /// In en, this message translates to:
  /// **'Improvement areas'**
  String get tabImprovement;

  /// No description provided for @improvementFiltersNote.
  ///
  /// In en, this message translates to:
  /// **'These cards cover your rated games over the last 3 months. They analyse one time control at a time: by default, your most played one. Openings played fewer than {count} times are greyed out.'**
  String improvementFiltersNote(int count);

  /// No description provided for @improvementNoFilteredGames.
  ///
  /// In en, this message translates to:
  /// **'No rated games over the last 3 months for these filters.'**
  String get improvementNoFilteredGames;

  /// No description provided for @improvementFiltersSummary.
  ///
  /// In en, this message translates to:
  /// **'Rated · 3 months'**
  String get improvementFiltersSummary;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Your profile'**
  String get profileTitle;

  /// No description provided for @profileIntro.
  ///
  /// In en, this message translates to:
  /// **'Your score out of 100 for the accuracy of your moves in each phase and in decisive moments (conversion, defence, tactics, blunders, time), compared with the average of all your opponents in the same games.'**
  String get profileIntro;

  /// No description provided for @profileYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get profileYou;

  /// No description provided for @profileOpponents.
  ///
  /// In en, this message translates to:
  /// **'Your opponents (average)'**
  String get profileOpponents;

  /// No description provided for @profileOpponentsShort.
  ///
  /// In en, this message translates to:
  /// **'Opponents'**
  String get profileOpponentsShort;

  /// No description provided for @profileAxisOpening.
  ///
  /// In en, this message translates to:
  /// **'Opening'**
  String get profileAxisOpening;

  /// No description provided for @profileAxisMiddlegame.
  ///
  /// In en, this message translates to:
  /// **'Middlegame'**
  String get profileAxisMiddlegame;

  /// No description provided for @profileAxisEndgame.
  ///
  /// In en, this message translates to:
  /// **'Endgame'**
  String get profileAxisEndgame;

  /// No description provided for @profileAxisTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get profileAxisTime;

  /// No description provided for @profileAxisConversion.
  ///
  /// In en, this message translates to:
  /// **'Conversion'**
  String get profileAxisConversion;

  /// No description provided for @profileAxisDefense.
  ///
  /// In en, this message translates to:
  /// **'Defence'**
  String get profileAxisDefense;

  /// No description provided for @profileAxisTactics.
  ///
  /// In en, this message translates to:
  /// **'Tactics'**
  String get profileAxisTactics;

  /// No description provided for @profileAxisBlunderFree.
  ///
  /// In en, this message translates to:
  /// **'Blunders'**
  String get profileAxisBlunderFree;

  /// No description provided for @profileAxisBlunderFreeGoal.
  ///
  /// In en, this message translates to:
  /// **'Avoiding blunders'**
  String get profileAxisBlunderFreeGoal;

  /// No description provided for @profileBlunderEvery.
  ///
  /// In en, this message translates to:
  /// **'one blunder every {moves} moves'**
  String profileBlunderEvery(String moves);

  /// No description provided for @profileBlunderNone.
  ///
  /// In en, this message translates to:
  /// **'no blunders'**
  String get profileBlunderNone;

  /// No description provided for @profileBlunderRates.
  ///
  /// In en, this message translates to:
  /// **'You: {mine} · Opponents: {theirs}'**
  String profileBlunderRates(String mine, String theirs);

  /// No description provided for @profileHowBlunderFree.
  ///
  /// In en, this message translates to:
  /// **'A reversed blunder rate: the fewer blunders you make per move, the higher the score. A blunder is a move losing you at least 20 points of winning chances; missed opportunities are counted separately, as in \"Move quality\". 6 blunders per 100 moves score 50, and every time you halve your blunders you gain 20 points: 3 per 100 moves score 70, 1.5 per 100 moves score 90. Needs at least {games} games.'**
  String profileHowBlunderFree(int games);

  /// No description provided for @profileGroupAccuracy.
  ///
  /// In en, this message translates to:
  /// **'Move accuracy'**
  String get profileGroupAccuracy;

  /// No description provided for @profileGroupMoments.
  ///
  /// In en, this message translates to:
  /// **'Decisive moments'**
  String get profileGroupMoments;

  /// No description provided for @profileHowConversion.
  ///
  /// In en, this message translates to:
  /// **'Among the games in which you had at least an 80% chance of winning (about 3.8 pawns ahead), the share you won. A win thrown away, a draw or a loss on time in those games lowers the score. Needs at least {games} such games.'**
  String profileHowConversion(int games);

  /// No description provided for @profileHowDefense.
  ///
  /// In en, this message translates to:
  /// **'Among the games in which your winning chances dropped to 20% or less (about 3.8 pawns behind), the share you didn\'t lose (draw or win). Needs at least {games} such games.'**
  String profileHowDefense(int games);

  /// No description provided for @profileHowTactics.
  ///
  /// In en, this message translates to:
  /// **'When your opponent makes a mistake costing them at least 10 points of winning chances, the share of times you punish it: your reply gives back less than 5 of those points. Needs at least {chances} opponent mistakes.'**
  String profileHowTactics(int chances);

  /// No description provided for @profileHowWinChances.
  ///
  /// In en, this message translates to:
  /// **'Winning chances (0 to 100%) come from Stockfish\'s evaluation of each position (or the Lichess opening database), using the Lichess formula.'**
  String get profileHowWinChances;

  /// No description provided for @profileScale.
  ///
  /// In en, this message translates to:
  /// **'On the chart, every branch uses the same scale, which gives more room to high scores: each third of the radius covers 0 to 50, 50 to 75, then 75 to 100 (the circles stand for 50 and 75).'**
  String get profileScale;

  /// No description provided for @profileChartLabel.
  ///
  /// In en, this message translates to:
  /// **'Radar chart of your scores (accuracy by phase and decisive moments), compared with your opponents'**
  String get profileChartLabel;

  /// No description provided for @profileStrength.
  ///
  /// In en, this message translates to:
  /// **'Strength: {axis}'**
  String profileStrength(String axis);

  /// No description provided for @profileWeakness.
  ///
  /// In en, this message translates to:
  /// **'To work on: {axis}'**
  String profileWeakness(String axis);

  /// No description provided for @profileGames.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Based on 1 analysed game} other{Based on {count} analysed games}}'**
  String profileGames(int count);

  /// No description provided for @profileHowAccuracy.
  ///
  /// In en, this message translates to:
  /// **'Each move is evaluated by Stockfish (or the Lichess opening database). We measure how much of your winning chances it loses, then turn that into an accuracy out of 100 with the Lichess formula: a perfect move scores 100, a move losing 10 points of winning chances about 64, a blunder losing 30 points about 25.'**
  String get profileHowAccuracy;

  /// No description provided for @profileTapHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a category to see how it\'s calculated'**
  String get profileTapHint;

  /// No description provided for @profileLevel.
  ///
  /// In en, this message translates to:
  /// **'Players at your level (average)'**
  String get profileLevel;

  /// No description provided for @profileLevelShort.
  ///
  /// In en, this message translates to:
  /// **'Players at\nyour level'**
  String get profileLevelShort;

  /// No description provided for @profileLevelBase.
  ///
  /// In en, this message translates to:
  /// **'Players at your level: {players, plural, =1{1 player} other{{players} players}} whose median {timeClass} rating over 3 months is between {min} and {max} (yours: {rating}), over {games, plural, =1{1 game} other{{games} games}}'**
  String profileLevelBase(
      int players, int games, int min, int max, int rating, String timeClass);

  /// No description provided for @profileLevelTooFew.
  ///
  /// In en, this message translates to:
  /// **'Comparison with players at your level ({min}–{max} in {timeClass}): {players, plural, =0{no players} =1{only 1 player} other{only {players} players}} in the database so far, {needed} are needed. Comparing with your opponents meanwhile.'**
  String profileLevelTooFew(
      int players, int needed, int min, int max, String timeClass);

  /// No description provided for @profileHowLevel.
  ///
  /// In en, this message translates to:
  /// **'Players at your level: the same calculation on the rated games of the other players in the database in your time control, those whose median rating over 3 months is within {width} points of yours (the median is not thrown off by peaks and slumps). At most the {perPlayer} most recent games of each, so that no one weighs more than the others.'**
  String profileHowLevel(int width, int perPlayer);

  /// No description provided for @profileAxisScores.
  ///
  /// In en, this message translates to:
  /// **'You: {player} · Opponents: {opponents}'**
  String profileAxisScores(String player, String opponents);

  /// No description provided for @profileAxisCases.
  ///
  /// In en, this message translates to:
  /// **'Based on {player} situations for you and {opponents} for your opponents'**
  String profileAxisCases(int player, int opponents);

  /// No description provided for @profileHowOpening.
  ///
  /// In en, this message translates to:
  /// **'The average accuracy of your moves until both sides have developed their knights and bishops and moved their king. Known theory moves count too.'**
  String get profileHowOpening;

  /// No description provided for @profileHowMiddlegame.
  ///
  /// In en, this message translates to:
  /// **'The average accuracy of your moves between the end of the opening and the start of the endgame.'**
  String get profileHowMiddlegame;

  /// No description provided for @profileHowEndgame.
  ///
  /// In en, this message translates to:
  /// **'The average accuracy of your moves once at most 6 pieces are left on the board (kings and pawns aside).'**
  String get profileHowEndgame;

  /// No description provided for @profileHowMinMoves.
  ///
  /// In en, this message translates to:
  /// **'Forced moves (only one legal move) don\'t count, and at least {moves} moves are needed for a score (otherwise: —).'**
  String profileHowMinMoves(int moves);

  /// No description provided for @profileHowTime.
  ///
  /// In en, this message translates to:
  /// **'The average of two scores: the share of games in which you never dropped below 10% of your starting time, and your accuracy once below it. Needs at least 5 games with a clock; not scored in daily games.'**
  String get profileHowTime;

  /// No description provided for @profileHowOpponents.
  ///
  /// In en, this message translates to:
  /// **'Your opponents: the same calculation on their moves in the same games, all opponents together. Comparing with them takes your level into account: the gap matters more than the score itself.'**
  String get profileHowOpponents;

  /// No description provided for @prioritiesTitle.
  ///
  /// In en, this message translates to:
  /// **'Your priorities'**
  String get prioritiesTitle;

  /// No description provided for @prioritiesScope.
  ///
  /// In en, this message translates to:
  /// **'{timeClass} · last 3 months · rated games'**
  String prioritiesScope(String timeClass);

  /// No description provided for @prioritiesIntro.
  ///
  /// In en, this message translates to:
  /// **'What you would gain most from working on according to your stats, starting with what seems to cost you the most games.'**
  String get prioritiesIntro;

  /// No description provided for @prioritiesLoading.
  ///
  /// In en, this message translates to:
  /// **'Analysing your games… {done} of {total}. Advice on your blunders, tactics and winning positions will be added at the end.'**
  String prioritiesLoading(int done, int total);

  /// No description provided for @prioritiesIncomplete.
  ///
  /// In en, this message translates to:
  /// **'The analysis of your games was interrupted: some advice may be missing.'**
  String get prioritiesIncomplete;

  /// No description provided for @prioritiesNone.
  ///
  /// In en, this message translates to:
  /// **'No clear weakness stands out in your games. Keep it up!'**
  String get prioritiesNone;

  /// No description provided for @prioritiesTooFew.
  ///
  /// In en, this message translates to:
  /// **'At least {games} rated games are needed to give you advice.'**
  String prioritiesTooFew(int games);

  /// No description provided for @prioritiesSample.
  ///
  /// In en, this message translates to:
  /// **'Blunders, tactics and winning positions: based on your last {games} games analysed by Stockfish.'**
  String prioritiesSample(int games);

  /// No description provided for @prioritiesSeeOpening.
  ///
  /// In en, this message translates to:
  /// **'See the analysis of this opening'**
  String get prioritiesSeeOpening;

  /// No description provided for @prioritiesSeeBlunders.
  ///
  /// In en, this message translates to:
  /// **'See your blunders'**
  String get prioritiesSeeBlunders;

  /// No description provided for @prioritiesSeeProfile.
  ///
  /// In en, this message translates to:
  /// **'See your profile'**
  String get prioritiesSeeProfile;

  /// No description provided for @priorityOpeningTitle.
  ///
  /// In en, this message translates to:
  /// **'Opening to work on: {opening}'**
  String priorityOpeningTitle(String opening);

  /// No description provided for @priorityOpeningFinding.
  ///
  /// In en, this message translates to:
  /// **'It is your most played opening as {color, select, white{White} other{Black}} ({games} games), but you only win {rate}% of them, against {other}% in your other games with this colour.'**
  String priorityOpeningFinding(String color, int games, int rate, int other);

  /// No description provided for @priorityOpeningMistake.
  ///
  /// In en, this message translates to:
  /// **'Start by fixing a move you keep repeating: instead of {move}, play {best}.'**
  String priorityOpeningMistake(String move, String best);

  /// No description provided for @priorityOpeningSolid.
  ///
  /// In en, this message translates to:
  /// **'No repeated move is to blame early in the game: work on the middlegame plans that follow instead.'**
  String get priorityOpeningSolid;

  /// No description provided for @priorityOpeningGeneric.
  ///
  /// In en, this message translates to:
  /// **'The “Improve your opening” block below looks for the repeated move that costs you the most.'**
  String get priorityOpeningGeneric;

  /// No description provided for @priorityAfterLossTitle.
  ///
  /// In en, this message translates to:
  /// **'Take a break after a loss'**
  String get priorityAfterLossTitle;

  /// No description provided for @priorityAfterLossFinding.
  ///
  /// In en, this message translates to:
  /// **'You win {rate}% of the {games} games started within an hour of a loss, against {other}% overall.'**
  String priorityAfterLossFinding(int rate, int games, int other);

  /// No description provided for @priorityAfterLossAdvice.
  ///
  /// In en, this message translates to:
  /// **'Before starting another game, look at what turned the last one around, or stop for a few minutes.'**
  String get priorityAfterLossAdvice;

  /// No description provided for @priorityTimeTitle.
  ///
  /// In en, this message translates to:
  /// **'Manage your time better'**
  String get priorityTimeTitle;

  /// No description provided for @priorityTimeFinding.
  ///
  /// In en, this message translates to:
  /// **'{timeouts} of your {losses} losses are on time ({rate}%).'**
  String priorityTimeFinding(int timeouts, int losses, int rate);

  /// No description provided for @priorityTimeAdvice.
  ///
  /// In en, this message translates to:
  /// **'Play the openings you know faster and keep time for the end of the game. A time control with increment can also help.'**
  String get priorityTimeAdvice;

  /// No description provided for @priorityConversionTitle.
  ///
  /// In en, this message translates to:
  /// **'Convert your winning positions'**
  String get priorityConversionTitle;

  /// No description provided for @priorityConversionFinding.
  ///
  /// In en, this message translates to:
  /// **'You win {rate}% of the {games} games in which you had a winning position, against {other}% for your opponents.'**
  String priorityConversionFinding(int rate, int games, int other);

  /// No description provided for @priorityConversionAdvice.
  ///
  /// In en, this message translates to:
  /// **'When you are ahead, trade pieces, avoid complications and first look for what your opponent is threatening.'**
  String get priorityConversionAdvice;

  /// No description provided for @priorityTacticsTitle.
  ///
  /// In en, this message translates to:
  /// **'Punish your opponents\' mistakes'**
  String get priorityTacticsTitle;

  /// No description provided for @priorityTacticsFinding.
  ///
  /// In en, this message translates to:
  /// **'You punish {rate}% of your opponents\' {chances} mistakes, while they punish {other}% of yours.'**
  String priorityTacticsFinding(int rate, int chances, int other);

  /// No description provided for @priorityTacticsAdvice.
  ///
  /// In en, this message translates to:
  /// **'Solve tactics puzzles regularly and, after each move by your opponent, ask yourself what it leaves undefended.'**
  String get priorityTacticsAdvice;

  /// No description provided for @priorityBlundersTitle.
  ///
  /// In en, this message translates to:
  /// **'Cut down on blunders'**
  String get priorityBlundersTitle;

  /// No description provided for @priorityBlundersFinding.
  ///
  /// In en, this message translates to:
  /// **'You make {rate} blunders per 100 moves, against {other} for your opponents.'**
  String priorityBlundersFinding(String rate, String other);

  /// No description provided for @priorityBlundersHanging.
  ///
  /// In en, this message translates to:
  /// **'{count} of your {total} blunders leave a piece hanging.'**
  String priorityBlundersHanging(int count, int total);

  /// No description provided for @priorityBlundersFork.
  ///
  /// In en, this message translates to:
  /// **'{count} of your {total} blunders allow a fork.'**
  String priorityBlundersFork(int count, int total);

  /// No description provided for @priorityBlundersBackRank.
  ///
  /// In en, this message translates to:
  /// **'{count} of your {total} blunders allow a back-rank mate.'**
  String priorityBlundersBackRank(int count, int total);

  /// No description provided for @priorityBlundersAdvice.
  ///
  /// In en, this message translates to:
  /// **'Before each move, look for your opponent\'s checks, captures and threats.'**
  String get priorityBlundersAdvice;

  /// No description provided for @priorityBlundersHangingAdvice.
  ///
  /// In en, this message translates to:
  /// **'Before each move, check that all your pieces stay defended, especially the one you are moving.'**
  String get priorityBlundersHangingAdvice;

  /// No description provided for @priorityBlundersForkAdvice.
  ///
  /// In en, this message translates to:
  /// **'Before each move, look for squares where an enemy knight or pawn would attack two of your pieces.'**
  String get priorityBlundersForkAdvice;

  /// No description provided for @priorityBlundersBackRankAdvice.
  ///
  /// In en, this message translates to:
  /// **'Give your king an escape square (by pushing a pawn in front of it) before sending your rooks to attack.'**
  String get priorityBlundersBackRankAdvice;

  /// No description provided for @goalNextTitle.
  ///
  /// In en, this message translates to:
  /// **'Your goal: {target} Elo in {timeClass}'**
  String goalNextTitle(int target, String timeClass);

  /// No description provided for @goalRegainTitle.
  ///
  /// In en, this message translates to:
  /// **'Your goal: get back to {target} Elo in {timeClass}'**
  String goalRegainTitle(int target, String timeClass);

  /// No description provided for @goalRising.
  ///
  /// In en, this message translates to:
  /// **'You are improving: +{points} points in 3 months.'**
  String goalRising(int points);

  /// No description provided for @goalGap.
  ///
  /// In en, this message translates to:
  /// **'You are at {current}: {points, plural, =1{1 point} other{{points} points}} to go, or about {wins, plural, =1{1 more win} other{{wins} more wins}} than losses.'**
  String goalGap(int current, int points, int wins);

  /// No description provided for @goalAccuracy.
  ///
  /// In en, this message translates to:
  /// **'Your average accuracy ({mine}) is already on par with players around {rating} Elo ({theirs}). Keep it up!'**
  String goalAccuracy(String mine, int rating, String theirs);

  /// No description provided for @goalAccuracyNote.
  ///
  /// In en, this message translates to:
  /// **'Your last {games} games, compared with {players} players. A reference point, not a prediction: accuracy also depends on your opponents.'**
  String goalAccuracyNote(int games, int players);

  /// No description provided for @goalKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep up your strength: {axis}'**
  String goalKeep(String axis);

  /// No description provided for @goalBlunders.
  ///
  /// In en, this message translates to:
  /// **'Aim for {target} blunders per 100 moves instead of {current}: before you move, look for what your opponent is threatening.'**
  String goalBlunders(String current, String target);

  /// No description provided for @goalClose.
  ///
  /// In en, this message translates to:
  /// **'You are on the verge of {target} Elo!'**
  String goalClose(int target);

  /// No description provided for @goalHowTitle.
  ///
  /// In en, this message translates to:
  /// **'How to get there'**
  String get goalHowTitle;

  /// No description provided for @goalPuzzles.
  ///
  /// In en, this message translates to:
  /// **'Solve a few tactics puzzles every day, without rushing: it is a good way to become more accurate.'**
  String get goalPuzzles;

  /// No description provided for @goalPuzzlesTheme.
  ///
  /// In en, this message translates to:
  /// **'Focus on {motif, select, hangingPiece{hanging pieces} fork{forks} other{back-rank mates}}, based on your recent blunders.'**
  String goalPuzzlesTheme(String motif);

  /// No description provided for @blundersTitle.
  ///
  /// In en, this message translates to:
  /// **'Your blunders'**
  String get blundersTitle;

  /// No description provided for @blundersScope.
  ///
  /// In en, this message translates to:
  /// **'{timeClass} · last {count} rated games'**
  String blundersScope(String timeClass, int count);

  /// No description provided for @blundersIntro.
  ///
  /// In en, this message translates to:
  /// **'The moves that turned your games around: what they cost you, how your opponent took advantage, and when.'**
  String get blundersIntro;

  /// No description provided for @blundersLoading.
  ///
  /// In en, this message translates to:
  /// **'Analysing your games… {done} of {total}'**
  String blundersLoading(int done, int total);

  /// No description provided for @blundersNone.
  ///
  /// In en, this message translates to:
  /// **'No blunders in {games, plural, one{1 analysed game} other{{games} analysed games}}. Well done!'**
  String blundersNone(int games);

  /// No description provided for @blundersSummary.
  ///
  /// In en, this message translates to:
  /// **'{blunders, plural, one{1 blunder} other{{blunders} blunders}} in {games, plural, one{1 game} other{{games} games}}'**
  String blundersSummary(int blunders, int games);

  /// No description provided for @blundersCostTitle.
  ///
  /// In en, this message translates to:
  /// **'What they cost you'**
  String get blundersCostTitle;

  /// No description provided for @blundersMotifTitle.
  ///
  /// In en, this message translates to:
  /// **'How your opponent took advantage'**
  String get blundersMotifTitle;

  /// No description provided for @blundersWhenTitle.
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get blundersWhenTitle;

  /// No description provided for @blunderCostMateAllowed.
  ///
  /// In en, this message translates to:
  /// **'Allowed checkmate'**
  String get blunderCostMateAllowed;

  /// No description provided for @blunderCostMateMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed checkmate'**
  String get blunderCostMateMissed;

  /// No description provided for @blunderCostStalemate.
  ///
  /// In en, this message translates to:
  /// **'Gave away stalemate'**
  String get blunderCostStalemate;

  /// No description provided for @blunderCostBadTrade.
  ///
  /// In en, this message translates to:
  /// **'Bad trade'**
  String get blunderCostBadTrade;

  /// No description provided for @blunderCostQueen.
  ///
  /// In en, this message translates to:
  /// **'Lost queen'**
  String get blunderCostQueen;

  /// No description provided for @blunderCostRook.
  ///
  /// In en, this message translates to:
  /// **'Lost rook'**
  String get blunderCostRook;

  /// No description provided for @blunderCostMinorPiece.
  ///
  /// In en, this message translates to:
  /// **'Lost piece (knight or bishop)'**
  String get blunderCostMinorPiece;

  /// No description provided for @blunderCostPromotionAllowed.
  ///
  /// In en, this message translates to:
  /// **'Allowed promotion'**
  String get blunderCostPromotionAllowed;

  /// No description provided for @blunderCostPromotionMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed promotion'**
  String get blunderCostPromotionMissed;

  /// No description provided for @blunderCostOther.
  ///
  /// In en, this message translates to:
  /// **'Other (less direct loss)'**
  String get blunderCostOther;

  /// No description provided for @blunderMotifHangingPiece.
  ///
  /// In en, this message translates to:
  /// **'Hanging piece'**
  String get blunderMotifHangingPiece;

  /// No description provided for @blunderMotifFork.
  ///
  /// In en, this message translates to:
  /// **'Fork'**
  String get blunderMotifFork;

  /// No description provided for @blunderMotifBackRankMate.
  ///
  /// In en, this message translates to:
  /// **'Back-rank mate'**
  String get blunderMotifBackRankMate;

  /// No description provided for @blundersNoMotif.
  ///
  /// In en, this message translates to:
  /// **'No simple pattern found (hanging piece, fork, back-rank mate).'**
  String get blundersNoMotif;

  /// No description provided for @blundersTimePressure.
  ///
  /// In en, this message translates to:
  /// **'Short on time (under 10% of the starting time)'**
  String get blundersTimePressure;

  /// No description provided for @blundersThrownWins.
  ///
  /// In en, this message translates to:
  /// **'Winning position thrown away'**
  String get blundersThrownWins;

  /// No description provided for @blundersOfTotal.
  ///
  /// In en, this message translates to:
  /// **'{count} of {total}'**
  String blundersOfTotal(int count, int total);

  /// No description provided for @blundersPhaseOpening.
  ///
  /// In en, this message translates to:
  /// **'Opening'**
  String get blundersPhaseOpening;

  /// No description provided for @blundersPhaseMiddlegame.
  ///
  /// In en, this message translates to:
  /// **'Middlegame'**
  String get blundersPhaseMiddlegame;

  /// No description provided for @blundersPhaseEndgame.
  ///
  /// In en, this message translates to:
  /// **'Endgame'**
  String get blundersPhaseEndgame;

  /// No description provided for @blundersByPhase.
  ///
  /// In en, this message translates to:
  /// **'By game phase'**
  String get blundersByPhase;

  /// No description provided for @blundersExampleHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a row to see an example on the board.'**
  String get blundersExampleHint;

  /// No description provided for @blundersExampleTitle.
  ///
  /// In en, this message translates to:
  /// **'Example: {category}'**
  String blundersExampleTitle(String category);

  /// No description provided for @blundersExampleGame.
  ///
  /// In en, this message translates to:
  /// **'Game on {date} against {opponent}'**
  String blundersExampleGame(String date, String opponent);

  /// No description provided for @blundersExamplePlayed.
  ///
  /// In en, this message translates to:
  /// **'You play {move}'**
  String blundersExamplePlayed(String move);

  /// No description provided for @blundersExampleReply.
  ///
  /// In en, this message translates to:
  /// **'Your opponent replies {move}'**
  String blundersExampleReply(String move);

  /// No description provided for @blundersExampleBest.
  ///
  /// In en, this message translates to:
  /// **'Better: {move}'**
  String blundersExampleBest(String move);

  /// No description provided for @blundersExampleOf.
  ///
  /// In en, this message translates to:
  /// **'Example {index} of {total}'**
  String blundersExampleOf(int index, int total);

  /// No description provided for @blundersBoardLabel.
  ///
  /// In en, this message translates to:
  /// **'Board: your blunder {move} (red arrow), your opponent\'s reply (orange arrow) and the best move (green arrow)'**
  String blundersBoardLabel(String move);

  /// No description provided for @openingImprovementTitle.
  ///
  /// In en, this message translates to:
  /// **'Improve your opening'**
  String get openingImprovementTitle;

  /// No description provided for @openingImprovementScope.
  ///
  /// In en, this message translates to:
  /// **'{timeClass} · last 3 months · rated games'**
  String openingImprovementScope(String timeClass);

  /// No description provided for @openingImprovementIntro.
  ///
  /// In en, this message translates to:
  /// **'In your most played opening with each colour (or the one chosen in the filters), we look for a move you keep repeating that gives away your advantage, and the move to play instead.'**
  String get openingImprovementIntro;

  /// No description provided for @openingImprovementNoGames.
  ///
  /// In en, this message translates to:
  /// **'No rated games over the last 3 months.'**
  String get openingImprovementNoGames;

  /// No description provided for @openingImprovementError.
  ///
  /// In en, this message translates to:
  /// **'The position analysis is unavailable for now. Try again in a minute.'**
  String get openingImprovementError;

  /// No description provided for @openingImprovementPaused.
  ///
  /// In en, this message translates to:
  /// **'Lichess is receiving too many requests from your connection: the analysis will resume by itself in a minute.'**
  String get openingImprovementPaused;

  /// No description provided for @openingImprovementRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Lichess is limiting requests from your connection for now. Try again in a few minutes.'**
  String get openingImprovementRateLimited;

  /// No description provided for @openingImprovementSource.
  ///
  /// In en, this message translates to:
  /// **'Engine evaluations: Lichess cloud database.'**
  String get openingImprovementSource;

  /// No description provided for @openingImprovementSourceWithEngine.
  ///
  /// In en, this message translates to:
  /// **'Engine evaluations: Lichess cloud database, and Stockfish in your browser for the positions it couldn\'t provide.'**
  String get openingImprovementSourceWithEngine;

  /// No description provided for @openingImprovementLoading.
  ///
  /// In en, this message translates to:
  /// **'Analysing your openings… {percent}'**
  String openingImprovementLoading(String percent);

  /// No description provided for @openingImprovementNoColorGames.
  ///
  /// In en, this message translates to:
  /// **'No games with this colour.'**
  String get openingImprovementNoColorGames;

  /// No description provided for @openingImprovementColorHeader.
  ///
  /// In en, this message translates to:
  /// **'{color}: {opening} ({count, plural, one{{count} game} other{{count} games}})'**
  String openingImprovementColorHeader(String color, String opening, num count);

  /// No description provided for @openingImprovementNotEnough.
  ///
  /// In en, this message translates to:
  /// **'Not enough games in this opening to spot a repeated move.'**
  String get openingImprovementNotEnough;

  /// No description provided for @openingImprovementSolid.
  ///
  /// In en, this message translates to:
  /// **'Your opening holds up: no repeated move gives away your advantage.'**
  String get openingImprovementSolid;

  /// No description provided for @sanPieceLetters.
  ///
  /// In en, this message translates to:
  /// **'NBRQK'**
  String get sanPieceLetters;

  /// No description provided for @openingImprovementBoardLabel.
  ///
  /// In en, this message translates to:
  /// **'Board: your move {move} (red arrow), better move {best} (green arrow)'**
  String openingImprovementBoardLabel(String move, String best);

  /// No description provided for @openingImprovementAtStart.
  ///
  /// In en, this message translates to:
  /// **'On your very first move:'**
  String get openingImprovementAtStart;

  /// No description provided for @openingImprovementAfter.
  ///
  /// In en, this message translates to:
  /// **'After {line}:'**
  String openingImprovementAfter(String line);

  /// No description provided for @openingImprovementYouPlay.
  ///
  /// In en, this message translates to:
  /// **'You often play {move}'**
  String openingImprovementYouPlay(String move);

  /// No description provided for @openingImprovementRepeats.
  ///
  /// In en, this message translates to:
  /// **'{count} times, {losses, plural, =0{no losses} one{{losses} loss} other{{losses} losses}}'**
  String openingImprovementRepeats(int count, num losses);

  /// No description provided for @openingImprovementBetter.
  ///
  /// In en, this message translates to:
  /// **'Better: {move}'**
  String openingImprovementBetter(String move);

  /// No description provided for @openingImprovementEval.
  ///
  /// In en, this message translates to:
  /// **'Engine evaluation: {before} before your move, {after} after.'**
  String openingImprovementEval(String before, String after);

  /// No description provided for @openingReplayStart.
  ///
  /// In en, this message translates to:
  /// **'Starting position'**
  String get openingReplayStart;

  /// No description provided for @openingReplayPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous move'**
  String get openingReplayPrevious;

  /// No description provided for @openingReplayNext.
  ///
  /// In en, this message translates to:
  /// **'Next move'**
  String get openingReplayNext;

  /// No description provided for @openingReplayPlay.
  ///
  /// In en, this message translates to:
  /// **'Replay the opening'**
  String get openingReplayPlay;

  /// No description provided for @openingReplayPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get openingReplayPause;

  /// No description provided for @openingReplayMistake.
  ///
  /// In en, this message translates to:
  /// **'Position to improve'**
  String get openingReplayMistake;

  /// Short header of the opponents column in the move quality legend
  ///
  /// In en, this message translates to:
  /// **'Opp.'**
  String get moveQualityOpponentsShort;

  /// Explains the thin outer ring of the move quality chart
  ///
  /// In en, this message translates to:
  /// **'Outer ring: your opponents in the same games'**
  String get moveQualityOpponentsRing;

  /// No description provided for @comparisonLabel.
  ///
  /// In en, this message translates to:
  /// **'Compare with'**
  String get comparisonLabel;

  /// No description provided for @comparisonOpponents.
  ///
  /// In en, this message translates to:
  /// **'Opponents'**
  String get comparisonOpponents;

  /// No description provided for @comparisonLevel.
  ///
  /// In en, this message translates to:
  /// **'Same-level players'**
  String get comparisonLevel;

  /// No description provided for @comparisonSummaryLevel.
  ///
  /// In en, this message translates to:
  /// **'vs same level'**
  String get comparisonSummaryLevel;

  /// No description provided for @profileIntroLevel.
  ///
  /// In en, this message translates to:
  /// **'Your score out of 100 for the accuracy of your moves in each phase and in decisive moments (conversion, defence, tactics, blunders, time), compared with the average of players at your level.'**
  String get profileIntroLevel;

  /// No description provided for @profileLevelUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Players at your level aren\'t available right now: comparing with your opponents.'**
  String get profileLevelUnavailable;

  /// No description provided for @profileAxisScoresLevel.
  ///
  /// In en, this message translates to:
  /// **'You: {player} · Players at your level: {opponents}'**
  String profileAxisScoresLevel(String player, String opponents);

  /// No description provided for @profileBlunderRatesLevel.
  ///
  /// In en, this message translates to:
  /// **'You: {mine} · Players at your level: {theirs}'**
  String profileBlunderRatesLevel(String mine, String theirs);

  /// No description provided for @profileAxisCasesLevel.
  ///
  /// In en, this message translates to:
  /// **'Based on {player} situations for you and {opponents} for players at your level'**
  String profileAxisCasesLevel(int player, int opponents);

  /// No description provided for @moveQualityLevelSoon.
  ///
  /// In en, this message translates to:
  /// **'Players at your level aren\'t available right now: comparing with your opponents.'**
  String get moveQualityLevelSoon;

  /// No description provided for @comparisonNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get comparisonNone;

  /// No description provided for @comparisonSummaryNone.
  ///
  /// In en, this message translates to:
  /// **'no comparison'**
  String get comparisonSummaryNone;

  /// No description provided for @comparisonHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the selected choice to show only you.'**
  String get comparisonHint;

  /// No description provided for @profileIntroAlone.
  ///
  /// In en, this message translates to:
  /// **'Your score out of 100 for the accuracy of your moves in each phase and in decisive moments (conversion, defence, tactics, blunders, time).'**
  String get profileIntroAlone;

  /// No description provided for @profileAxisScoreAlone.
  ///
  /// In en, this message translates to:
  /// **'You: {player}'**
  String profileAxisScoreAlone(String player);

  /// No description provided for @profileBlunderRateAlone.
  ///
  /// In en, this message translates to:
  /// **'You: {mine}'**
  String profileBlunderRateAlone(String mine);

  /// No description provided for @profileAxisCasesAlone.
  ///
  /// In en, this message translates to:
  /// **'Based on {player} situations'**
  String profileAxisCasesAlone(int player);

  /// No description provided for @moveQualityLevelShort.
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get moveQualityLevelShort;

  /// No description provided for @moveQualityLevelRing.
  ///
  /// In en, this message translates to:
  /// **'Outer ring: players at your level (average)'**
  String get moveQualityLevelRing;

  /// No description provided for @moveQualityLevelNoTimeClass.
  ///
  /// In en, this message translates to:
  /// **'Pick a time control to compare with players at your level: comparing with your opponents meanwhile.'**
  String get moveQualityLevelNoTimeClass;

  /// No description provided for @moveQualityLevelBase.
  ///
  /// In en, this message translates to:
  /// **'Players at your level: {players} players whose median {timeClass} rating over 3 months is between {min} and {max}, over {games} games.'**
  String moveQualityLevelBase(
      int players, int games, int min, int max, String timeClass);

  /// No description provided for @moveQualityLevelTooFew.
  ///
  /// In en, this message translates to:
  /// **'Players at your level ({min}–{max} in {timeClass}): {players, plural, =0{no players} =1{only 1 player} other{only {players} players}} with this data so far, {needed} are needed. Comparing with your opponents meanwhile.'**
  String moveQualityLevelTooFew(
      int players, int needed, int min, int max, String timeClass);

  /// No description provided for @qualityTrendTitle.
  ///
  /// In en, this message translates to:
  /// **'How your play is evolving'**
  String get qualityTrendTitle;

  /// No description provided for @qualityTrendIntro.
  ///
  /// In en, this message translates to:
  /// **'Your accuracy and your opponents\' over the last {weeks} weeks, for the selected filters. Games already analysed are reused; {perWeek} a week are enough to see a trend.'**
  String qualityTrendIntro(int weeks, int perWeek);

  /// No description provided for @qualityTrendMainTimeClass.
  ///
  /// In en, this message translates to:
  /// **'One time control at a time, since accuracy doesn\'t compare across them: here your most played one ({timeClass}). For another one, pick it in the \"Time control\" filter.'**
  String qualityTrendMainTimeClass(String timeClass);

  /// No description provided for @qualityTrendNoGames.
  ///
  /// In en, this message translates to:
  /// **'No games for these filters.'**
  String get qualityTrendNoGames;

  /// No description provided for @qualityTrendLoading.
  ///
  /// In en, this message translates to:
  /// **'Reading games already analysed…'**
  String get qualityTrendLoading;

  /// No description provided for @qualityTrendYourAccuracy.
  ///
  /// In en, this message translates to:
  /// **'Your accuracy'**
  String get qualityTrendYourAccuracy;

  /// No description provided for @qualityTrendOpponentAccuracy.
  ///
  /// In en, this message translates to:
  /// **'Your opponents\' accuracy'**
  String get qualityTrendOpponentAccuracy;

  /// No description provided for @qualityTrendOpponentRating.
  ///
  /// In en, this message translates to:
  /// **'Their average rating'**
  String get qualityTrendOpponentRating;

  /// No description provided for @qualityTrendStable.
  ///
  /// In en, this message translates to:
  /// **'stable'**
  String get qualityTrendStable;

  /// No description provided for @qualityTrendNoTrend.
  ///
  /// In en, this message translates to:
  /// **'not enough weeks'**
  String get qualityTrendNoTrend;

  /// No description provided for @qualityTrendYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get qualityTrendYou;

  /// No description provided for @qualityTrendOpponents.
  ///
  /// In en, this message translates to:
  /// **'Opponents'**
  String get qualityTrendOpponents;

  /// No description provided for @qualityTrendFewGames.
  ///
  /// In en, this message translates to:
  /// **'Fewer than {count} games'**
  String qualityTrendFewGames(int count);

  /// No description provided for @qualityTrendRatingTitle.
  ///
  /// In en, this message translates to:
  /// **'Your opponents\' average rating'**
  String get qualityTrendRatingTitle;

  /// No description provided for @qualityTrendWeek.
  ///
  /// In en, this message translates to:
  /// **'Week of {date} · {games, plural, =1{1 game} other{{games} games}}'**
  String qualityTrendWeek(String date, int games);

  /// No description provided for @qualityTrendGames.
  ///
  /// In en, this message translates to:
  /// **'{analysed, plural, =1{1 game analysed} other{{analysed} games analysed}} over the period, {reused} of them analysed before.'**
  String qualityTrendGames(int analysed, int reused);

  /// No description provided for @qualityTrendAnalyse.
  ///
  /// In en, this message translates to:
  /// **'Analyse {count, plural, =1{1 game} other{{count} games}} to fill the weeks'**
  String qualityTrendAnalyse(int count);

  /// No description provided for @qualityTrendPlayerDown.
  ///
  /// In en, this message translates to:
  /// **'Your play has slipped since the start of the period.'**
  String get qualityTrendPlayerDown;

  /// No description provided for @qualityTrendPlayerStable.
  ///
  /// In en, this message translates to:
  /// **'Your play doesn\'t change clearly over the period.'**
  String get qualityTrendPlayerStable;

  /// No description provided for @qualityTrendPlayerUp.
  ///
  /// In en, this message translates to:
  /// **'You play better than at the start of the period.'**
  String get qualityTrendPlayerUp;

  /// No description provided for @qualityTrendOpponentsUpRatingUp.
  ///
  /// In en, this message translates to:
  /// **'Your opponents play better, but their rating rose too: nothing unusual.'**
  String get qualityTrendOpponentsUpRatingUp;

  /// No description provided for @qualityTrendOpponentsUpRatingStable.
  ///
  /// In en, this message translates to:
  /// **'Your opponents play better at the same rating: they\'re stronger than before.'**
  String get qualityTrendOpponentsUpRatingStable;

  /// No description provided for @qualityTrendOpponentsUpRatingDown.
  ///
  /// In en, this message translates to:
  /// **'Your opponents have a lower rating but play better: at the same rating, they\'re much stronger.'**
  String get qualityTrendOpponentsUpRatingDown;

  /// No description provided for @qualityTrendOpponentsStableRatingUp.
  ///
  /// In en, this message translates to:
  /// **'Your opponents have a higher rating but don\'t play better: at the same rating, they\'re a bit weaker.'**
  String get qualityTrendOpponentsStableRatingUp;

  /// No description provided for @qualityTrendOpponentsStableRatingStable.
  ///
  /// In en, this message translates to:
  /// **'Your opponents play as they did at the start of the period, at the same rating.'**
  String get qualityTrendOpponentsStableRatingStable;

  /// No description provided for @qualityTrendOpponentsStableRatingDown.
  ///
  /// In en, this message translates to:
  /// **'Your opponents have a lower rating but play just as well: at the same rating, they\'re stronger than before.'**
  String get qualityTrendOpponentsStableRatingDown;

  /// No description provided for @qualityTrendOpponentsDownRatingUp.
  ///
  /// In en, this message translates to:
  /// **'Your opponents have a higher rating but play worse: at the same rating, they\'re much weaker.'**
  String get qualityTrendOpponentsDownRatingUp;

  /// No description provided for @qualityTrendOpponentsDownRatingStable.
  ///
  /// In en, this message translates to:
  /// **'Your opponents play worse at the same rating: they\'re weaker than before.'**
  String get qualityTrendOpponentsDownRatingStable;

  /// No description provided for @qualityTrendOpponentsDownRatingDown.
  ///
  /// In en, this message translates to:
  /// **'Your opponents play worse, but their rating dropped too: nothing unusual.'**
  String get qualityTrendOpponentsDownRatingDown;

  /// No description provided for @qualityTrendVerdictUnknown.
  ///
  /// In en, this message translates to:
  /// **'Games analysed over at least {weeks} weeks are needed to see a trend.'**
  String qualityTrendVerdictUnknown(int weeks);

  /// No description provided for @moveQualityTitle.
  ///
  /// In en, this message translates to:
  /// **'Move quality'**
  String get moveQualityTitle;

  /// No description provided for @moveQualityIntro.
  ///
  /// In en, this message translates to:
  /// **'Your latest games matching the filters, analysed {count} at a time by the Stockfish engine right in your browser.'**
  String moveQualityIntro(int count);

  /// No description provided for @moveQualityProgress.
  ///
  /// In en, this message translates to:
  /// **'Analysing game {current} of {total}… {percent}'**
  String moveQualityProgress(int current, int total, String percent);

  /// No description provided for @moveQualityNoGames.
  ///
  /// In en, this message translates to:
  /// **'No games for these filters.'**
  String get moveQualityNoGames;

  /// No description provided for @moveQualityError.
  ///
  /// In en, this message translates to:
  /// **'The analysis was interrupted.'**
  String get moveQualityError;

  /// No description provided for @moveQualityMoves.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{move} other{moves}}'**
  String moveQualityMoves(int count);

  /// No description provided for @moveQualityGames.
  ///
  /// In en, this message translates to:
  /// **'{analysed} of {total, plural, one{{total} game} other{{total} games}} analysed'**
  String moveQualityGames(int analysed, int total);

  /// No description provided for @moveQualitySource.
  ///
  /// In en, this message translates to:
  /// **'Engine: Stockfish 19 lite (GPL v3 licence), plus the Lichess opening database.'**
  String get moveQualitySource;

  /// No description provided for @moveQualityTheory.
  ///
  /// In en, this message translates to:
  /// **'Theory'**
  String get moveQualityTheory;

  /// No description provided for @moveQualityGenius.
  ///
  /// In en, this message translates to:
  /// **'Genius'**
  String get moveQualityGenius;

  /// No description provided for @moveQualityGreat.
  ///
  /// In en, this message translates to:
  /// **'Great'**
  String get moveQualityGreat;

  /// No description provided for @moveQualityOnlyMove.
  ///
  /// In en, this message translates to:
  /// **'Only move'**
  String get moveQualityOnlyMove;

  /// No description provided for @moveQualityPerfect.
  ///
  /// In en, this message translates to:
  /// **'Perfect'**
  String get moveQualityPerfect;

  /// No description provided for @moveQualityVeryGood.
  ///
  /// In en, this message translates to:
  /// **'Very good'**
  String get moveQualityVeryGood;

  /// No description provided for @moveQualityDecent.
  ///
  /// In en, this message translates to:
  /// **'Decent'**
  String get moveQualityDecent;

  /// No description provided for @moveQualityImprecise.
  ///
  /// In en, this message translates to:
  /// **'Imprecise'**
  String get moveQualityImprecise;

  /// No description provided for @moveQualityMistake.
  ///
  /// In en, this message translates to:
  /// **'Mistake'**
  String get moveQualityMistake;

  /// No description provided for @moveQualityMiss.
  ///
  /// In en, this message translates to:
  /// **'Miss'**
  String get moveQualityMiss;

  /// No description provided for @moveQualityBlunder.
  ///
  /// In en, this message translates to:
  /// **'Blunder'**
  String get moveQualityBlunder;

  /// No description provided for @moveQualityViewSimple.
  ///
  /// In en, this message translates to:
  /// **'Simple'**
  String get moveQualityViewSimple;

  /// No description provided for @moveQualityViewDetailed.
  ///
  /// In en, this message translates to:
  /// **'Detailed'**
  String get moveQualityViewDetailed;

  /// No description provided for @moveQualityGroupGood.
  ///
  /// In en, this message translates to:
  /// **'Good moves'**
  String get moveQualityGroupGood;

  /// No description provided for @moveQualityGroupBad.
  ///
  /// In en, this message translates to:
  /// **'Inaccuracies and mistakes'**
  String get moveQualityGroupBad;

  /// No description provided for @moveQualityGroupBlunder.
  ///
  /// In en, this message translates to:
  /// **'Blunders'**
  String get moveQualityGroupBlunder;

  /// No description provided for @moveQualityBlundersPerGame.
  ///
  /// In en, this message translates to:
  /// **'{blunders, plural, one{1 blunder} other{{blunders} blunders}} in {games, plural, one{1 game} other{{games} games}}: {perGame} per game'**
  String moveQualityBlundersPerGame(int blunders, int games, String perGame);

  /// No description provided for @moveQualityNoBlunders.
  ///
  /// In en, this message translates to:
  /// **'No blunders in {games, plural, one{1 game} other{{games} games}}'**
  String moveQualityNoBlunders(int games);

  /// No description provided for @moveQualityMore.
  ///
  /// In en, this message translates to:
  /// **'Analyse {count, plural, one{1 more game} other{{count} more games}}'**
  String moveQualityMore(int count);

  /// No description provided for @moveQualityStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get moveQualityStop;

  /// No description provided for @moveQualityResume.
  ///
  /// In en, this message translates to:
  /// **'Resume the analysis'**
  String get moveQualityResume;

  /// No description provided for @comparisonPlayer.
  ///
  /// In en, this message translates to:
  /// **'Another player'**
  String get comparisonPlayer;

  /// No description provided for @comparisonPlayerField.
  ///
  /// In en, this message translates to:
  /// **'Chess.com username'**
  String get comparisonPlayerField;

  /// No description provided for @comparisonPlayerSearch.
  ///
  /// In en, this message translates to:
  /// **'Find this player'**
  String get comparisonPlayerSearch;

  /// No description provided for @comparisonPlayerChange.
  ///
  /// In en, this message translates to:
  /// **'Change player'**
  String get comparisonPlayerChange;

  /// No description provided for @comparisonPlayerFound.
  ///
  /// In en, this message translates to:
  /// **'{games, plural, =1{1 recent game} other{{games} recent games}}'**
  String comparisonPlayerFound(int games);

  /// No description provided for @comparisonPlayerNotFound.
  ///
  /// In en, this message translates to:
  /// **'No player called \"{name}\" on chess.com.'**
  String comparisonPlayerNotFound(String name);

  /// No description provided for @comparisonPlayerNoGames.
  ///
  /// In en, this message translates to:
  /// **'{name} hasn\'t played any games in recent months.'**
  String comparisonPlayerNoGames(String name);

  /// No description provided for @comparisonPlayerSame.
  ///
  /// In en, this message translates to:
  /// **'That\'s the player already shown: pick another one.'**
  String get comparisonPlayerSame;

  /// No description provided for @comparisonPlayerUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Chess.com isn\'t responding right now. Try again in a moment.'**
  String get comparisonPlayerUnavailable;

  /// No description provided for @comparisonSummaryPlayer.
  ///
  /// In en, this message translates to:
  /// **'vs {name}'**
  String comparisonSummaryPlayer(String name);

  /// No description provided for @comparedPlayerMissing.
  ///
  /// In en, this message translates to:
  /// **'Find a player under \"Compare with\": comparing with your opponents meanwhile.'**
  String get comparedPlayerMissing;

  /// No description provided for @comparedPlayerNoTimeClass.
  ///
  /// In en, this message translates to:
  /// **'Pick a time control to compare with {name}: comparing with your opponents meanwhile.'**
  String comparedPlayerNoTimeClass(String name);

  /// No description provided for @comparedPlayerNoGames.
  ///
  /// In en, this message translates to:
  /// **'{name} has no {timeClass} games for these filters: comparing with your opponents.'**
  String comparedPlayerNoGames(String name, String timeClass);

  /// No description provided for @comparedPlayerBase.
  ///
  /// In en, this message translates to:
  /// **'{name}: rated {rating} in {timeClass} (you: {mine}), medians over 3 months. {games, plural, =1{1 game analysed} other{{games} games analysed}}, all openings.'**
  String comparedPlayerBase(
      String name, String rating, String mine, String timeClass, int games);

  /// No description provided for @comparedPlayerLoading.
  ///
  /// In en, this message translates to:
  /// **'Analysing {name}\'s games… {done} of {total}'**
  String comparedPlayerLoading(String name, int done, int total);

  /// No description provided for @comparedPlayerWaiting.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s games will be analysed after yours.'**
  String comparedPlayerWaiting(String name);

  /// No description provided for @comparedPlayerUnreadable.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s games couldn\'t be analysed: comparing with your opponents.'**
  String comparedPlayerUnreadable(String name);

  /// No description provided for @comparedPlayerRing.
  ///
  /// In en, this message translates to:
  /// **'Outer ring: {name}'**
  String comparedPlayerRing(String name);

  /// No description provided for @comparedPlayerValues.
  ///
  /// In en, this message translates to:
  /// **'You: {mine} · {name}: {theirs}'**
  String comparedPlayerValues(String mine, String name, String theirs);

  /// No description provided for @comparedPlayerCases.
  ///
  /// In en, this message translates to:
  /// **'Based on {mine} situations for you and {theirs} for {name}'**
  String comparedPlayerCases(int mine, int theirs, String name);

  /// No description provided for @comparedPlayerHow.
  ///
  /// In en, this message translates to:
  /// **'{name}: the same calculation on at most their {games} most recent rated games in the same time control, over 3 months, all openings. You don\'t face the same opponents: keep both ratings in mind.'**
  String comparedPlayerHow(String name, int games);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
