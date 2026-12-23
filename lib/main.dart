import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tdb_shuttle_mobile/core/di/injection_container.dart';
import 'package:tdb_shuttle_mobile/core/router/app_router.dart';
import 'package:tdb_shuttle_mobile/core/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initDependencies();
  runApp(ShuttleBookingApp(router: AppRouter.createRouter()));
}

class ShuttleBookingApp extends StatelessWidget {
  const ShuttleBookingApp({
    super.key,
    required this.router,
  });

  final GoRouter router;

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'TDB Shuttle Booking',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: router,
    );
  }
}
