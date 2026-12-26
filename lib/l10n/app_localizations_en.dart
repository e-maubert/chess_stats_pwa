// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Chess Stats';

  @override
  String get appLogo => 'Chess Stats logo';

  @override
  String statsTitle(String username) {
    return 'Chess Stats: $username';
  }

  @override
  String get enterUsername => 'Enter your Chess.com username';

  @override
  String get search => 'Search';

  @override
  String get searchHint => 'e.g. Hikaru';

  @override
  String removeRecentPlayer(String username) {
    return 'Remove $username from the list';
  }

  @override
  String get refresh => 'Refresh';

  @override
  String get retry => 'Retry';

  @override
  String get periodOneMonth => '1 month';

  @override
  String get periodThreeMonths => '3 months';

  @override
  String periodRange(String start, String end) {
    return 'from $start to $end';
  }

  @override
  String get switchToDarkMode => 'Switch to dark mode';

  @override
  String get switchToLightMode => 'Switch to light mode';

  @override
  String get errorFetchingStats => 'Error fetching statistics';

  @override
  String get playedOpenings => 'Played openings';

  @override
  String get gamesPlayed => 'Games Played';

  @override
  String get wins => 'Wins';

  @override
  String get losses => 'Losses';

  @override
  String get draws => 'Draws';

  @override
  String get colorStats => 'Win statistics';

  @override
  String colorStatsComparedRatings(
      String name, String theirs, String mine, String timeClass) {
    return 'Rating in $timeClass: $theirs for $name, $mine for you (3-month medians).';
  }

  @override
  String colorStatsNamed(String name, String rates) {
    return '$name: $rates';
  }

  @override
  String colorStatsComparedHow(String name) {
    return 'Same filters for $name, opening included. You do not face the same opponents: the win rate does not tell who is stronger.';
  }

  @override
  String get withWhite => 'With White';

  @override
  String get withBlack => 'With Black';

  @override
  String get countryStats => 'Statistics by Country';

  @override
  String played(int count) {
    return 'Games Played: $count';
  }

  @override
  String get countryRankColumn => '#';

  @override
  String get countryColumn => 'Country';

  @override
  String get opponentsColumn => 'Opponents';

  @override
  String get timeClassLabel => 'Time control';

  @override
  String get timeClassAll => 'All';

  @override
  String get timeClassBullet => 'Bullet';

  @override
  String get timeClassBlitz => 'Blitz';

  @override
  String get timeClassRapid => 'Rapid';

  @override
  String get noCountryData => 'No games for this time control';

  @override
  String get countryStatsLoading => 'Looking up your opponents\' countries…';

  @override
  String get openingColumn => 'Opening';

  @override
  String get ratingEvolution => 'Rating progress';

  @override
  String get ratingCurrent => 'Current rating';

  @override
  String get ratingSincePeriodStart => 'since the start of the period';

  @override
  String get noRatingData => 'No rated games for this time control';

  @override
  String countryResultRates(String win, String draw, String loss) {
    return 'W $win · D $draw · L $loss';
  }

  @override
  String get noLossData => 'No losses for this time control';

  @override
  String lossCauseValue(int count, String percent) {
    return '$count ($percent)';
  }

  @override
  String get timeManagement => 'Time management in losses';

  @override
  String get timeGapAverage =>
      'When you lose, this is your average clock gap with the opponent at the end of the game:';

  @override
  String get timeTimeout => 'Lost on time';

  @override
  String get timeBehind => 'Behind on the clock';

  @override
  String get timeBalanced => 'Even on the clock';

  @override
  String get timeAhead => 'Ahead on the clock';

  @override
  String get timeThresholdNote =>
      'Significant gap: more than 10% of the initial time';

  @override
  String get drawStats => 'Draws';

  @override
  String get noDrawData => 'No draws with these filters';

  @override
  String drawTotal(int draws, int games, String percent) {
    String _temp0 = intl.Intl.pluralLogic(
      draws,
      locale: localeName,
      other: '$draws draws',
      one: '1 draw',
    );
    String _temp1 = intl.Intl.pluralLogic(
      games,
      locale: localeName,
      other: '$games games',
      one: '1 game',
    );
    return '$_temp0 out of $_temp1 ($percent)';
  }

  @override
  String get drawRepetition => 'Repetition';

  @override
  String get drawAgreement => 'Mutual agreement';

  @override
  String get drawStalemate => 'Stalemate';

  @override
  String get drawPlayerOutOfTime =>
      'Out of time, but the opponent could no longer checkmate';

  @override
  String get drawOpponentOutOfTime =>
      'Opponent out of time, but no material left to checkmate them';

  @override
  String get drawWinMissed => 'Wins missed';

  @override
  String get drawDefeatAvoided => 'Losses avoided';

  @override
  String get drawBalanced => 'Balanced draws';

  @override
  String get drawCausesTitle => 'Reasons';

  @override
  String get drawBalanceTitle => 'Good or bad news';

  @override
  String get drawBalanceNote =>
      'Based on the position at the end of the game: winning from 75% winning chances, losing at 25% or less.';

  @override
  String drawBalancePending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count draws left to assess…',
      one: '1 draw left to assess…',
    );
    return '$_temp0';
  }

  @override
  String drawBalanceUnknown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count draws could not be assessed',
      one: '1 draw could not be assessed',
    );
    return '$_temp0';
  }

  @override
  String get drawInsufficientMaterial => 'Insufficient material on both sides';

  @override
  String get drawFiftyMoves => '50-move rule';

  @override
  String get drawOther => 'Other reason';

  @override
  String get countryUnknown => 'Unknown country';

  @override
  String countryName(String code) {
    String _temp0 = intl.Intl.selectLogic(
      code,
      {
        'AD': 'Andorra',
        'AE': 'United Arab Emirates',
        'AF': 'Afghanistan',
        'AG': 'Antigua and Barbuda',
        'AI': 'Anguilla',
        'AL': 'Albania',
        'AM': 'Armenia',
        'AO': 'Angola',
        'AQ': 'Antarctica',
        'AR': 'Argentina',
        'AS': 'American Samoa',
        'AT': 'Austria',
        'AU': 'Australia',
        'AW': 'Aruba',
        'AX': 'Åland Islands',
        'AZ': 'Azerbaijan',
        'BA': 'Bosnia and Herzegovina',
        'BB': 'Barbados',
        'BD': 'Bangladesh',
        'BE': 'Belgium',
        'BF': 'Burkina Faso',
        'BG': 'Bulgaria',
        'BH': 'Bahrain',
        'BI': 'Burundi',
        'BJ': 'Benin',
        'BL': 'Saint Barthélemy',
        'BM': 'Bermuda',
        'BN': 'Brunei',
        'BO': 'Bolivia',
        'BQ': 'Caribbean Netherlands',
        'BR': 'Brazil',
        'BS': 'Bahamas',
        'BT': 'Bhutan',
        'BV': 'Bouvet Island',
        'BW': 'Botswana',
        'BY': 'Belarus',
        'BZ': 'Belize',
        'CA': 'Canada',
        'CC': 'Cocos (Keeling) Islands',
        'CD': 'DR Congo',
        'CF': 'Central African Republic',
        'CG': 'Congo',
        'CH': 'Switzerland',
        'CI': 'Côte d\'Ivoire',
        'CK': 'Cook Islands',
        'CL': 'Chile',
        'CM': 'Cameroon',
        'CN': 'China',
        'CO': 'Colombia',
        'CR': 'Costa Rica',
        'CU': 'Cuba',
        'CV': 'Cape Verde',
        'CW': 'Curaçao',
        'CX': 'Christmas Island',
        'CY': 'Cyprus',
        'CZ': 'Czechia',
        'DE': 'Germany',
        'DJ': 'Djibouti',
        'DK': 'Denmark',
        'DM': 'Dominica',
        'DO': 'Dominican Republic',
        'DZ': 'Algeria',
        'EC': 'Ecuador',
        'EE': 'Estonia',
        'EG': 'Egypt',
        'EH': 'Western Sahara',
        'ER': 'Eritrea',
        'ES': 'Spain',
        'ET': 'Ethiopia',
        'FI': 'Finland',
        'FJ': 'Fiji',
        'FK': 'Falkland Islands',
        'FM': 'Micronesia',
        'FO': 'Faroe Islands',
        'FR': 'France',
        'GA': 'Gabon',
        'GB': 'United Kingdom',
        'GD': 'Grenada',
        'GE': 'Georgia',
        'GF': 'French Guiana',
        'GG': 'Guernsey',
        'GH': 'Ghana',
        'GI': 'Gibraltar',
        'GL': 'Greenland',
        'GM': 'Gambia',
        'GN': 'Guinea',
        'GP': 'Guadeloupe',
        'GQ': 'Equatorial Guinea',
        'GR': 'Greece',
        'GS': 'South Georgia and the South Sandwich Islands',
        'GT': 'Guatemala',
        'GU': 'Guam',
        'GW': 'Guinea-Bissau',
        'GY': 'Guyana',
        'HK': 'Hong Kong',
        'HM': 'Heard Island and McDonald Islands',
        'HN': 'Honduras',
        'HR': 'Croatia',
        'HT': 'Haiti',
        'HU': 'Hungary',
        'ID': 'Indonesia',
        'IE': 'Ireland',
        'IL': 'Israel',
        'IM': 'Isle of Man',
        'IN': 'India',
        'IO': 'British Indian Ocean Territory',
        'IQ': 'Iraq',
        'IR': 'Iran',
        'IS': 'Iceland',
        'IT': 'Italy',
        'JE': 'Jersey',
        'JM': 'Jamaica',
        'JO': 'Jordan',
        'JP': 'Japan',
        'KE': 'Kenya',
        'KG': 'Kyrgyzstan',
        'KH': 'Cambodia',
        'KI': 'Kiribati',
        'KM': 'Comoros',
        'KN': 'Saint Kitts and Nevis',
        'KP': 'North Korea',
        'KR': 'South Korea',
        'KW': 'Kuwait',
        'KY': 'Cayman Islands',
        'KZ': 'Kazakhstan',
        'LA': 'Laos',
        'LB': 'Lebanon',
        'LC': 'Saint Lucia',
        'LI': 'Liechtenstein',
        'LK': 'Sri Lanka',
        'LR': 'Liberia',
        'LS': 'Lesotho',
        'LT': 'Lithuania',
        'LU': 'Luxembourg',
        'LV': 'Latvia',
        'LY': 'Libya',
        'MA': 'Morocco',
        'MC': 'Monaco',
        'MD': 'Moldova',
        'ME': 'Montenegro',
        'MF': 'Saint Martin',
        'MG': 'Madagascar',
        'MH': 'Marshall Islands',
        'MK': 'North Macedonia',
        'ML': 'Mali',
        'MM': 'Myanmar',
        'MN': 'Mongolia',
        'MO': 'Macao',
        'MP': 'Northern Mariana Islands',
        'MQ': 'Martinique',
        'MR': 'Mauritania',
        'MS': 'Montserrat',
        'MT': 'Malta',
        'MU': 'Mauritius',
        'MV': 'Maldives',
        'MW': 'Malawi',
        'MX': 'Mexico',
        'MY': 'Malaysia',
        'MZ': 'Mozambique',
        'NA': 'Namibia',
        'NC': 'New Caledonia',
        'NE': 'Niger',
        'NF': 'Norfolk Island',
        'NG': 'Nigeria',
        'NI': 'Nicaragua',
        'NL': 'Netherlands',
        'NO': 'Norway',
        'NP': 'Nepal',
        'NR': 'Nauru',
        'NU': 'Niue',
        'NZ': 'New Zealand',
        'OM': 'Oman',
        'PA': 'Panama',
        'PE': 'Peru',
        'PF': 'French Polynesia',
        'PG': 'Papua New Guinea',
        'PH': 'Philippines',
        'PK': 'Pakistan',
        'PL': 'Poland',
        'PM': 'Saint Pierre and Miquelon',
        'PN': 'Pitcairn Islands',
        'PR': 'Puerto Rico',
        'PS': 'Palestine',
        'PT': 'Portugal',
        'PW': 'Palau',
        'PY': 'Paraguay',
        'QA': 'Qatar',
        'RE': 'Réunion',
        'RO': 'Romania',
        'RS': 'Serbia',
        'RU': 'Russia',
        'RW': 'Rwanda',
        'SA': 'Saudi Arabia',
        'SB': 'Solomon Islands',
        'SC': 'Seychelles',
        'SD': 'Sudan',
        'SE': 'Sweden',
        'SG': 'Singapore',
        'SH': 'Saint Helena',
        'SI': 'Slovenia',
        'SJ': 'Svalbard and Jan Mayen',
        'SK': 'Slovakia',
        'SL': 'Sierra Leone',
        'SM': 'San Marino',
        'SN': 'Senegal',
        'SO': 'Somalia',
        'SR': 'Suriname',
        'SS': 'South Sudan',
        'ST': 'São Tomé and Príncipe',
        'SV': 'El Salvador',
        'SX': 'Sint Maarten',
        'SY': 'Syria',
        'SZ': 'Eswatini',
        'TC': 'Turks and Caicos Islands',
        'TD': 'Chad',
        'TF': 'French Southern Territories',
        'TG': 'Togo',
        'TH': 'Thailand',
        'TJ': 'Tajikistan',
        'TK': 'Tokelau',
        'TL': 'Timor-Leste',
        'TM': 'Turkmenistan',
        'TN': 'Tunisia',
        'TO': 'Tonga',
        'TR': 'Turkey',
        'TT': 'Trinidad and Tobago',
        'TV': 'Tuvalu',
        'TW': 'Taiwan',
        'TZ': 'Tanzania',
        'UA': 'Ukraine',
        'UG': 'Uganda',
        'UM': 'U.S. Outlying Islands',
        'US': 'United States',
        'UY': 'Uruguay',
        'UZ': 'Uzbekistan',
        'VA': 'Vatican City',
        'VC': 'Saint Vincent and the Grenadines',
        'VE': 'Venezuela',
        'VG': 'British Virgin Islands',
        'VI': 'U.S. Virgin Islands',
        'VN': 'Vietnam',
        'VU': 'Vanuatu',
        'WF': 'Wallis and Futuna',
        'WS': 'Samoa',
        'YE': 'Yemen',
        'YT': 'Mayotte',
        'ZA': 'South Africa',
        'ZM': 'Zambia',
        'ZW': 'Zimbabwe',
        'EU': 'European Union',
        'XA': 'Canary Islands',
        'XB': 'Basque Country',
        'XC': 'Catalonia',
        'XE': 'England',
        'XG': 'Galicia',
        'XK': 'Kosovo',
        'XP': 'Palestine',
        'XS': 'Scotland',
        'XW': 'Wales',
        'XX': 'International',
        'other': '$code',
      },
    );
    return '$_temp0';
  }

  @override
  String get countryMapHint =>
      'Tap a country to see how many games you played against it. Pinch or use the buttons to zoom.';

  @override
  String countryMapGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count games',
      one: '1 game',
      zero: '0 games',
    );
    return '$_temp0';
  }

  @override
  String get countryMapLegend => 'Games played';

  @override
  String get countryMapZoomIn => 'Zoom in';

  @override
  String get countryMapZoomOut => 'Zoom out';

  @override
  String get countryMapReset => 'Reset view';

  @override
  String countryMapNotShown(String countries) {
    return 'Not shown on the map: $countries';
  }

  @override
  String countryMapNotShownItem(String country, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count games',
      one: '1 game',
      zero: '0 games',
    );
    return '$country ($_temp0)';
  }

  @override
  String countryMapTopRank(String rank) {
    String _temp0 = intl.Intl.selectLogic(
      rank,
      {
        '1': 'Most played country',
        '2': '2nd most played country',
        '3': '3rd most played country',
        'other': 'No. $rank most played country',
      },
    );
    return '$_temp0';
  }

  @override
  String get countryMapModeGames => 'Games played';

  @override
  String get countryMapModePerformance => 'Performance';

  @override
  String get countryMapPerformanceHint =>
      'Tap a country to see your performance against it. Pinch or use the buttons to zoom.';

  @override
  String get countryMapPerformanceLegend => 'Performance';

  @override
  String countryMapPercent(int percent) {
    return '$percent%';
  }

  @override
  String countryMapPerformanceTitle(String country, int percent) {
    return '$country · $percent%';
  }

  @override
  String countryMapPerformanceDetail(
      int games, int wins, int draws, int losses) {
    String _temp0 = intl.Intl.pluralLogic(
      games,
      locale: localeName,
      other: '$games games',
      one: '1 game',
    );
    return '$_temp0 · W $wins · D $draws · L $losses';
  }

  @override
  String countryMapNotEnoughDetail(int games) {
    String _temp0 = intl.Intl.pluralLogic(
      games,
      locale: localeName,
      other: '$games games',
      one: '1 game',
      zero: '0 games',
    );
    return '$_temp0 · not enough to rate';
  }

  @override
  String countryMapGroup(String countries) {
    return '$countries: tap to zoom in';
  }

  @override
  String countryMapNotEnoughLegend(int minGames) {
    return 'Fewer than $minGames games: not enough to rate';
  }

  @override
  String countryMapNoneJudged(int minGames) {
    return 'No country has enough games yet to rate the performance ($minGames minimum).';
  }

  @override
  String get countryMapStrengths => 'Strengths: ';

  @override
  String get countryMapWeaknesses => 'Weaknesses: ';

  @override
  String get countryMapNoStrength => 'none in this period';

  @override
  String get countryMapNoWeakness => 'none in this period';

  @override
  String countryMapSummaryItem(String country, int percent) {
    return '$country $percent%';
  }

  @override
  String countryMapStrengthRank(String rank) {
    String _temp0 = intl.Intl.selectLogic(
      rank,
      {
        '1': 'Best performance',
        '2': '2nd best performance',
        '3': '3rd best performance',
        'other': 'No. $rank best performance',
      },
    );
    return '$_temp0';
  }

  @override
  String countryMapWeaknessRank(String rank) {
    String _temp0 = intl.Intl.selectLogic(
      rank,
      {
        '1': 'Weakest performance',
        '2': '2nd weakest performance',
        '3': '3rd weakest performance',
        'other': 'No. $rank weakest performance',
      },
    );
    return '$_temp0';
  }

  @override
  String paginationRange(int first, int last, int total) {
    return '$first–$last of $total';
  }

  @override
  String get previousPage => 'Previous page';

  @override
  String get nextPage => 'Next page';

  @override
  String appVersion(String version) {
    return 'Version $version';
  }

  @override
  String get whatsNew => 'What\'s new';

  @override
  String get close => 'Close';

  @override
  String changelogVersionTitle(String version, String date) {
    return 'Version $version – $date';
  }

  @override
  String get changelogV180 =>
      'Filters grouped in a menu, each with its own title\nSummary of your chosen filters always visible on mobile\nA lighter top bar on mobile and tablet\nOn desktop, filters stay visible on the left';

  @override
  String get changelogV170 =>
      'Share a player\'s stats with a simple link\nStats on rated games, or on all games if you prefer\nLosses on time shown in time management\nA clearer monthly recap';

  @override
  String get share => 'Share';

  @override
  String shareText(String username) {
    return '$username\'s stats on Chess Stats';
  }

  @override
  String shareRecapText(String username) {
    return '$username\'s monthly recap on Chess Stats';
  }

  @override
  String shareScoutText(String username) {
    return 'How to beat $username on Chess Stats';
  }

  @override
  String shareImprovementText(String username) {
    return '$username\'s improvement areas on Chess Stats';
  }

  @override
  String get shareCopied => 'Link copied';

  @override
  String get shareLinkTitle => 'Link to share';

  @override
  String get playerLoading => 'Loading games…';

  @override
  String get changelogV160 =>
      'Your monthly recap as slides, the first time you look up a player, and to replay from the stats page\nShared filters at the top of the page: time control, colour and opening\nOpening names translated and grouped more accurately\nOne rating curve per time control, and by colour';

  @override
  String get changelogV150 =>
      'New \"Game phases\" card: see where your games are decided, from the opening to the endgame\nYour time left against your opponent\'s, at a glance, after the opening and in the endgame\nYour endgame results by material and by type of endgame\nFaster page: the longest stats show up a moment later';

  @override
  String get changelogV140 =>
      'Stats for the last month or the last 3 months, your choice\nFaster display: each player\'s games are kept in your browser\nSearch: players you already looked up are suggested\nCleaner, more compact page, especially on mobile';

  @override
  String get changelogV130 =>
      'New \"Playing hours\" card: a 24-hour dial of this month\'s games by start time, in your local time\n\"Activity\" mode: number of games per hour, in shades of blue\n\"Performance\" mode: score per hour, from red to green through yellow (at least 5 games per hour)\nBest and weakest time slots: one click shows them on the dial\nTap an hour to see its details in a bubble';

  @override
  String get changelogV121 =>
      'Faster loading: each opponent\'s country is requested only once, several at a time, and remembered for a month in your browser';

  @override
  String get changelogV120 =>
      'Countries map: new \"Performance\" map, from red (losses) to green (wins) through yellow (even)\nCountries with too few games in grey: 2 games minimum, 3 above 40 games in the month\nStrengths and weaknesses: markers on the map and a summary under the legend';

  @override
  String get changelogV110 =>
      'Desktop display: statistics on two columns on large screens\nPage title centered on every page\nPlayed openings and opponents\' countries: paginated tables, 5 rows per page\nFooter with the version number and what\'s new';

  @override
  String get changelogV100 =>
      'Current month statistics: by color, by opening, rating history, time management, loss causes\nStatistics by opponents\' country, with a world map\nLight / dark mode\nApp in English and French';

  @override
  String get playingHours => 'Playing hours';

  @override
  String get playingHoursModeActivity => 'Activity';

  @override
  String get playingHoursModePerformance => 'Performance';

  @override
  String get playingHoursHint =>
      'Each slice is one hour, by the time the game started (your local time). Tap an hour to see the details.';

  @override
  String playingHoursHourLabel(int hour) {
    return '$hour:00';
  }

  @override
  String playingHoursRange(int start, int end) {
    return '$start:00–$end:00';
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
      other: '$games games',
      one: '1 game',
    );
    return '$percent% · $_temp0 · W $wins · D $draws · L $losses';
  }

  @override
  String playingHoursNotEnoughDetail(int games, int minGames) {
    String _temp0 = intl.Intl.pluralLogic(
      games,
      locale: localeName,
      other: '$games games',
      one: '1 game',
      zero: '0 games',
    );
    return '$_temp0, not enough to rate ($minGames minimum)';
  }

  @override
  String get playingHoursBandVeryLow => 'Below 40%';

  @override
  String get playingHoursBandLow => '40–46%';

  @override
  String get playingHoursBandEven => '46–54%';

  @override
  String get playingHoursBandHigh => '54–60%';

  @override
  String get playingHoursBandVeryHigh => 'Above 60%';

  @override
  String get playingHoursBest => 'Best time slot:';

  @override
  String get playingHoursWorst => 'Weakest time slot:';

  @override
  String playingHoursSlot(String range, int percent, int games) {
    String _temp0 = intl.Intl.pluralLogic(
      games,
      locale: localeName,
      other: '$games games',
      one: '1 game',
    );
    return '$range ($percent%, $_temp0)';
  }

  @override
  String playingHoursNoneJudged(int minGames) {
    return 'No hour has enough games yet to rate your performance ($minGames minimum).';
  }

  @override
  String get playingDays => 'Playing days';

  @override
  String get playingDaysHint =>
      'One square per day (by the local start time of the games), one column per week. The last column sums up each day of the week. Tap a square to see the details.';

  @override
  String get playingDaysAverageHeader => 'Avg';

  @override
  String playingDaysWeekdayTitle(String weekday) {
    return 'All ${weekday}s';
  }

  @override
  String playingDaysAverageDetail(String average, int games) {
    return '$average games per day on average · $games in total';
  }

  @override
  String get playingDaysBest => 'Best day:';

  @override
  String get playingDaysWorst => 'Weakest day:';

  @override
  String playingDaysWeekendBetter(int weekend, int week) {
    return 'You play better at the weekend: $weekend% vs $week% on weekdays.';
  }

  @override
  String playingDaysWeekBetter(int weekend, int week) {
    return 'You play better on weekdays: $week% vs $weekend% at the weekend.';
  }

  @override
  String get playingDaysEven =>
      'Your results are about the same whatever the day of the week.';

  @override
  String playingDaysNoneJudged(int minGames) {
    return 'Not enough games yet on each day of the week to compare them ($minGames minimum per day).';
  }

  @override
  String get gamePhases => 'Game phases';

  @override
  String gamePhasesLoading(String percent) {
    return 'Analysing your games… $percent';
  }

  @override
  String get noPhaseData => 'No analysed games for this time control';

  @override
  String get phaseEndTitle => 'Where your games end';

  @override
  String get phaseOpening => 'In the opening';

  @override
  String get phaseMiddlegame => 'In the middlegame';

  @override
  String get phaseEndgame => 'In the endgame';

  @override
  String phaseTimeoutLosses(int count) {
    return 'Including $count lost on time';
  }

  @override
  String get phaseClockTitle => 'Time left';

  @override
  String get phaseClockMiddlegame => 'End of the opening';

  @override
  String get phaseClockEndgame => 'Reaching the endgame';

  @override
  String get phaseClockPlayer => 'You';

  @override
  String get phaseClockOpponent => 'Opponent';

  @override
  String get phaseClockNote =>
      'Average, as a share of the starting time (timed games only).';

  @override
  String get endgameMaterialTitle => 'Your endgames by material';

  @override
  String get endgameMaterialAhead => 'Material up';

  @override
  String get endgameMaterialEqual => 'Material equal';

  @override
  String get endgameMaterialBehind => 'Material down';

  @override
  String get endgameTypeTitle => 'By endgame type';

  @override
  String get endgameTypePawn => 'Pawn endgames';

  @override
  String get endgameTypeMinor => 'Minor piece endgames';

  @override
  String get endgameTypeRook => 'Rook endgames';

  @override
  String get endgameTypeRookMinor => 'Rooks and minor pieces';

  @override
  String get endgameTypeQueen => 'Queen endgames';

  @override
  String get endgameTypeQueenOther => 'Queens and other pieces';

  @override
  String get phaseClockLegendPlayer => 'Your time left (top half):';

  @override
  String get phaseClockLegendOpponent => 'Opponent\'s time left (bottom half)';

  @override
  String get phaseClockLegendElapsed => 'Time used';

  @override
  String get phaseClockLegendAhead =>
      'More than your opponent (gap above 10% of the starting time)';

  @override
  String get phaseClockLegendBalanced =>
      'About the same as your opponent (gap of 10% or less)';

  @override
  String get phaseClockLegendBehind =>
      'Less than your opponent (gap above 10% of the starting time)';

  @override
  String get ratedFilterLabel => 'Games included';

  @override
  String get ratedFilterRated => 'Rated games';

  @override
  String get ratedFilterAll => 'All games';

  @override
  String get colorFilterLabel => 'Color played';

  @override
  String get colorFilterBoth => 'Both';

  @override
  String get colorFilterWhite => 'White';

  @override
  String get colorFilterBlack => 'Black';

  @override
  String get allGames => 'All games';

  @override
  String resultRateWithCount(String rate, int count) {
    return '$rate ($count)';
  }

  @override
  String get ratingTrendWhite => 'Rating points won or lost with white';

  @override
  String get ratingTrendBlack => 'Rating points won or lost with black';

  @override
  String ratingTrendPoints(String points) {
    return '$points pts';
  }

  @override
  String ratingTrendGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'over $count games',
      one: 'over 1 game',
    );
    return '$_temp0';
  }

  @override
  String get ratingTrendNotEnough =>
      'Not enough rated games to compute the trend';

  @override
  String openingFamilyName(String family, String fallback) {
    String _temp0 = intl.Intl.selectLogic(
      family,
      {
        'QueensPawn': 'Queen\'s Pawn Game',
        'QueensGambit': 'Queen\'s Gambit',
        'SicilianDefense': 'Sicilian Defense',
        'RuyLopez': 'Ruy Lopez',
        'EnglishOpening': 'English Opening',
        'FrenchDefense': 'French Defense',
        'DutchDefense': 'Dutch Defense',
        'KingsGambit': 'King\'s Gambit',
        'CaroKann': 'Caro-Kann Defense',
        'ViennaGame': 'Vienna Game',
        'TwoKnights': 'Two Knights Defense',
        'GiuocoPiano': 'Giuoco Piano',
        'ItalianGame': 'Italian Game',
        'AlekhinesDefense': 'Alekhine\'s Defense',
        'RetiOpening': 'Réti Opening',
        'RetiAccepted': 'Réti Accepted',
        'PircDefense': 'Pirc Defense',
        'KingsPawn': 'King\'s Pawn Game',
        'FourKnights': 'Four Knights Game',
        'PetrovDefense': 'Petrov\'s Defense',
        'PetrovsDefense': 'Petrov\'s Defense',
        'KingsKnights': 'King\'s Knight Opening',
        'KingsIndian': 'King\'s Indian',
        'QueensIndian': 'Queen\'s Indian Defense',
        'NimzoIndian': 'Nimzo-Indian Defense',
        'BogoIndian': 'Bogo-Indian Defense',
        'IndianGame': 'Indian Game',
        'CenterGame': 'Center Game',
        'BishopsOpening': 'Bishop\'s Opening',
        'BirdsOpening': 'Bird\'s Opening',
        'ScotchGame': 'Scotch Game',
        'ScandinavianDefense': 'Scandinavian Defense',
        'RobatschDefense': 'Modern Defense (Robatsch)',
        'ModernDefense': 'Modern Defense',
        'PhilidorDefense': 'Philidor Defense',
        'NimzowitschLarsen': 'Nimzowitsch-Larsen Attack',
        'AnderssenOpening': 'Anderssen\'s Opening',
        'LondonSystem': 'London System',
        'ColleSystem': 'Colle System',
        'TrompowskyAttack': 'Trompowsky Attack',
        'GrunfeldDefense': 'Grünfeld Defense',
        'SlavDefense': 'Slav Defense',
        'SemiSlav': 'Semi-Slav Defense',
        'CatalanOpening': 'Catalan Opening',
        'BenoniDefense': 'Benoni Defense',
        'BenkoGambit': 'Benko Gambit',
        'OwensDefense': 'Owen\'s Defense',
        'PolishOpening': 'Polish Opening',
        'ZukertortOpening': 'Zukertort Opening',
        'PonzianiOpening': 'Ponziani Opening',
        'EvansGambit': 'Evans Gambit',
        'DanishGambit': 'Danish Gambit',
        'UnknownOpening': 'Unknown opening',
        'UncommonOpening': 'Uncommon Opening',
        'KingsIndianAttack': 'King\'s Indian Attack',
        'BudapestGambit': 'Budapest Gambit',
        'OldIndian': 'Old Indian Defense',
        'KingsKnight': 'King\'s Knight Opening',
        'ThreeKnights': 'Three Knights Game',
        'VeresovAttack': 'Veresov Attack',
        'TorreAttack': 'Torre Attack',
        'OpenGame': 'Open Game',
        'ClosedGame': 'Closed Game',
        'HorwitzDefense': 'Horwitz Defense',
        'EnglundGambit': 'Englund Gambit',
        'NimzowitschDefense': 'Nimzowitsch Defense',
        'OldBenoni': 'Old Benoni Defense',
        'ReversedSicilian': 'Reversed Sicilian',
        'SymmetricalEnglish': 'Symmetrical English',
        'AngloIndian': 'Anglo-Indian Defense',
        'KingsFianchetto': 'King\'s Fianchetto Opening',
        'other': '$fallback',
      },
    );
    return '$_temp0';
  }

  @override
  String get openingFilterLabel => 'Opening';

  @override
  String get openingFilterAll => 'All openings';

  @override
  String get openingFilterOthers => 'Other openings';

  @override
  String openingOptionCount(String name, int count) {
    return '$name ($count)';
  }

  @override
  String get ratingTrendSelection =>
      'Rating points won or lost in the selected games';

  @override
  String get slidesPrevious => 'Previous';

  @override
  String get slidesNext => 'Next';

  @override
  String get recapSkip => 'Skip';

  @override
  String get recapSeeStats => 'See all stats';

  @override
  String get recapIntroLabel => 'Your month on chess.com';

  @override
  String recapIntroTitle(String username) {
    return '$username, here are your last 30 days';
  }

  @override
  String get recapIntroHint => 'Tap or swipe to continue';

  @override
  String recapTileActiveDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'active days',
      one: 'active day',
    );
    return '$_temp0';
  }

  @override
  String get recapTileActiveRun => 'days in a row';

  @override
  String get recapTilePlayTime => 'of play';

  @override
  String recapTileHours(int hours) {
    return '≈ $hours h';
  }

  @override
  String recapTileMinutes(int minutes) {
    return '≈ $minutes min';
  }

  @override
  String get recapGamesLabel => 'Games played';

  @override
  String recapWins(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wins',
      one: '$count win',
    );
    return '$_temp0';
  }

  @override
  String recapDraws(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count draws',
      one: '$count draw',
    );
    return '$_temp0';
  }

  @override
  String recapLosses(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count losses',
      one: '$count loss',
    );
    return '$_temp0';
  }

  @override
  String get recapScoreLabel => 'Your results';

  @override
  String get recapScoreCaption => 'of games won';

  @override
  String get recapReplay => 'Replay the monthly recap';

  @override
  String get recapTimeClassLabel => 'Your favourite time control';

  @override
  String get recapTimeClassDaily => 'Daily';

  @override
  String recapGamesCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count games',
      one: '$count game',
    );
    return '$_temp0';
  }

  @override
  String recapRatingChange(String change) {
    return 'Rating: $change over the month';
  }

  @override
  String recapPeakRating(int rating) {
    return 'Peak: $rating';
  }

  @override
  String recapOpponentLevel(int rating) {
    return 'You face players around $rating';
  }

  @override
  String recapStrongestOpponent(int rating) {
    return 'Your strongest opponent: $rating';
  }

  @override
  String recapRatingCurve(int start, int end, int low, int peak) {
    return 'Rating from $start to $end, between $low and $peak';
  }

  @override
  String get recapStreakLabel => 'Longest winning streak';

  @override
  String get recapStreakTier0 => 'wins in a row. Double!';

  @override
  String get recapStreakTier1 => 'wins in a row. Bullseye!';

  @override
  String get recapStreakTier2 => 'wins in a row. Heating up!';

  @override
  String get recapStreakTier3 => 'wins in a row. Lift-off!';

  @override
  String get recapStreakTier4 => 'wins in a row. Unstoppable!';

  @override
  String get recapStreakTier5 => 'wins in a row. Eruption!';

  @override
  String get recapStreakTier6 => 'wins in a row. King of the board!';

  @override
  String recapStreakNextTier(String emoji, int wins) {
    return 'Next level: $emoji at $wins wins in a row';
  }

  @override
  String recapStreakDays(String start, String end) {
    return 'From $start to $end';
  }

  @override
  String recapStreakDay(String date) {
    return 'On $date';
  }

  @override
  String get recapStreakOngoing => 'And the streak goes on!';

  @override
  String recapStreakGain(String gain) {
    return '$gain rating points';
  }

  @override
  String get recapBestWinLabel => 'Strongest opponent beaten';

  @override
  String get recapBestWinOpenGame => 'View the game on chess.com';

  @override
  String recapBestWinRating(int rating, String timeClass) {
    return '$rating in $timeClass';
  }

  @override
  String recapBestWinGap(int gap) {
    return '$gap points above you';
  }

  @override
  String get recapOpeningLabel => 'Your go-to openings';

  @override
  String recapOpeningMoves(String moves) {
    return 'First moves: $moves';
  }

  @override
  String recapAvatar(String username) {
    return '$username\'s profile picture';
  }

  @override
  String recapWinRateBadge(String percent) {
    return '$percent won';
  }

  @override
  String get recapBestOpeningLabel => 'Your secret weapon';

  @override
  String get recapHourLabel => 'Your favourite time to play';

  @override
  String recapHourValue(int hour) {
    return '$hour:00';
  }

  @override
  String recapTileBestHour(String score) {
    return 'best hour · $score';
  }

  @override
  String recapTileWorstHour(String score) {
    return 'hour to avoid · $score';
  }

  @override
  String get recapTileFavoriteWeekday => 'your favourite day';

  @override
  String recapTileBusiestDay(String date) {
    return 'games on $date';
  }

  @override
  String get recapOpponentLabel => 'Your most-faced opponent';

  @override
  String recapOpponentGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count games together',
      one: '1 game together',
    );
    return '$_temp0';
  }

  @override
  String get recapRivalYou => 'You';

  @override
  String get recapRivalOpenProfile => 'View their chess.com profile';

  @override
  String get recapRivalDominating => 'You rule this rivalry!';

  @override
  String get recapRivalAhead => 'You have the edge';

  @override
  String get recapRivalEven => 'Neck and neck';

  @override
  String get recapRivalBehind => 'Your opponent has the edge';

  @override
  String get recapRivalNemesis => 'Your nemesis…';

  @override
  String get recapWeakOpeningLabel => 'The opening that gives you trouble';

  @override
  String get recapOutroLabel => 'That\'s your month';

  @override
  String get recapOutroTitle => 'Want to dig deeper?';

  @override
  String get recapEmptyTitle => 'No games in the last 30 days';

  @override
  String get recapHourEarlyBird => 'Early bird: chess before coffee!';

  @override
  String get recapHourMorning => 'You start the day with a game.';

  @override
  String get recapHourLunch => 'A game over your lunch break?';

  @override
  String get recapHourAfternoon => 'Afternoons are your time.';

  @override
  String get recapHourEvening => 'Your evening game is sacred.';

  @override
  String get recapHourNightOwl => 'A true night owl!';

  @override
  String get recapVolumeCasual => 'Easy does it: a game now and then.';

  @override
  String recapVolumeRegular(int count) {
    return 'A steady pace, about $count a week.';
  }

  @override
  String get recapVolumeEveryDay => 'You play almost every day!';

  @override
  String recapVolumeEnthusiast(int count) {
    return 'A real enthusiast: $count games a day on average.';
  }

  @override
  String get recapVolumeNonStop => 'Your board never gets cold.';

  @override
  String get recapScoreDominant => 'You\'re crushing the competition.';

  @override
  String get recapScoreWinning => 'More wins than losses: well played!';

  @override
  String get recapScoreBalanced =>
      'Evenly matched: every game comes down to the wire.';

  @override
  String get recapScoreTough => 'A tough month, the next one will be better.';

  @override
  String get recapScoreLearning =>
      'A month for learning: every loss is a lesson.';

  @override
  String get filtersTitle => 'Filters';

  @override
  String get filtersOpen => 'Open menu';

  @override
  String get filtersReset => 'Reset';

  @override
  String get filtersDone => 'See stats';

  @override
  String get periodLabel => 'Period';

  @override
  String get menuTitle => 'Menu';

  @override
  String get menuMoreSection => 'More';

  @override
  String get showStats => 'Show stats';

  @override
  String get scoutButton => 'How to beat this player';

  @override
  String get scoutIntroLabel => 'How to beat';

  @override
  String get scoutEmpty => 'Not enough games to analyze this player';

  @override
  String get scoutSeeStats => 'See their stats';

  @override
  String get scoutFormLabel => 'Current form';

  @override
  String get scoutFormCollapse => 'In crisis';

  @override
  String get scoutFormSlump => 'Struggling';

  @override
  String get scoutFormSteady => 'Steady';

  @override
  String get scoutFormGood => 'In form';

  @override
  String get scoutFormLegendary => 'Legendary';

  @override
  String scoutFormCurrentRating(String timeClass, int rating) {
    return 'Current $timeClass Elo rating: $rating';
  }

  @override
  String scoutFormPointsBadge(String change, int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$change Elo points',
      one: '$change Elo point',
    );
    return '$_temp0';
  }

  @override
  String scoutFormRecentGames(int games) {
    String _temp0 = intl.Intl.pluralLogic(
      games,
      locale: localeName,
      other: 'Over their last $games games',
      one: 'In their last game',
    );
    return '$_temp0';
  }

  @override
  String get scoutFormTipCollapse =>
      'Your opponent is in crisis: put on pressure from the opening, confidence is low.';

  @override
  String get scoutFormTipSlump =>
      'Going through a rough patch: impose your game and pose problems early.';

  @override
  String get scoutFormTipSteady =>
      'Steady form: nothing to exploit here, it will all be decided on the board.';

  @override
  String get scoutFormTipGood =>
      'Your opponent is confident: play solid and don\'t hand over the initiative.';

  @override
  String get scoutFormTipLegendary =>
      'Legendary streak: expect a tough game, stay solid and pounce on any mistake.';

  @override
  String scoutCadenceTipSame(String timeClass) {
    return 'Challenge them in $timeClass: that\'s where their score is lowest.';
  }

  @override
  String scoutCadenceTipOther(String timeClass) {
    return 'If you can choose the time control, play $timeClass.';
  }

  @override
  String scoutCadenceTipFewGames(String timeClass) {
    return 'If you can choose the time control, give $timeClass a try.';
  }

  @override
  String get scoutBlundersLabel => 'Their most frequent blunders';

  @override
  String get scoutBlunderHangingPiece => 'Hanging pieces';

  @override
  String get scoutBlunderFork => 'Forks';

  @override
  String get scoutBlunderBackRank => 'Back-rank mates';

  @override
  String get scoutBlunderThrownWin => 'Won games thrown away';

  @override
  String scoutBlundersPerGame(String perGame) {
    return '$perGame blunders per game on average';
  }

  @override
  String scoutBlundersCount(int blunders, int games) {
    String _temp0 = intl.Intl.pluralLogic(
      blunders,
      locale: localeName,
      other: '$blunders blunders in their last $games games',
      one: '1 blunder in their last $games games',
    );
    return '$_temp0';
  }

  @override
  String scoutBlundersFocusCount(int count, int blunders, int games) {
    return '$count of their $blunders blunders in their last $games games';
  }

  @override
  String scoutBlunderPlayed(String move) {
    return 'Their blunder: $move';
  }

  @override
  String scoutBlunderPunish(String move) {
    return 'The punishment: $move';
  }

  @override
  String scoutBlunderBoard(String move, String reply) {
    return 'Board: their blunder $move (red arrow) and the reply that punishes it $reply (green arrow)';
  }

  @override
  String get scoutBlunderTipHangingPiece =>
      'Every move, check what they just left undefended: they often forget their pieces.';

  @override
  String get scoutBlunderTipFork =>
      'Look for forks: they often leave two targets you can hit with one move.';

  @override
  String get scoutBlunderTipBackRank =>
      'Aim at their back rank: they often forget to give their king some air.';

  @override
  String get scoutBlunderTipThrownWin =>
      'Even when you\'re worse, don\'t give up: they often blunder in winning positions.';

  @override
  String get scoutBlunderTipNone =>
      'No type of blunder stands out: watch every mistake they make and punish it.';

  @override
  String get scoutWhitePlanLabel => 'Your plan against their white';

  @override
  String get scoutBlackPlanLabel => 'Your plan against their black';

  @override
  String get scoutWhiteLabel => 'The openings they play most with white';

  @override
  String get scoutBlackLabel => 'The openings they play most with black';

  @override
  String scoutOpeningGames(int games) {
    String _temp0 = intl.Intl.pluralLogic(
      games,
      locale: localeName,
      other: '$games games with this color',
      one: '1 game with this color',
    );
    return '$_temp0';
  }

  @override
  String get scoutPlanLabel => 'Your game plan';

  @override
  String get scoutPlanTitle => 'Key points';

  @override
  String get scoutPlanTopicCadence => 'Time control';

  @override
  String get scoutPlanTopicAsBlack => 'When they play white';

  @override
  String get scoutPlanTopicAsWhite => 'When they play black';

  @override
  String get scoutPlanTopicBlunders => 'Their blunders';

  @override
  String get scoutPlanTopicPhase => 'Game phase';

  @override
  String get scoutPlanTopicTime => 'Clock';

  @override
  String get scoutPlanTopicTilt => 'After a loss';

  @override
  String get scoutPlanTopicHours => 'Time of day';

  @override
  String get scoutPlanTopicForm => 'Current form';

  @override
  String get scoutPlanSeeSlide => 'See the details';

  @override
  String scoutIntroBase(int games, String timeClass, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      games,
      locale: localeName,
      other:
          'We analyze their $games $timeClass games from the last $days days: their main time control.',
      one:
          'We analyze their only $timeClass game from the last $days days: their main time control.',
    );
    return '$_temp0';
  }

  @override
  String get scoutCadenceSingle =>
      'No other time control played over the period.';

  @override
  String scoutCadenceSame(String percent) {
    return 'It\'s also their least successful one ($percent wins).';
  }

  @override
  String scoutCadenceOther(String timeClass, String percent, int games) {
    return 'Their least successful time control is $timeClass: $percent wins over $games games.';
  }

  @override
  String scoutCadenceOtherRating(String timeClass, int games) {
    String _temp0 = intl.Intl.pluralLogic(
      games,
      locale: localeName,
      other: 'Their lowest rating is in $timeClass ($games games).',
      one: 'Their lowest rating is in $timeClass (1 game).',
    );
    return '$_temp0';
  }

  @override
  String scoutCadenceFewGames(String timeClass, int games) {
    String _temp0 = intl.Intl.pluralLogic(
      games,
      locale: localeName,
      other:
          '$timeClass seems harder for them, but from only $games games: to be confirmed.',
      one:
          '$timeClass seems harder for them, but from a single game: to be confirmed.',
    );
    return '$_temp0';
  }

  @override
  String scoutMainMove(String move, String percent) {
    return 'First move: $move in $percent of their games.';
  }

  @override
  String scoutReplyTarget(
      String move, String reply, String percent, int games) {
    return 'Against $move, reply $reply: only $percent wins for your opponent ($games games).';
  }

  @override
  String scoutReplyAvoid(String move, String reply, String percent, int games) {
    return 'Against $move, avoid $reply: $percent wins for your opponent ($games games).';
  }

  @override
  String scoutReplyNone(String move) {
    return 'No reply to $move stands out yet: play the one you know best.';
  }

  @override
  String scoutFirstMoveTarget(String move, String percent, int games) {
    return 'Open with $move: only $percent wins for your opponent ($games games).';
  }

  @override
  String scoutFirstMoveAvoid(String move, String percent, int games) {
    return 'Avoid opening with $move: $percent wins for your opponent ($games games).';
  }

  @override
  String get scoutFirstMoveNone =>
      'No first move stands out yet: play what you know best.';

  @override
  String scoutMoveWithName(String move, String name) {
    return '$move ($name)';
  }

  @override
  String scoutIntroTitle(String username) {
    return 'How to beat $username';
  }

  @override
  String scoutIntroTimeClass(String timeClass) {
    String _temp0 = intl.Intl.selectLogic(
      timeClass,
      {
        'bullet': 'in bullet',
        'blitz': 'in blitz',
        'rapid': 'in rapid',
        'other': 'in $timeClass',
      },
    );
    return '$_temp0';
  }

  @override
  String scoutOpeningAdvicePlay(String moves, String percent, int games) {
    String _temp0 = intl.Intl.pluralLogic(
      games,
      locale: localeName,
      other: 'Aim for $moves: they only win $percent there ($games games).',
      one: 'Aim for $moves: they only win $percent there (1 game).',
    );
    return '$_temp0';
  }

  @override
  String scoutOpeningAdviceAvoid(String moves, String percent, int games) {
    String _temp0 = intl.Intl.pluralLogic(
      games,
      locale: localeName,
      other: 'Avoid $moves: they win $percent there ($games games).',
      one: 'Avoid $moves: they win $percent there (1 game).',
    );
    return '$_temp0';
  }

  @override
  String get scoutOpeningStrong =>
      'This is their territory: come well prepared.';

  @override
  String get scoutOpeningWeak => 'They are less comfortable here.';

  @override
  String get scoutOpeningNothing => 'No move stands out in this opening.';

  @override
  String get scoutOpeningPrevious => 'Previous opening';

  @override
  String get scoutOpeningNext => 'Next opening';

  @override
  String get scoutBlunderPrevious => 'Previous blunder type';

  @override
  String get scoutBlunderNext => 'Next blunder type';

  @override
  String scoutBlunderPage(int index, int count) {
    return 'Blunder type $index of $count';
  }

  @override
  String scoutBlunderGroupCount(int count, int blunders) {
    return '$count of their $blunders blunders';
  }

  @override
  String scoutOpeningPage(int index, int count) {
    return 'Opening $index of $count';
  }

  @override
  String scoutOpeningResults(int games, String percent) {
    String _temp0 = intl.Intl.pluralLogic(
      games,
      locale: localeName,
      other: '$games games · $percent wins',
      one: '1 game · $percent wins',
    );
    return '$_temp0';
  }

  @override
  String get changelogV190 =>
      'New: “How to beat this player”, their weak spots and tips in slides\nTheir current form shown as a chess piece\nOpening tips on the moves you choose\nHome: “Show stats” or “How to beat this player”';

  @override
  String get scoutAnalyzing => 'Analyzing games…';

  @override
  String get scoutNotEnough => 'Not enough games to tell';

  @override
  String get scoutPhaseLabel => 'Where your opponent cracks';

  @override
  String get scoutPhaseExplain =>
      'Games grouped by the phase in which they end.';

  @override
  String get scoutPhaseTipOpening =>
      'Put on pressure from the opening: that\'s where your opponent wins least.';

  @override
  String get scoutPhaseTipMiddlegame =>
      'Keep pieces on and complicate the middlegame: that\'s where your opponent wins least.';

  @override
  String get scoutPhaseTipEndgame =>
      'Simplify and head for the endgame: that\'s where your opponent wins least.';

  @override
  String get scoutPhaseTipNone =>
      'No clearly weaker phase: their level is steady from start to finish.';

  @override
  String get scoutTimeLabel => 'Time management';

  @override
  String get scoutTimeSlow => 'Slow';

  @override
  String get scoutTimeBalanced => 'Balanced';

  @override
  String get scoutTimeFast => 'Fast';

  @override
  String scoutTimeMiddlegame(String gap) {
    return 'End of the opening: $gap of the starting time compared with their opponent';
  }

  @override
  String scoutTimeEndgame(String gap) {
    return 'Entering the endgame: $gap of the starting time';
  }

  @override
  String scoutTimeTimeouts(String percent) {
    return '$percent of their losses on time';
  }

  @override
  String get scoutTimeTipSlow =>
      'Play fast and keep the clock pressure on: time is their weak spot.';

  @override
  String get scoutTimeTipBalanced =>
      'Balanced time management: no clock trap, it will all be decided on the board.';

  @override
  String get scoutTimeTipFast =>
      'Your opponent plays fast: take your time and look for complex positions.';

  @override
  String get scoutTiltLabel => 'After a loss';

  @override
  String get scoutTiltTilts => 'It rattles them';

  @override
  String get scoutTiltSteady => 'No change';

  @override
  String get scoutTiltResilient => 'It fires them up';

  @override
  String get scoutTiltAfterRow => 'Right after a loss';

  @override
  String get scoutTiltUsualRow => 'Usually';

  @override
  String get scoutTiltExplain =>
      'Games started less than an hour after a loss.';

  @override
  String get scoutTiltTipTilts =>
      'If you win, offer a rematch right away: just after a loss, your opponent wins much less.';

  @override
  String get scoutTiltTipResilient =>
      'Beware the rematch: just after a loss, your opponent wins even more.';

  @override
  String get scoutTiltTipSteady =>
      'A loss doesn\'t change their game: no rematch effect to expect.';

  @override
  String get scoutHoursLabel => 'By time of day';

  @override
  String get scoutHoursCaption => 'their weakest time of day';

  @override
  String get scoutHoursExplain =>
      'Game start time, in your device\'s time zone.';

  @override
  String get scoutDayPartMorning => 'In the morning';

  @override
  String get scoutDayPartAfternoon => 'In the afternoon';

  @override
  String get scoutDayPartEvening => 'In the evening';

  @override
  String get scoutDayPartNight => 'At night';

  @override
  String get scoutDayPartMorningRow => 'Morning (5 am – 12 pm)';

  @override
  String get scoutDayPartAfternoonRow => 'Afternoon (12 pm – 6 pm)';

  @override
  String get scoutDayPartEveningRow => 'Evening (6 pm – 10 pm)';

  @override
  String get scoutDayPartNightRow => 'Night (10 pm – 5 am)';

  @override
  String scoutHoursTipMorning(String percent) {
    return 'If you can, play them in the morning: only $percent wins for your opponent.';
  }

  @override
  String scoutHoursTipAfternoon(String percent) {
    return 'If you can, play them in the afternoon: only $percent wins for your opponent.';
  }

  @override
  String scoutHoursTipEvening(String percent) {
    return 'If you can, play them in the evening: only $percent wins for your opponent.';
  }

  @override
  String scoutHoursTipNight(String percent) {
    return 'If you can, play them at night: only $percent wins for your opponent.';
  }

  @override
  String get scoutHoursTipNone =>
      'Time of day makes no difference to their level.';

  @override
  String get scoutPhaseNone => 'No weak phase';

  @override
  String get scoutHoursNone => 'No weak time of day';

  @override
  String get changelogV1100 =>
      '“How to beat this player”: the phase where your opponent cracks\nTheir time management and how they react after a loss\nTheir weakest times of day\nA fuller game plan';

  @override
  String get changelogV1110 =>
      'Share the monthly recap or “How to beat this player” with their own link\nA shared stats link opens the stats straight away\nThe monthly recap starts on its own only when you search for a player';

  @override
  String scoutIntroBaseChosen(int games, String timeClass, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      games,
      locale: localeName,
      other:
          'We analyze their $games $timeClass games from the last $days days.',
      one: 'We analyze their only $timeClass game from the last $days days.',
    );
    return '$_temp0';
  }

  @override
  String scoutCadenceSameChosen(String percent) {
    return 'It\'s their least successful time control ($percent wins).';
  }

  @override
  String get changelogV1120 =>
      '“How to beat this player”: choose the time control to analyze\nA shortcut to their least successful time control\nA link to share for each time control\nShorter slideshow when there are too few games to conclude';

  @override
  String get changelogV1130 =>
      'New “Improvement areas” tab, next to the stats\n“Improve your opening”: the move you keep repeating that costs you the advantage, and the better move to play\nA board in the app\'s colours to see the position at a glance\nNothing to fix? The app tells you your opening holds up';

  @override
  String get changelogV1150 =>
      'New “Move quality” card: each of your moves rated, from Genius to Blunder\nThe analysis starts on its own and runs right in your browser\nAnalyse more of your games whenever you like';

  @override
  String get changelogV1220 =>
      'New \"Your priorities\" card in \"Improvement areas\": personalised advice, most important first\nAn opening that works less well for you? The app shows you where to start\n\"Your goal\": the next Elo milestone to reach, and how to get there\nYour accuracy compared with players stronger than you';

  @override
  String get changelogV1210 =>
      'New \"How your play is evolving\" card: your accuracy and your opponents\', week after week\nNew \"Draws\" card: how they come about\nLosses avoided or wins missed? Your draws at a glance\nAborted games no longer count as draws';

  @override
  String get changelogV1200 =>
      'Compare yourself with players at your level in \"Your profile\" and \"Move quality\"\nNew \"Compare with\" filter: your opponents, players at your level, or just you\n\"Move quality\": the comparison\'s average as a ring around yours\nA single comparison curve on the radar, easier to read';

  @override
  String get changelogV1190 =>
      '\"How to beat this player\" comes alive: their photo, a time-control roulette and their current form, animated\nTheir openings to browse, replayed on the board\nTheir most frequent blunders, with examples\nA clearer game plan: tap a tip to see the details again\nMore accurate rating history, even after a long break';

  @override
  String get changelogV1180 =>
      'Monthly recap completely redesigned: more visual and more animated\nYour activity as a calendar and your playing hours on a clock face\nYour winning streaks build up, level after level\nHead-to-head with your most-faced opponent, and your best win to replay';

  @override
  String get changelogV1170 =>
      'Your opponents\' countries and your game analysis load much faster\n\"Your profile\": a fairer blunder score, and a category without enough games is no longer scored 0\nYour strength in green, what to work on in red\n\"Improvement areas\": the filters show the games actually analysed\nComing soon: compare yourself with players at your level';

  @override
  String get changelogV1160 =>
      'New \"Your profile\" card: your strengths and weaknesses at a glance, compared with your opponents\nNew \"Your blunders\" card: what they cost you and when they happen\n\"Improvement areas\": filters by time control, colour and opening, and a link to share\n\"Move quality\": a simple view, easier to read\nMore reliable opening analysis, even when the service is busy';

  @override
  String get changelogV1140 =>
      'New “Playing days” card: your games day by day, calendar style\nFind out whether you play better at the weekend or on weekdays\n“Improve your opening”: replay the moves up to the position to fix\nMuch faster opening analysis from your second visit';

  @override
  String get tabStats => 'Stats';

  @override
  String get tabImprovement => 'Improvement areas';

  @override
  String improvementFiltersNote(int count) {
    return 'These cards cover your rated games over the last 3 months. They analyse one time control at a time: by default, your most played one. Openings played fewer than $count times are greyed out.';
  }

  @override
  String get improvementNoFilteredGames =>
      'No rated games over the last 3 months for these filters.';

  @override
  String get improvementFiltersSummary => 'Rated · 3 months';

  @override
  String get profileTitle => 'Your profile';

  @override
  String get profileIntro =>
      'Your score out of 100 for the accuracy of your moves in each phase and in decisive moments (conversion, defence, tactics, blunders, time), compared with the average of all your opponents in the same games.';

  @override
  String get profileYou => 'You';

  @override
  String get profileOpponents => 'Your opponents (average)';

  @override
  String get profileOpponentsShort => 'Opponents';

  @override
  String get profileAxisOpening => 'Opening';

  @override
  String get profileAxisMiddlegame => 'Middlegame';

  @override
  String get profileAxisEndgame => 'Endgame';

  @override
  String get profileAxisTime => 'Time';

  @override
  String get profileAxisConversion => 'Conversion';

  @override
  String get profileAxisDefense => 'Defence';

  @override
  String get profileAxisTactics => 'Tactics';

  @override
  String get profileAxisBlunderFree => 'Blunders';

  @override
  String get profileAxisBlunderFreeGoal => 'Avoiding blunders';

  @override
  String profileBlunderEvery(String moves) {
    return 'one blunder every $moves moves';
  }

  @override
  String get profileBlunderNone => 'no blunders';

  @override
  String profileBlunderRates(String mine, String theirs) {
    return 'You: $mine · Opponents: $theirs';
  }

  @override
  String profileHowBlunderFree(int games) {
    return 'A reversed blunder rate: the fewer blunders you make per move, the higher the score. A blunder is a move losing you at least 20 points of winning chances; missed opportunities are counted separately, as in \"Move quality\". 6 blunders per 100 moves score 50, and every time you halve your blunders you gain 20 points: 3 per 100 moves score 70, 1.5 per 100 moves score 90. Needs at least $games games.';
  }

  @override
  String get profileGroupAccuracy => 'Move accuracy';

  @override
  String get profileGroupMoments => 'Decisive moments';

  @override
  String profileHowConversion(int games) {
    return 'Among the games in which you had at least an 80% chance of winning (about 3.8 pawns ahead), the share you won. A win thrown away, a draw or a loss on time in those games lowers the score. Needs at least $games such games.';
  }

  @override
  String profileHowDefense(int games) {
    return 'Among the games in which your winning chances dropped to 20% or less (about 3.8 pawns behind), the share you didn\'t lose (draw or win). Needs at least $games such games.';
  }

  @override
  String profileHowTactics(int chances) {
    return 'When your opponent makes a mistake costing them at least 10 points of winning chances, the share of times you punish it: your reply gives back less than 5 of those points. Needs at least $chances opponent mistakes.';
  }

  @override
  String get profileHowWinChances =>
      'Winning chances (0 to 100%) come from Stockfish\'s evaluation of each position (or the Lichess opening database), using the Lichess formula.';

  @override
  String get profileScale =>
      'On the chart, every branch uses the same scale, which gives more room to high scores: each third of the radius covers 0 to 50, 50 to 75, then 75 to 100 (the circles stand for 50 and 75).';

  @override
  String get profileChartLabel =>
      'Radar chart of your scores (accuracy by phase and decisive moments), compared with your opponents';

  @override
  String profileStrength(String axis) {
    return 'Strength: $axis';
  }

  @override
  String profileWeakness(String axis) {
    return 'To work on: $axis';
  }

  @override
  String profileGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Based on $count analysed games',
      one: 'Based on 1 analysed game',
    );
    return '$_temp0';
  }

  @override
  String get profileHowAccuracy =>
      'Each move is evaluated by Stockfish (or the Lichess opening database). We measure how much of your winning chances it loses, then turn that into an accuracy out of 100 with the Lichess formula: a perfect move scores 100, a move losing 10 points of winning chances about 64, a blunder losing 30 points about 25.';

  @override
  String get profileTapHint => 'Tap a category to see how it\'s calculated';

  @override
  String get profileLevel => 'Players at your level (average)';

  @override
  String get profileLevelShort => 'Players at\nyour level';

  @override
  String profileLevelBase(
      int players, int games, int min, int max, int rating, String timeClass) {
    String _temp0 = intl.Intl.pluralLogic(
      players,
      locale: localeName,
      other: '$players players',
      one: '1 player',
    );
    String _temp1 = intl.Intl.pluralLogic(
      games,
      locale: localeName,
      other: '$games games',
      one: '1 game',
    );
    return 'Players at your level: $_temp0 whose median $timeClass rating over 3 months is between $min and $max (yours: $rating), over $_temp1';
  }

  @override
  String profileLevelTooFew(
      int players, int needed, int min, int max, String timeClass) {
    String _temp0 = intl.Intl.pluralLogic(
      players,
      locale: localeName,
      other: 'only $players players',
      one: 'only 1 player',
      zero: 'no players',
    );
    return 'Comparison with players at your level ($min–$max in $timeClass): $_temp0 in the database so far, $needed are needed. Comparing with your opponents meanwhile.';
  }

  @override
  String profileHowLevel(int width, int perPlayer) {
    return 'Players at your level: the same calculation on the rated games of the other players in the database in your time control, those whose median rating over 3 months is within $width points of yours (the median is not thrown off by peaks and slumps). At most the $perPlayer most recent games of each, so that no one weighs more than the others.';
  }

  @override
  String profileAxisScores(String player, String opponents) {
    return 'You: $player · Opponents: $opponents';
  }

  @override
  String profileAxisCases(int player, int opponents) {
    return 'Based on $player situations for you and $opponents for your opponents';
  }

  @override
  String get profileHowOpening =>
      'The average accuracy of your moves until both sides have developed their knights and bishops and moved their king. Known theory moves count too.';

  @override
  String get profileHowMiddlegame =>
      'The average accuracy of your moves between the end of the opening and the start of the endgame.';

  @override
  String get profileHowEndgame =>
      'The average accuracy of your moves once at most 6 pieces are left on the board (kings and pawns aside).';

  @override
  String profileHowMinMoves(int moves) {
    return 'Forced moves (only one legal move) don\'t count, and at least $moves moves are needed for a score (otherwise: —).';
  }

  @override
  String get profileHowTime =>
      'The average of two scores: the share of games in which you never dropped below 10% of your starting time, and your accuracy once below it. Needs at least 5 games with a clock; not scored in daily games.';

  @override
  String get profileHowOpponents =>
      'Your opponents: the same calculation on their moves in the same games, all opponents together. Comparing with them takes your level into account: the gap matters more than the score itself.';

  @override
  String get prioritiesTitle => 'Your priorities';

  @override
  String prioritiesScope(String timeClass) {
    return '$timeClass · last 3 months · rated games';
  }

  @override
  String get prioritiesIntro =>
      'What you would gain most from working on according to your stats, starting with what seems to cost you the most games.';

  @override
  String prioritiesLoading(int done, int total) {
    return 'Analysing your games… $done of $total. Advice on your blunders, tactics and winning positions will be added at the end.';
  }

  @override
  String get prioritiesIncomplete =>
      'The analysis of your games was interrupted: some advice may be missing.';

  @override
  String get prioritiesNone =>
      'No clear weakness stands out in your games. Keep it up!';

  @override
  String prioritiesTooFew(int games) {
    return 'At least $games rated games are needed to give you advice.';
  }

  @override
  String prioritiesSample(int games) {
    return 'Blunders, tactics and winning positions: based on your last $games games analysed by Stockfish.';
  }

  @override
  String get prioritiesSeeOpening => 'See the analysis of this opening';

  @override
  String get prioritiesSeeBlunders => 'See your blunders';

  @override
  String get prioritiesSeeProfile => 'See your profile';

  @override
  String priorityOpeningTitle(String opening) {
    return 'Opening to work on: $opening';
  }

  @override
  String priorityOpeningFinding(String color, int games, int rate, int other) {
    String _temp0 = intl.Intl.selectLogic(
      color,
      {
        'white': 'White',
        'other': 'Black',
      },
    );
    return 'It is your most played opening as $_temp0 ($games games), but you only win $rate% of them, against $other% in your other games with this colour.';
  }

  @override
  String priorityOpeningMistake(String move, String best) {
    return 'Start by fixing a move you keep repeating: instead of $move, play $best.';
  }

  @override
  String get priorityOpeningSolid =>
      'No repeated move is to blame early in the game: work on the middlegame plans that follow instead.';

  @override
  String get priorityOpeningGeneric =>
      'The “Improve your opening” block below looks for the repeated move that costs you the most.';

  @override
  String get priorityAfterLossTitle => 'Take a break after a loss';

  @override
  String priorityAfterLossFinding(int rate, int games, int other) {
    return 'You win $rate% of the $games games started within an hour of a loss, against $other% overall.';
  }

  @override
  String get priorityAfterLossAdvice =>
      'Before starting another game, look at what turned the last one around, or stop for a few minutes.';

  @override
  String get priorityTimeTitle => 'Manage your time better';

  @override
  String priorityTimeFinding(int timeouts, int losses, int rate) {
    return '$timeouts of your $losses losses are on time ($rate%).';
  }

  @override
  String get priorityTimeAdvice =>
      'Play the openings you know faster and keep time for the end of the game. A time control with increment can also help.';

  @override
  String get priorityConversionTitle => 'Convert your winning positions';

  @override
  String priorityConversionFinding(int rate, int games, int other) {
    return 'You win $rate% of the $games games in which you had a winning position, against $other% for your opponents.';
  }

  @override
  String get priorityConversionAdvice =>
      'When you are ahead, trade pieces, avoid complications and first look for what your opponent is threatening.';

  @override
  String get priorityTacticsTitle => 'Punish your opponents\' mistakes';

  @override
  String priorityTacticsFinding(int rate, int chances, int other) {
    return 'You punish $rate% of your opponents\' $chances mistakes, while they punish $other% of yours.';
  }

  @override
  String get priorityTacticsAdvice =>
      'Solve tactics puzzles regularly and, after each move by your opponent, ask yourself what it leaves undefended.';

  @override
  String get priorityBlundersTitle => 'Cut down on blunders';

  @override
  String priorityBlundersFinding(String rate, String other) {
    return 'You make $rate blunders per 100 moves, against $other for your opponents.';
  }

  @override
  String priorityBlundersHanging(int count, int total) {
    return '$count of your $total blunders leave a piece hanging.';
  }

  @override
  String priorityBlundersFork(int count, int total) {
    return '$count of your $total blunders allow a fork.';
  }

  @override
  String priorityBlundersBackRank(int count, int total) {
    return '$count of your $total blunders allow a back-rank mate.';
  }

  @override
  String get priorityBlundersAdvice =>
      'Before each move, look for your opponent\'s checks, captures and threats.';

  @override
  String get priorityBlundersHangingAdvice =>
      'Before each move, check that all your pieces stay defended, especially the one you are moving.';

  @override
  String get priorityBlundersForkAdvice =>
      'Before each move, look for squares where an enemy knight or pawn would attack two of your pieces.';

  @override
  String get priorityBlundersBackRankAdvice =>
      'Give your king an escape square (by pushing a pawn in front of it) before sending your rooks to attack.';

  @override
  String goalNextTitle(int target, String timeClass) {
    return 'Your goal: $target Elo in $timeClass';
  }

  @override
  String goalRegainTitle(int target, String timeClass) {
    return 'Your goal: get back to $target Elo in $timeClass';
  }

  @override
  String goalRising(int points) {
    return 'You are improving: +$points points in 3 months.';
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
      other: '$wins more wins',
      one: '1 more win',
    );
    return 'You are at $current: $_temp0 to go, or about $_temp1 than losses.';
  }

  @override
  String goalAccuracy(String mine, int rating, String theirs) {
    return 'Your average accuracy ($mine) is already on par with players around $rating Elo ($theirs). Keep it up!';
  }

  @override
  String goalAccuracyNote(int games, int players) {
    return 'Your last $games games, compared with $players players. A reference point, not a prediction: accuracy also depends on your opponents.';
  }

  @override
  String goalKeep(String axis) {
    return 'Keep up your strength: $axis';
  }

  @override
  String goalBlunders(String current, String target) {
    return 'Aim for $target blunders per 100 moves instead of $current: before you move, look for what your opponent is threatening.';
  }

  @override
  String goalClose(int target) {
    return 'You are on the verge of $target Elo!';
  }

  @override
  String get goalHowTitle => 'How to get there';

  @override
  String get goalPuzzles =>
      'Solve a few tactics puzzles every day, without rushing: it is a good way to become more accurate.';

  @override
  String goalPuzzlesTheme(String motif) {
    String _temp0 = intl.Intl.selectLogic(
      motif,
      {
        'hangingPiece': 'hanging pieces',
        'fork': 'forks',
        'other': 'back-rank mates',
      },
    );
    return 'Focus on $_temp0, based on your recent blunders.';
  }

  @override
  String get blundersTitle => 'Your blunders';

  @override
  String blundersScope(String timeClass, int count) {
    return '$timeClass · last $count rated games';
  }

  @override
  String get blundersIntro =>
      'The moves that turned your games around: what they cost you, how your opponent took advantage, and when.';

  @override
  String blundersLoading(int done, int total) {
    return 'Analysing your games… $done of $total';
  }

  @override
  String blundersNone(int games) {
    String _temp0 = intl.Intl.pluralLogic(
      games,
      locale: localeName,
      other: '$games analysed games',
      one: '1 analysed game',
    );
    return 'No blunders in $_temp0. Well done!';
  }

  @override
  String blundersSummary(int blunders, int games) {
    String _temp0 = intl.Intl.pluralLogic(
      blunders,
      locale: localeName,
      other: '$blunders blunders',
      one: '1 blunder',
    );
    String _temp1 = intl.Intl.pluralLogic(
      games,
      locale: localeName,
      other: '$games games',
      one: '1 game',
    );
    return '$_temp0 in $_temp1';
  }

  @override
  String get blundersCostTitle => 'What they cost you';

  @override
  String get blundersMotifTitle => 'How your opponent took advantage';

  @override
  String get blundersWhenTitle => 'When';

  @override
  String get blunderCostMateAllowed => 'Allowed checkmate';

  @override
  String get blunderCostMateMissed => 'Missed checkmate';

  @override
  String get blunderCostStalemate => 'Gave away stalemate';

  @override
  String get blunderCostBadTrade => 'Bad trade';

  @override
  String get blunderCostQueen => 'Lost queen';

  @override
  String get blunderCostRook => 'Lost rook';

  @override
  String get blunderCostMinorPiece => 'Lost piece (knight or bishop)';

  @override
  String get blunderCostPromotionAllowed => 'Allowed promotion';

  @override
  String get blunderCostPromotionMissed => 'Missed promotion';

  @override
  String get blunderCostOther => 'Other (less direct loss)';

  @override
  String get blunderMotifHangingPiece => 'Hanging piece';

  @override
  String get blunderMotifFork => 'Fork';

  @override
  String get blunderMotifBackRankMate => 'Back-rank mate';

  @override
  String get blundersNoMotif =>
      'No simple pattern found (hanging piece, fork, back-rank mate).';

  @override
  String get blundersTimePressure =>
      'Short on time (under 10% of the starting time)';

  @override
  String get blundersThrownWins => 'Winning position thrown away';

  @override
  String blundersOfTotal(int count, int total) {
    return '$count of $total';
  }

  @override
  String get blundersPhaseOpening => 'Opening';

  @override
  String get blundersPhaseMiddlegame => 'Middlegame';

  @override
  String get blundersPhaseEndgame => 'Endgame';

  @override
  String get blundersByPhase => 'By game phase';

  @override
  String get blundersExampleHint => 'Tap a row to see an example on the board.';

  @override
  String blundersExampleTitle(String category) {
    return 'Example: $category';
  }

  @override
  String blundersExampleGame(String date, String opponent) {
    return 'Game on $date against $opponent';
  }

  @override
  String blundersExamplePlayed(String move) {
    return 'You play $move';
  }

  @override
  String blundersExampleReply(String move) {
    return 'Your opponent replies $move';
  }

  @override
  String blundersExampleBest(String move) {
    return 'Better: $move';
  }

  @override
  String blundersExampleOf(int index, int total) {
    return 'Example $index of $total';
  }

  @override
  String blundersBoardLabel(String move) {
    return 'Board: your blunder $move (red arrow), your opponent\'s reply (orange arrow) and the best move (green arrow)';
  }

  @override
  String get openingImprovementTitle => 'Improve your opening';

  @override
  String openingImprovementScope(String timeClass) {
    return '$timeClass · last 3 months · rated games';
  }

  @override
  String get openingImprovementIntro =>
      'In your most played opening with each colour (or the one chosen in the filters), we look for a move you keep repeating that gives away your advantage, and the move to play instead.';

  @override
  String get openingImprovementNoGames =>
      'No rated games over the last 3 months.';

  @override
  String get openingImprovementError =>
      'The position analysis is unavailable for now. Try again in a minute.';

  @override
  String get openingImprovementPaused =>
      'Lichess is receiving too many requests from your connection: the analysis will resume by itself in a minute.';

  @override
  String get openingImprovementRateLimited =>
      'Lichess is limiting requests from your connection for now. Try again in a few minutes.';

  @override
  String get openingImprovementSource =>
      'Engine evaluations: Lichess cloud database.';

  @override
  String get openingImprovementSourceWithEngine =>
      'Engine evaluations: Lichess cloud database, and Stockfish in your browser for the positions it couldn\'t provide.';

  @override
  String openingImprovementLoading(String percent) {
    return 'Analysing your openings… $percent';
  }

  @override
  String get openingImprovementNoColorGames => 'No games with this colour.';

  @override
  String openingImprovementColorHeader(
      String color, String opening, num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count games',
      one: '$count game',
    );
    return '$color: $opening ($_temp0)';
  }

  @override
  String get openingImprovementNotEnough =>
      'Not enough games in this opening to spot a repeated move.';

  @override
  String get openingImprovementSolid =>
      'Your opening holds up: no repeated move gives away your advantage.';

  @override
  String get sanPieceLetters => 'NBRQK';

  @override
  String openingImprovementBoardLabel(String move, String best) {
    return 'Board: your move $move (red arrow), better move $best (green arrow)';
  }

  @override
  String get openingImprovementAtStart => 'On your very first move:';

  @override
  String openingImprovementAfter(String line) {
    return 'After $line:';
  }

  @override
  String openingImprovementYouPlay(String move) {
    return 'You often play $move';
  }

  @override
  String openingImprovementRepeats(int count, num losses) {
    String _temp0 = intl.Intl.pluralLogic(
      losses,
      locale: localeName,
      other: '$losses losses',
      one: '$losses loss',
      zero: 'no losses',
    );
    return '$count times, $_temp0';
  }

  @override
  String openingImprovementBetter(String move) {
    return 'Better: $move';
  }

  @override
  String openingImprovementEval(String before, String after) {
    return 'Engine evaluation: $before before your move, $after after.';
  }

  @override
  String get openingReplayStart => 'Starting position';

  @override
  String get openingReplayPrevious => 'Previous move';

  @override
  String get openingReplayNext => 'Next move';

  @override
  String get openingReplayPlay => 'Replay the opening';

  @override
  String get openingReplayPause => 'Pause';

  @override
  String get openingReplayMistake => 'Position to improve';

  @override
  String get moveQualityOpponentsShort => 'Opp.';

  @override
  String get moveQualityOpponentsRing =>
      'Outer ring: your opponents in the same games';

  @override
  String get comparisonLabel => 'Compare with';

  @override
  String get comparisonOpponents => 'Opponents';

  @override
  String get comparisonLevel => 'Same-level players';

  @override
  String get comparisonSummaryLevel => 'vs same level';

  @override
  String get profileIntroLevel =>
      'Your score out of 100 for the accuracy of your moves in each phase and in decisive moments (conversion, defence, tactics, blunders, time), compared with the average of players at your level.';

  @override
  String get profileLevelUnavailable =>
      'Players at your level aren\'t available right now: comparing with your opponents.';

  @override
  String profileAxisScoresLevel(String player, String opponents) {
    return 'You: $player · Players at your level: $opponents';
  }

  @override
  String profileBlunderRatesLevel(String mine, String theirs) {
    return 'You: $mine · Players at your level: $theirs';
  }

  @override
  String profileAxisCasesLevel(int player, int opponents) {
    return 'Based on $player situations for you and $opponents for players at your level';
  }

  @override
  String get moveQualityLevelSoon =>
      'Players at your level aren\'t available right now: comparing with your opponents.';

  @override
  String get comparisonNone => 'None';

  @override
  String get comparisonSummaryNone => 'no comparison';

  @override
  String get comparisonHint => 'Tap the selected choice to show only you.';

  @override
  String get profileIntroAlone =>
      'Your score out of 100 for the accuracy of your moves in each phase and in decisive moments (conversion, defence, tactics, blunders, time).';

  @override
  String profileAxisScoreAlone(String player) {
    return 'You: $player';
  }

  @override
  String profileBlunderRateAlone(String mine) {
    return 'You: $mine';
  }

  @override
  String profileAxisCasesAlone(int player) {
    return 'Based on $player situations';
  }

  @override
  String get moveQualityLevelShort => 'Level';

  @override
  String get moveQualityLevelRing =>
      'Outer ring: players at your level (average)';

  @override
  String get moveQualityLevelNoTimeClass =>
      'Pick a time control to compare with players at your level: comparing with your opponents meanwhile.';

  @override
  String moveQualityLevelBase(
      int players, int games, int min, int max, String timeClass) {
    return 'Players at your level: $players players whose median $timeClass rating over 3 months is between $min and $max, over $games games.';
  }

  @override
  String moveQualityLevelTooFew(
      int players, int needed, int min, int max, String timeClass) {
    String _temp0 = intl.Intl.pluralLogic(
      players,
      locale: localeName,
      other: 'only $players players',
      one: 'only 1 player',
      zero: 'no players',
    );
    return 'Players at your level ($min–$max in $timeClass): $_temp0 with this data so far, $needed are needed. Comparing with your opponents meanwhile.';
  }

  @override
  String get qualityTrendTitle => 'How your play is evolving';

  @override
  String qualityTrendIntro(int weeks, int perWeek) {
    return 'Your accuracy and your opponents\' over the last $weeks weeks, for the selected filters. Games already analysed are reused; $perWeek a week are enough to see a trend.';
  }

  @override
  String qualityTrendMainTimeClass(String timeClass) {
    return 'One time control at a time, since accuracy doesn\'t compare across them: here your most played one ($timeClass). For another one, pick it in the \"Time control\" filter.';
  }

  @override
  String get qualityTrendNoGames => 'No games for these filters.';

  @override
  String get qualityTrendLoading => 'Reading games already analysed…';

  @override
  String get qualityTrendYourAccuracy => 'Your accuracy';

  @override
  String get qualityTrendOpponentAccuracy => 'Your opponents\' accuracy';

  @override
  String get qualityTrendOpponentRating => 'Their average rating';

  @override
  String get qualityTrendStable => 'stable';

  @override
  String get qualityTrendNoTrend => 'not enough weeks';

  @override
  String get qualityTrendYou => 'You';

  @override
  String get qualityTrendOpponents => 'Opponents';

  @override
  String qualityTrendFewGames(int count) {
    return 'Fewer than $count games';
  }

  @override
  String get qualityTrendRatingTitle => 'Your opponents\' average rating';

  @override
  String qualityTrendWeek(String date, int games) {
    String _temp0 = intl.Intl.pluralLogic(
      games,
      locale: localeName,
      other: '$games games',
      one: '1 game',
    );
    return 'Week of $date · $_temp0';
  }

  @override
  String qualityTrendGames(int analysed, int reused) {
    String _temp0 = intl.Intl.pluralLogic(
      analysed,
      locale: localeName,
      other: '$analysed games analysed',
      one: '1 game analysed',
    );
    return '$_temp0 over the period, $reused of them analysed before.';
  }

  @override
  String qualityTrendAnalyse(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count games',
      one: '1 game',
    );
    return 'Analyse $_temp0 to fill the weeks';
  }

  @override
  String get qualityTrendPlayerDown =>
      'Your play has slipped since the start of the period.';

  @override
  String get qualityTrendPlayerStable =>
      'Your play doesn\'t change clearly over the period.';

  @override
  String get qualityTrendPlayerUp =>
      'You play better than at the start of the period.';

  @override
  String get qualityTrendOpponentsUpRatingUp =>
      'Your opponents play better, but their rating rose too: nothing unusual.';

  @override
  String get qualityTrendOpponentsUpRatingStable =>
      'Your opponents play better at the same rating: they\'re stronger than before.';

  @override
  String get qualityTrendOpponentsUpRatingDown =>
      'Your opponents have a lower rating but play better: at the same rating, they\'re much stronger.';

  @override
  String get qualityTrendOpponentsStableRatingUp =>
      'Your opponents have a higher rating but don\'t play better: at the same rating, they\'re a bit weaker.';

  @override
  String get qualityTrendOpponentsStableRatingStable =>
      'Your opponents play as they did at the start of the period, at the same rating.';

  @override
  String get qualityTrendOpponentsStableRatingDown =>
      'Your opponents have a lower rating but play just as well: at the same rating, they\'re stronger than before.';

  @override
  String get qualityTrendOpponentsDownRatingUp =>
      'Your opponents have a higher rating but play worse: at the same rating, they\'re much weaker.';

  @override
  String get qualityTrendOpponentsDownRatingStable =>
      'Your opponents play worse at the same rating: they\'re weaker than before.';

  @override
  String get qualityTrendOpponentsDownRatingDown =>
      'Your opponents play worse, but their rating dropped too: nothing unusual.';

  @override
  String qualityTrendVerdictUnknown(int weeks) {
    return 'Games analysed over at least $weeks weeks are needed to see a trend.';
  }

  @override
  String get moveQualityTitle => 'Move quality';

  @override
  String moveQualityIntro(int count) {
    return 'Your latest games matching the filters, analysed $count at a time by the Stockfish engine right in your browser.';
  }

  @override
  String moveQualityProgress(int current, int total, String percent) {
    return 'Analysing game $current of $total… $percent';
  }

  @override
  String get moveQualityNoGames => 'No games for these filters.';

  @override
  String get moveQualityError => 'The analysis was interrupted.';

  @override
  String moveQualityMoves(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'moves',
      one: 'move',
    );
    return '$_temp0';
  }

  @override
  String moveQualityGames(int analysed, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total games',
      one: '$total game',
    );
    return '$analysed of $_temp0 analysed';
  }

  @override
  String get moveQualitySource =>
      'Engine: Stockfish 19 lite (GPL v3 licence), plus the Lichess opening database.';

  @override
  String get moveQualityTheory => 'Theory';

  @override
  String get moveQualityGenius => 'Genius';

  @override
  String get moveQualityGreat => 'Great';

  @override
  String get moveQualityOnlyMove => 'Only move';

  @override
  String get moveQualityPerfect => 'Perfect';

  @override
  String get moveQualityVeryGood => 'Very good';

  @override
  String get moveQualityDecent => 'Decent';

  @override
  String get moveQualityImprecise => 'Imprecise';

  @override
  String get moveQualityMistake => 'Mistake';

  @override
  String get moveQualityMiss => 'Miss';

  @override
  String get moveQualityBlunder => 'Blunder';

  @override
  String get moveQualityViewSimple => 'Simple';

  @override
  String get moveQualityViewDetailed => 'Detailed';

  @override
  String get moveQualityGroupGood => 'Good moves';

  @override
  String get moveQualityGroupBad => 'Inaccuracies and mistakes';

  @override
  String get moveQualityGroupBlunder => 'Blunders';

  @override
  String moveQualityBlundersPerGame(int blunders, int games, String perGame) {
    String _temp0 = intl.Intl.pluralLogic(
      blunders,
      locale: localeName,
      other: '$blunders blunders',
      one: '1 blunder',
    );
    String _temp1 = intl.Intl.pluralLogic(
      games,
      locale: localeName,
      other: '$games games',
      one: '1 game',
    );
    return '$_temp0 in $_temp1: $perGame per game';
  }

  @override
  String moveQualityNoBlunders(int games) {
    String _temp0 = intl.Intl.pluralLogic(
      games,
      locale: localeName,
      other: '$games games',
      one: '1 game',
    );
    return 'No blunders in $_temp0';
  }

  @override
  String moveQualityMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more games',
      one: '1 more game',
    );
    return 'Analyse $_temp0';
  }

  @override
  String get moveQualityStop => 'Stop';

  @override
  String get moveQualityResume => 'Resume the analysis';

  @override
  String get comparisonPlayer => 'Another player';

  @override
  String get comparisonPlayerField => 'Chess.com username';

  @override
  String get comparisonPlayerSearch => 'Find this player';

  @override
  String get comparisonPlayerChange => 'Change player';

  @override
  String comparisonPlayerFound(int games) {
    String _temp0 = intl.Intl.pluralLogic(
      games,
      locale: localeName,
      other: '$games recent games',
      one: '1 recent game',
    );
    return '$_temp0';
  }

  @override
  String comparisonPlayerNotFound(String name) {
    return 'No player called \"$name\" on chess.com.';
  }

  @override
  String comparisonPlayerNoGames(String name) {
    return '$name hasn\'t played any games in recent months.';
  }

  @override
  String get comparisonPlayerSame =>
      'That\'s the player already shown: pick another one.';

  @override
  String get comparisonPlayerUnavailable =>
      'Chess.com isn\'t responding right now. Try again in a moment.';

  @override
  String comparisonSummaryPlayer(String name) {
    return 'vs $name';
  }

  @override
  String get comparedPlayerMissing =>
      'Find a player under \"Compare with\": comparing with your opponents meanwhile.';

  @override
  String comparedPlayerNoTimeClass(String name) {
    return 'Pick a time control to compare with $name: comparing with your opponents meanwhile.';
  }

  @override
  String comparedPlayerNoGames(String name, String timeClass) {
    return '$name has no $timeClass games for these filters: comparing with your opponents.';
  }

  @override
  String comparedPlayerBase(
      String name, String rating, String mine, String timeClass, int games) {
    String _temp0 = intl.Intl.pluralLogic(
      games,
      locale: localeName,
      other: '$games games analysed',
      one: '1 game analysed',
    );
    return '$name: rated $rating in $timeClass (you: $mine), medians over 3 months. $_temp0, all openings.';
  }

  @override
  String comparedPlayerLoading(String name, int done, int total) {
    return 'Analysing $name\'s games… $done of $total';
  }

  @override
  String comparedPlayerWaiting(String name) {
    return '$name\'s games will be analysed after yours.';
  }

  @override
  String comparedPlayerUnreadable(String name) {
    return '$name\'s games couldn\'t be analysed: comparing with your opponents.';
  }

  @override
  String comparedPlayerRing(String name) {
    return 'Outer ring: $name';
  }

  @override
  String comparedPlayerValues(String mine, String name, String theirs) {
    return 'You: $mine · $name: $theirs';
  }

  @override
  String comparedPlayerCases(int mine, int theirs, String name) {
    return 'Based on $mine situations for you and $theirs for $name';
  }

  @override
  String comparedPlayerHow(String name, int games) {
    return '$name: the same calculation on at most their $games most recent rated games in the same time control, over 3 months, all openings. You don\'t face the same opponents: keep both ratings in mind.';
  }
}
