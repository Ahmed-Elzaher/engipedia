import 'package:engipedia/features/ai_assistant/ui/ai_assistant_screen.dart';
import 'package:engipedia/features/hub/ui/hub_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/dependency_injection.dart';
import '../../../../features/courses/logic/courses_cubit.dart';
import '../../../../features/courses/ui/screens/courses_screen.dart';
import '../../../../features/progress/ui/screens/progress_screen.dart';
import '../widgets/custom_bottom_nav.dart';
import 'home_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    const HomeScreen(),
    BlocProvider(
      create: (context) => getIt<CoursesCubit>()..getSubjects(),
      child: const CoursesScreen(),
    ),

    // خلينا الاندكس 2 فاضي، لأننا هنفتح الشاشة دي من الـ Navigator تحت
    const SizedBox.shrink(),

    const HubScreen(),
    const ProgressScreen(),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
        extendBody: true,
        backgroundColor: const Color(0xFFE5E9FF),
        body: IndexedStack(
          index: _selectedIndex,
          children: _pages,
        ),
        bottomNavigationBar: CustomBottomNav(
          currentIndex: _selectedIndex,
          onTabSelected: (index) {
            if (index == 2) {
              // لو ضغط على زرار الـ AI، افتح الشاشة فوق الـ MainScreen عشان البار يختفي
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const AiAssistantScreen()),
              );
            } else {
              // أي زرار تاني يقلب عادي
              setState(() {
                _selectedIndex = index;
              });
            }
          },
        ),
      );
}
