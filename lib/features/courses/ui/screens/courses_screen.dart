import 'package:engipedia/core/di/dependency_injection.dart';
import 'package:engipedia/core/widgets/common_app_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/routing/routes.dart'; // ضفنا مسار الـ Routes هنا
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_styles.dart';
import '../../../../core/widgets/scale_clickable.dart';
import '../../logic/courses_cubit.dart';
import '../../logic/courses_state.dart';
import '../widgets/course_vertical_card.dart';
import '../widgets/courses_search_field.dart';

class CoursesScreen extends StatelessWidget {
  const CoursesScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (context) => getIt<CoursesCubit>()..getSubjects(),
        child: Scaffold(
          extendBody: true,
          backgroundColor: AppColors.primary100,
          body: SafeArea(
            bottom: false,
            child: BlocBuilder<CoursesCubit, CoursesState>(
              builder: (context, state) {
                int? selectedLevel;
                if (state is SubjectsLoaded) {
                  selectedLevel = state.selectedLevel;
                }

                return RefreshIndicator(
                  onRefresh: () async {
                    await context.read<CoursesCubit>().getSubjects();
                  },
                  child: CustomScrollView(
                    physics: const BouncingScrollPhysics(),
                    slivers: [
                      // 1. الهيدر الموحد والثابت (Pinned)
                      SliverPersistentHeader(
                        pinned: true,
                        delegate: CommonAppHeader(),
                      ),

                      // 2. قسم العناوين والبحث والمستويات
                      SliverPadding(
                        padding: EdgeInsets.symmetric(
                            horizontal: 24.w, vertical: 20.h),
                        sliver: SliverToBoxAdapter(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildTitleSection(),
                              SizedBox(height: 32.h),
                              const CoursesSearchField(),
                              SizedBox(height: 24.h),
                              _buildLevelGrid(context, selectedLevel),
                            ],
                          ),
                        ),
                      ),

                      // 3. الكورس المتميز (Featured Card)
                      SliverPadding(
                        padding: EdgeInsets.symmetric(horizontal: 24.w),
                        sliver: SliverToBoxAdapter(
                          child: _buildFeaturedCard(
                              context), // مررنا الـ context هنا
                        ),
                      ),

                      // 4. قائمة الكورسات الطولية
                      if (state is CoursesLoading)
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 40.h),
                            child: const Center(
                                child: CircularProgressIndicator()),
                          ),
                        )
                      else if (state is SubjectsLoaded)
                        SliverPadding(
                          padding: EdgeInsets.fromLTRB(24.w, 32.h, 24.w, 0),
                          sliver: SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                final subject = state.subjects[index];
                                return CourseVerticalCard(
                                  subject: subject.name,
                                  title: subject.name,
                                  doctor: subject.instructor,
                                  level: subject.year,
                                  lectures:
                                      '10 Lecs', // You could use actual count here if available
                                  onTap: () {
                                    // نمرر الـ subject كله بدل الاسم بس
                                    Navigator.pushNamed(
                                        context, Routes.courseDetailsScreen,
                                        arguments: subject);
                                  },
                                );
                              },
                              childCount: state.subjects.length,
                            ),
                          ),
                        )
                      else if (state is CoursesError)
                        SliverToBoxAdapter(
                            child: Center(child: Text(state.message))),

                      // مسافة أسفل المحتوى لمنع اختفائه خلف الـ BottomNav العائم
                      SliverToBoxAdapter(child: SizedBox(height: 140.h)),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      );

  // قسم النصوص التوضيحية
  Widget _buildTitleSection() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.school_outlined,
                  color: Color(0xFF1349EC), size: 24),
              SizedBox(width: 12.w),
              Text(
                'Academic Excellence',
                style:
                    AppStyles.pMedium16.copyWith(color: AppColors.primary900),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Text('Explore Your Courses', style: AppStyles.h3Bold25),
          SizedBox(height: 8.h),
          Text(
            'Continue your journey through our curated collection of advanced linguistic studies and technical literature.',
            style: AppStyles.smallRegular10.copyWith(
              fontSize: 13.sp,
              color: const Color(0xFF141C52),
              height: 1.4,
            ),
          ),
        ],
      );

  // شبكة اختيار المستويات (Grid)
  Widget _buildLevelGrid(BuildContext context, int? selectedLevel) => Column(
        children: [
          Row(
            children: [
              _LevelButton(
                  label: 'level 0',
                  isSelected: selectedLevel == 0,
                  onTap: () => context.read<CoursesCubit>().filterByLevel(0)),
              SizedBox(width: 20.w),
              _LevelButton(
                  label: 'level 100',
                  isSelected: selectedLevel == 100,
                  onTap: () => context.read<CoursesCubit>().filterByLevel(100)),
            ],
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              _LevelButton(
                  label: 'level 200',
                  isSelected: selectedLevel == 200,
                  onTap: () => context.read<CoursesCubit>().filterByLevel(200)),
              SizedBox(width: 20.w),
              _LevelButton(
                  label: 'level 300',
                  isSelected: selectedLevel == 300,
                  onTap: () => context.read<CoursesCubit>().filterByLevel(300)),
            ],
          ),
          SizedBox(height: 12.h),
          _LevelButton(
              label: 'level 400',
              isSelected: selectedLevel == 400,
              width: double.infinity,
              onTap: () => context.read<CoursesCubit>().filterByLevel(400)),
        ],
      );

  // الكارت الكبير (Featured Course)
  Widget _buildFeaturedCard(BuildContext context) => Container(
        width: double.infinity,
        padding: EdgeInsets.all(20.w),
        decoration: BoxDecoration(
          color: const Color(0xFF141C52),
          borderRadius: BorderRadius.circular(16.r),
          image: const DecorationImage(
            image: AssetImage('assets/images/course_cover.jpg'),
            fit: BoxFit.cover,
            opacity: 0.6,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Embedded Systems',
              style:
                  AppStyles.h3Bold25.copyWith(color: const Color(0xFFEAEDFA)),
            ),
            SizedBox(height: 12.h),
            Text(
              'Learn how embedded systems are designed and used in real-world applications, combining hardware and software for efficient and reliable performance.',
              style: AppStyles.pMedium16.copyWith(
                color: const Color(0xFFEAEDFA),
                fontSize: 14.sp,
                height: 1.5,
                letterSpacing: 0.5,
              ),
            ),
            SizedBox(height: 24.h),
            _buildFeaturedButton(context), // مررنا الـ context للزرار
            SizedBox(height: 20.h),
            Row(
              children: [
                const Icon(Icons.access_time,
                    color: Color(0xFFEAEDFA), size: 18),
                SizedBox(width: 8.w),
                Text(
                  '12h 45m left',
                  style: AppStyles.pMedium16.copyWith(
                    color: const Color(0xFFEAEDFA),
                    fontSize: 13.sp,
                  ),
                ),
              ],
            ),
          ],
        ),
      );

  Widget _buildFeaturedButton(BuildContext context) => ScaleClickable(
        onTap: () {
          // Just keeping it static string or null since we don't have the full model for "Featured" yet
          // In reality, this should find the specific SubjectModel
          Navigator.pushNamed(
            context,
            Routes.courseDetailsScreen,
            arguments: null,
          );
        },
        child: Container(
          height: 52.h,
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFFAFAFA), Color(0xFFD6DAF5)],
            ),
            borderRadius: BorderRadius.circular(16.r),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withValues(alpha: 0.2),
                  blurRadius: 10,
                  offset: const Offset(0, 4)),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Continue Learning',
                style:
                    AppStyles.pMedium16.copyWith(color: AppColors.primary900),
              ),
              SizedBox(width: 8.w),
              const Icon(Icons.play_arrow_rounded, color: Color(0xFF0A0E29)),
            ],
          ),
        ),
      );
}

// Widget الزرار المتكرر للمستويات
class _LevelButton extends StatelessWidget {
  const _LevelButton(
      {required this.label,
      required this.onTap,
      this.width,
      this.isSelected = false});
  final String label;
  final double? width;
  final VoidCallback onTap;
  final bool isSelected;

  @override
  Widget build(BuildContext context) => Expanded(
        flex: width == null ? 1 : 0,
        child: ScaleClickable(
          onTap: onTap,
          child: Container(
            width: width,
            height: 36.h,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: isSelected
                    ? const [Color(0xFFD6DAF5), Color(0xFFFAFAFA)]
                    : const [Color(0xFF5B6CD7), Color(0xFF141C52)],
              ),
              borderRadius: BorderRadius.circular(16.r),
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withValues(alpha: 0.25),
                    offset: const Offset(0, 4),
                    blurRadius: 4),
              ],
              border: isSelected
                  ? Border.all(color: const Color(0xFF1349EC), width: 2)
                  : null,
            ),
            child: Center(
              child: Text(
                label,
                style: AppStyles.pMedium16.copyWith(
                  color: isSelected
                      ? const Color(0xFF0A0E29)
                      : const Color(0xFFEAEDFA),
                  fontSize: 14.sp,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
        ),
      );
}
