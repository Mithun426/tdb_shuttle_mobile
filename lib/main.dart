import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tdb_shuttle_mobile/core/di/injection_container.dart';
import 'package:tdb_shuttle_mobile/core/router/app_router.dart';
import 'package:tdb_shuttle_mobile/core/theme/app_theme.dart';
import 'package:tdb_shuttle_mobile/l10n/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initDependencies();
  runApp(ShuttleBookingApp(router: AppRouter.createRouter()));
}

class ShuttleBookingApp extends StatefulWidget {
  const ShuttleBookingApp({super.key, required this.router});

  final GoRouter router;

  @override
  State<ShuttleBookingApp> createState() => _ShuttleBookingAppState();
}

class _ShuttleBookingAppState extends State<ShuttleBookingApp> {
  Locale _locale = const Locale('en');

  @override
  void initState() {
    super.initState();
    final code = sl<SharedPreferences>().getString('app_locale') ?? 'en';
    _locale = Locale(code);
  }

  void _setLocale(Locale locale) {
    sl<SharedPreferences>().setString('app_locale', locale.languageCode);
    setState(() => _locale = locale);
  }

  @override
  Widget build(BuildContext context) {
    return LocaleScope(
      locale: _locale,
      setLocale: _setLocale,
      child: MaterialApp.router(
        title: 'TDB Shuttle Booking',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        locale: _locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        routerConfig: widget.router,
      ),
    );
  }
}

class LocaleScope extends InheritedWidget {
  const LocaleScope({
    super.key,
    required this.locale,
    required void Function(Locale) setLocale,
    required super.child,
  }) : onSetLocale = setLocale;

  final Locale locale;
  final void Function(Locale) onSetLocale;

  void setLocale(Locale locale) => onSetLocale(locale);

  static LocaleScope of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LocaleScope>()!;

  @override
  bool updateShouldNotify(LocaleScope oldWidget) => locale != oldWidget.locale;
}
