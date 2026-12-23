// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'TDB Shuttle Booking';

  @override
  String get shuttleTrips => 'Shuttle Trips';

  @override
  String get route => 'Route';

  @override
  String get today => 'Today';

  @override
  String get tomorrow => 'Tomorrow';

  @override
  String seatsRemaining(Object count) {
    return '$count seats remaining';
  }

  @override
  String get full => 'Full';

  @override
  String get departed => 'Departed';

  @override
  String get bookShuttleSeats => 'Book Shuttle Seats';

  @override
  String get pilgrimName => 'Pilgrim Name';

  @override
  String get phoneNumber => 'Phone Number';

  @override
  String get numberOfSeats => 'Number of Seats';

  @override
  String get confirmBooking => 'Confirm Booking';

  @override
  String get bookingSuccess => 'Booking successful';

  @override
  String get bookingError => 'Booking failed';

  @override
  String get language => 'Language';

  @override
  String get english => 'English';

  @override
  String get malayalam => 'Malayalam';

  @override
  String get noTrips => 'No trips available for this date.';

  @override
  String get retry => 'Retry';
}
