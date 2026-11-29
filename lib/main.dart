import 'dart:developer';

import 'package:engipedia/l10n/app_localizations.dart';
import 'package:firebase_core/firebase_core.dart'; // استدعاء الحزمة
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'core/di/dependency_injection.dart';
import 'core/router/app_router.dart';
import 'core/services/notification_service.dart';
import 'core/utils/app_colors.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  log('Handling a background message: ${message.messageId}');
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Firebase and push notifications are mobile-only here: the web build
  // has no FirebaseOptions, so initializing Firebase would crash.
  if (!kIsWeb) {
    await Firebase.initializeApp(); // تهيئة Firebase
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    await NotificationService().initialize();
    await NotificationService()
        .getFCMToken(); // Generate and print token for testing
  }

  await setupGetIt();
  runApp(const EngipediaApp());
}

class EngipediaApp extends StatelessWidget {
  const EngipediaApp({super.key});

  @override
  Widget build(BuildContext context) {
    final view = WidgetsBinding.instance.platformDispatcher.views.first;
    final viewportSize = view.physicalSize / view.devicePixelRatio;
    final isWideWeb = kIsWeb && viewportSize.width > 700;

    return ScreenUtilInit(
      designSize: isWideWeb ? viewportSize : const Size(393, 852),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) => MaterialApp.router(
        debugShowCheckedModeBanner: false,
        title: 'Engipedia',
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        theme: ThemeData(
          primaryColor: AppColors.primary700,
          scaffoldBackgroundColor: Colors.white,
        ),
        builder: (context, app) {
          if (!isWideWeb || app == null) return app ?? const SizedBox.shrink();

          return Center(
            child: SizedBox(
              width: viewportSize.width.clamp(0, 1200),
              height: viewportSize.height,
              child: app,
            ),
          );
        },
        routerConfig: AppRouter.router,
      ),
    );
  }
}
