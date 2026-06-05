import 'package:firebase_core/firebase_core.dart'; // استدعاء الحزمة
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'core/di/dependency_injection.dart';
import 'core/routing/app_router.dart';
import 'core/routing/routes.dart';
import 'core/utils/app_colors.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(); // تهيئة Firebase
  await setupGetIt();
  runApp(const EngipediaApp());
}

class EngipediaApp extends StatelessWidget {
  const EngipediaApp({super.key});

  @override
  Widget build(BuildContext context) => ScreenUtilInit(
      designSize: const Size(393, 852),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Engipedia',
          theme: ThemeData(
            primaryColor: AppColors.primary700,
            scaffoldBackgroundColor: Colors.white,
          ),
          initialRoute: Routes.startScreen,
          onGenerateRoute: AppRouter().generateRoute,
        );
      },
    );
}
