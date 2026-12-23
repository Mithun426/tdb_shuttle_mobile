// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Malayalam (`ml`).
class AppLocalizationsMl extends AppLocalizations {
  AppLocalizationsMl([String locale = 'ml']) : super(locale);

  @override
  String get appTitle => 'TDB ഷട്ടിൽ ബുക്കിംഗ്';

  @override
  String get shuttleTrips => 'ഷട്ടിൽ യാത്രകൾ';

  @override
  String get route => 'റൂട്ട്';

  @override
  String get today => 'ഇന്ന്';

  @override
  String get tomorrow => 'നാളെ';

  @override
  String seatsRemaining(Object count) {
    return '$count സീറ്റുകൾ ലഭ്യം';
  }

  @override
  String get full => 'നിറഞ്ഞു';

  @override
  String get departed => 'പുറപ്പെട്ടുപോയി';

  @override
  String get bookShuttleSeats => 'ഷട്ടിൽ സീറ്റുകൾ ബുക്ക് ചെയ്യുക';

  @override
  String get pilgrimName => 'യാത്രികന്റെ പേര്';

  @override
  String get phoneNumber => 'ഫോൺ നമ്പർ';

  @override
  String get numberOfSeats => 'സീറ്റുകളുടെ എണ്ണം';

  @override
  String get confirmBooking => 'ബുക്കിംഗ് സ്ഥിരീകരിക്കുക';

  @override
  String get bookingSuccess => 'ബുക്കിംഗ് വിജയിച്ചു';

  @override
  String get bookingError => 'ബുക്കിംഗ് പരാജയപ്പെട്ടു';

  @override
  String get language => 'ഭാഷ';

  @override
  String get english => 'ഇംഗ്ലീഷ്';

  @override
  String get malayalam => 'മലയാളം';

  @override
  String get noTrips => 'ഈ തീയതിക്ക് യാത്രകൾ ലഭ്യമല്ല.';

  @override
  String get retry => 'വീണ്ടും ശ്രമിക്കുക';
}
