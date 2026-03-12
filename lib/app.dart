import 'package:flutter/material.dart';
import 'routing/app_router.dart';
import 'themes/app_theme.dart';
import 'common/widgets/notification_overlay.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: "Bus Ticket System",
      theme: AppTheme.lightTheme,
      routerConfig: AppRouter.router,
      builder: (context, child) {
        return NotificationOverlay(child: child ?? const SizedBox());
      },
    );
  }
}
