import 'package:chewie/chewie.dart';
import 'package:engipedia/core/widgets/common_app_header.dart';
import 'package:engipedia/core/widgets/scale_clickable.dart';
import 'package:engipedia/features/home/ui/widgets/custom_bottom_nav.dart'
    show CustomBottomNav;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:video_player/video_player.dart';

import '../../../../core/di/dependency_injection.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_styles.dart';
import '../../../../core/utils/recent_courses_manager.dart';
import '../../data/model/subject_model.dart';

class CourseDetailsScreen extends StatefulWidget {
  const CourseDetailsScreen({this.subject, super.key});
  final SubjectModel? subject;

  @override
  State<CourseDetailsScreen> createState() => _CourseDetailsScreenState();
}

class _CourseDetailsScreenState extends State<CourseDetailsScreen> {
  late VideoPlayerController _videoController;
  ChewieController? _chewieController;

  @override
  void initState() {
    super.initState();
    _initializePlayer();

    if (widget.subject != null) {
      getIt<RecentCoursesManager>().saveRecentCourse(widget.subject!);
    }
  }

  Future<void> _initializePlayer() async {
    // 💡 تأكد إن المسار ده مطابق للي في الـ pubspec.yaml
    _videoController =
        VideoPlayerController.asset('assets/videos/videoplayback.mp4');

    try {
      await _videoController.initialize();
      _chewieController = ChewieController(
        videoPlayerController: _videoController,
        autoPlay: false,
        looping: false,
        aspectRatio: 16 / 9,
        materialProgressColors: ChewieProgressColors(
          playedColor: AppColors.primary900,
          handleColor: Colors.white,
          backgroundColor: Colors.white24,
          bufferedColor: Colors.white.withValues(alpha: 0.2),
        ),
      );
    } catch (e) {
      debugPrint('Video Init Error: $e');
    }

    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _videoController.dispose();
    _chewieController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.subject?.name ?? 'Course Details';
    final description = widget.subject?.description ??
        'No description available for this course.';
    final instructor = widget.subject?.instructor ?? 'Unknown Instructor';
    final department = widget.subject?.department ?? 'General';
    final code = widget.subject?.code ?? '';

    return Scaffold(
      extendBody: true,
      backgroundColor: const Color(0xFFD6DAF5),
      bottomNavigationBar: CustomBottomNav(
        currentIndex: 1,
        onTabSelected: (index) {
          if (index != 1) {
            Navigator.pop(context, index);
          }
        },
      ),
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverPersistentHeader(
              pinned: true,
              delegate: CommonAppHeader(),
            ),
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 24.h),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: AppStyles.h3Bold25.copyWith(
                              color: AppColors.primary900,
                              fontSize: 22.sp,
                              fontFamily: 'Montserrat',
                            ),
                          ),
                        ),
                        if (code.isNotEmpty)
                          Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 8.w, vertical: 4.h),
                            decoration: BoxDecoration(
                              color:
                                  AppColors.primary900.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                            child: Text(
                              code,
                              style: TextStyle(
                                color: AppColors.primary900,
                                fontWeight: FontWeight.bold,
                                fontSize: 12.sp,
                              ),
                            ),
                          ),
                      ],
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      'Instructor: $instructor',
                      style: AppStyles.pMedium16.copyWith(
                        color: Colors.grey[700],
                        fontSize: 14.sp,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      'Department: $department',
                      style: AppStyles.pMedium16.copyWith(
                        color: Colors.grey[700],
                        fontSize: 14.sp,
                      ),
                    ),
                    SizedBox(height: 16.h),

                    _buildVideoPlayerCard(),
                    SizedBox(height: 24.h),

                    Text(
                      'About This Course',
                      style: AppStyles.h3Bold25.copyWith(
                        color: AppColors.primary900,
                        fontSize: 18.sp,
                        fontFamily: 'Montserrat',
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      description,
                      style: TextStyle(
                        fontFamily: 'Montserrat',
                        fontSize: 14.sp,
                        color: const Color(0xFF0A0E29).withValues(alpha: 0.8),
                        height: 1.5,
                      ),
                    ),

                    SizedBox(height: 24.h),

                    // 💡 تم ضبط الـ Row هنا لضمان عدم ترحيل الزراير
                    _buildActionButtons(),

                    SizedBox(height: 12.h),

                    _buildCustomButton(
                      text: 'Test Yourself',
                      isFullWidth: true,
                      onTap: () {},
                    ),

                    SizedBox(height: 32.h),

                    // 💡 كارت الـ 10 دروس كاملة
                    _buildCourseCurriculum(),

                    SizedBox(height: 140.h),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVideoPlayerCard() => Container(
        width: double.infinity,
        height: 210.h,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12.r),
          color: Colors.black,
          boxShadow: const [
            BoxShadow(
                color: Colors.black26, blurRadius: 10, offset: Offset(0, 4))
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12.r),
          child: _chewieController != null &&
                  _chewieController!.videoPlayerController.value.isInitialized
              ? Chewie(controller: _chewieController!)
              : const Center(
                  child: CircularProgressIndicator(color: Colors.white)),
        ),
      );

  Widget _buildActionButtons() => Row(
        mainAxisAlignment: MainAxisAlignment.center, // لضمان التوسط
        children: [
          _buildCustomButton(text: 'Download Lecture', onTap: () {}),
          SizedBox(width: 8.w),
          _buildCustomButton(text: 'Download Section', onTap: () {}),
        ],
      );

  Widget _buildCustomButton(
      {required String text,
      required VoidCallback onTap,
      bool isFullWidth = false}) {
    final Widget buttonContent = Container(
      height: 34.h,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF1E2A7B), Color(0xFF0A0E29)],
        ),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(12.r),
          bottomRight: Radius.circular(12.r),
        ),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.25),
              offset: const Offset(0, 4),
              blurRadius: 10),
        ],
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: 'Montserrat',
          fontSize: 13.sp,
          fontWeight: FontWeight.w400,
          color: const Color(0xFFEAEDFA),
        ),
      ),
    );

    final Widget finalButton =
        ScaleClickable(onTap: onTap, child: buttonContent);

    return isFullWidth ? finalButton : Expanded(child: finalButton);
  }

  Widget _buildCourseCurriculum() {
    final courseName = widget.subject?.name ?? 'Course';
    final List<Map<String, String>> lessons = [
      {'title': 'Lec 1: Introduction to $courseName', 'time': '35 Min'},
      {'title': 'Lec 2: $courseName Basics Overview', 'time': '42 Min'},
      {'title': 'Lec 3: Fundamentals of $courseName', 'time': '34 Min'},
      {'title': 'Lec 4: Advanced Concepts', 'time': '50 Min'},
      {'title': 'Lec 5: Practical Applications', 'time': '48 Min'},
      {'title': 'Lec 6: Real-world Case Studies', 'time': '56 Min'},
    ];

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFAFAFA), Color(0xFFD6DAF5)],
        ),
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              offset: const Offset(0, 4),
              blurRadius: 15),
        ],
      ),
      child: Column(
        children: [
          Container(
            height: 34.h,
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF5B6CD7), Color(0xFF141C52)],
              ),
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Search',
                    style: TextStyle(
                        color: const Color(0xFFEAEDFA),
                        fontSize: 16.sp,
                        fontFamily: 'Montserrat')),
                Icon(Icons.search, color: const Color(0xFFEAEDFA), size: 18.w),
              ],
            ),
          ),
          SizedBox(height: 24.h),
          ListView.separated(
            shrinkWrap: true,
            padding: EdgeInsets.zero,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: lessons.length,
            separatorBuilder: (context, index) => SizedBox(height: 20.h),
            itemBuilder: (context, index) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  lessons[index]['title']!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontFamily: 'Montserrat',
                      fontWeight: FontWeight.w500,
                      fontSize: 16.sp,
                      color: const Color(0xFF0A0E29)),
                ),
                SizedBox(height: 4.h),
                Text(
                  lessons[index]['time']!,
                  style: TextStyle(
                      fontFamily: 'Montserrat',
                      fontSize: 12.sp,
                      color: const Color(0xFF0A0E29).withValues(alpha: 0.7)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
