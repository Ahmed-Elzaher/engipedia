import 'package:engipedia/core/widgets/common_app_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/di/dependency_injection.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_styles.dart';
import '../../../../core/utils/token_manager.dart';
import '../../../courses/logic/courses_cubit.dart';
import '../../../courses/logic/courses_state.dart';
import '../widgets/info_glass_card.dart';
import '../widgets/progress_card.dart';
import '../widgets/recent_course_item_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    final userName = getIt<TokenManager>().getUserName() ?? 'Student';
    return BlocProvider(
      create: (context) => getIt<CoursesCubit>()..getRecentCourses(),
      child: Container(
        color: AppColors.primary100,
        child: SafeArea(
          bottom: false,
          child: BlocBuilder<CoursesCubit, CoursesState>(
            builder: (context, state) => RefreshIndicator(
              onRefresh: () async {
                await context.read<CoursesCubit>().getRecentCourses();
              },
              child: CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  SliverPersistentHeader(
                    pinned: true,
                    delegate: CommonAppHeader(),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 24.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: 32.h),
                          Text('Welcome $userName', style: AppStyles.h3Bold25),
                          SizedBox(height: 8.h),
                          Text(
                            'Choose a course and begin your learning path',
                            style: AppStyles.pMedium16.copyWith(
                              color: const Color(0xFF222F44),
                            ),
                          ),
                          SizedBox(height: 24.h),
                          const ProgressCard(),
                          SizedBox(height: 32.h),
                          _buildSectionTitle('Recent Courses'),
                          SizedBox(height: 16.h),
                        ],
                      ),
                    ),
                  ),
                  if (state is CoursesLoading)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 40.h),
                        child: const Center(child: CircularProgressIndicator()),
                      ),
                    )
                  else if (state is RecentCoursesLoaded)
                    SliverToBoxAdapter(
                      child: state.courses.isEmpty
                          ? Padding(
                              padding: EdgeInsets.symmetric(horizontal: 24.w),
                              child: Text(
                                'No recent courses yet. Explore the courses page!',
                                style: AppStyles.pMedium16
                                    .copyWith(color: Colors.grey),
                              ),
                            )
                          : SizedBox(
                              height: 265
                                  .h, // Increased height to prevent bottom overflow
                              child: ListView.builder(
                                scrollDirection: Axis.horizontal,
                                padding: EdgeInsets.only(left: 24.w),
                                itemCount: state.courses.length,
                                itemBuilder: (context, index) {
                                  final course = state.courses[index];
                                  return RecentCourseItemCard(course: course);
                                },
                              ),
                            ),
                    )
                  else
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 24.w),
                        child: Text(
                          'No recent courses yet. Explore the courses page!',
                          style:
                              AppStyles.pMedium16.copyWith(color: Colors.grey),
                        ),
                      ),
                    ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 24.w),
                      child: Column(
                        children: [
                          SizedBox(height: 40.h),
                          _buildAboutSection(),
                          SizedBox(height: 40.h),
                          _buildFeaturesSection(),
                          SizedBox(height: 140.h),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) =>
      Text(title, style: AppStyles.h4Bold20);

  Widget _buildAboutSection() => Column(
        children: [
          Text('About Engipedia', style: AppStyles.h3Bold25),
          SizedBox(height: 8.h),
          Text(
            'Empowering future engineers through structured learning and a unified platform.',
            style: AppStyles.pMedium16
                .copyWith(fontSize: 13.sp, color: const Color(0xFF0A0E29)),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 24.h),
          const InfoGlassCard(
            title: 'Our Mission',
            description:
                'To provide an accessible platform for engineering resources and student growth in a fast-evolving tech world.',
            icon: Icons.rocket_launch_rounded,
            radius: 24,
          ),
          const InfoGlassCard(
            title: 'Our Vision',
            description:
                'To become a global standard for student-led technical education, building a community of innovators solving real-world problems.',
            icon: Icons.visibility_rounded,
            radius: 24,
          ),
        ],
      );

  Widget _buildFeaturesSection() => Column(
        children: [
          Text('Key Features', style: AppStyles.h3Bold25),
          SizedBox(height: 8.h),
          Text(
            'Explore the main tools and features designed to enhance your learning experience.',
            style: AppStyles.pMedium16
                .copyWith(fontSize: 13.sp, color: const Color(0xFF0A0E29)),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 24.h),
          const InfoGlassCard(
            title: 'Structured Courses',
            description:
                'Organized curriculum paths tailored for specific engineering majors.',
            icon: Icons.account_tree_rounded,
            radius: 16,
          ),
          const InfoGlassCard(
            title: 'Progress Tracking',
            description:
                'Visualize your learning journey with detailed performance metrics.',
            icon: Icons.insert_chart_rounded,
            radius: 16,
          ),
          const InfoGlassCard(
            title: 'Community Support',
            description:
                'Connect with peers and mentors to solve complex problems together.',
            icon: Icons.groups_rounded,
            radius: 16,
          ),
          const InfoGlassCard(
            title: 'Resource Library',
            description:
                'Access a vast collection of textbooks and research papers.',
            icon: Icons.library_books_rounded,
            radius: 16,
          ),
          const InfoGlassCard(
            title: 'Mock Exams',
            description:
                'Prepare for finals with real-time simulations and question banks.',
            icon: Icons.quiz_rounded,
            radius: 16,
          ),
        ],
      );
}
