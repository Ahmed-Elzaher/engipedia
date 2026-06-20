import 'package:engipedia/core/di/dependency_injection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_styles.dart';
import '../../../core/utils/token_manager.dart';
import '../../../core/widgets/common_app_header.dart';
import '../../../core/widgets/scale_clickable.dart';
import '../data/post_model.dart';
import '../logic/hub_cubit.dart';
import '../logic/hub_state.dart';
import 'widgets/comment_dialog.dart';
import 'widgets/create_post_dialog.dart';
import 'widgets/post_card_widget.dart';
import 'widgets/study_groups_card_widget.dart';
import 'widgets/trending_card_widget.dart';

class HubScreen extends StatefulWidget {
  const HubScreen({super.key});

  @override
  State<HubScreen> createState() => _HubScreenState();
}

class _HubScreenState extends State<HubScreen> {
  // كاش محلي لحفظ البوستات عشان نضمن عدم اختفائها أو حدوث كراش عند تغير الحالات
  List<PostModel> _cachedPosts = [];

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (context) => getIt<HubCubit>()..getPosts(),
        child: Scaffold(
          extendBody: true,
          backgroundColor: AppColors.primary100,
          body: SafeArea(
            bottom: false,
            child: BlocConsumer<HubCubit, HubState>(
              listenWhen: (previous, current) =>
                  current is PostsLoaded ||
                  current is PostLiked ||
                  current is CommentedSuccessfully ||
                  current is PostCreatedSuccessfully ||
                  current is PostDeleted,
              listener: (context, state) {
                if (state is PostsLoaded) {
                  _cachedPosts = state.posts;
                } else if (state is PostCreatedSuccessfully) {
                  // Optimistically add the new post to the top of the list without full refresh
                  setState(() {
                    _cachedPosts.insert(0, state.post);
                  });
                } else if (state is CommentedSuccessfully ||
                    state is PostDeleted) {
                  // Refresh posts when a comment is added or post is deleted
                  context.read<HubCubit>().getPosts();
                }
                // Notice we ignore PostLiked here to avoid full list refresh (handled locally in PostCardWidget)
              },
              builder: (context, state) {
                if (state is PostsLoaded) {
                  _cachedPosts = state.posts;
                }

                return RefreshIndicator(
                  onRefresh: () async {
                    await context.read<HubCubit>().getPosts();
                  },
                  child: CustomScrollView(
                    physics: const BouncingScrollPhysics(),
                    slivers: [
                      // 1. الهيدر
                      SliverPersistentHeader(
                        pinned: true,
                        delegate: CommonAppHeader(),
                      ),

                      // 2. الجزء العلوي (Recent Activity + Filters + Share Update)
                      SliverPadding(
                        padding: EdgeInsets.symmetric(
                            horizontal: 24.w, vertical: 20.h),
                        sliver: SliverToBoxAdapter(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Recent Activity',
                                style: AppStyles.h3Bold25
                                    .copyWith(color: const Color(0xFF141C52)),
                              ),
                              SizedBox(height: 16.h),
                              _buildFilterButtons(),
                              SizedBox(height: 24.h),
                              _buildShareUpdateCard(context),
                            ],
                          ),
                        ),
                      ),

                      // 3. لستة البوستات
                      if (state is HubLoading && _cachedPosts.isEmpty)
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 40.h),
                            child: const Center(
                                child: CircularProgressIndicator()),
                          ),
                        )
                      else if (_cachedPosts.isNotEmpty)
                        SliverPadding(
                          padding: EdgeInsets.symmetric(horizontal: 24.w),
                          sliver: SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                final post = _cachedPosts[index];
                                return Padding(
                                  padding: EdgeInsets.only(bottom: 24.h),
                                  // 💡 هنا بنباصي الداتا للباراميتر post اللي صلحناه في الخطوة الأولى
                                  child: PostCardWidget(
                                    post: post,
                                    currentUserId:
                                        getIt<TokenManager>().getUserId(),
                                    onLike: () {
                                      context
                                          .read<HubCubit>()
                                          .likePost(post.id);
                                    },
                                    onComment: () {
                                      _showCommentDialog(context, post.id);
                                    },
                                    onDelete: () {
                                      context
                                          .read<HubCubit>()
                                          .deletePost(post.id);
                                    },
                                  ),
                                );
                              },
                              childCount: _cachedPosts.length,
                            ),
                          ),
                        )
                      else if (state is HubError && _cachedPosts.isEmpty)
                        SliverToBoxAdapter(
                          child: Center(child: Text(state.message)),
                        ),

                      // 4. قسم الـ Trending والـ Study Groups
                      SliverPadding(
                        padding: EdgeInsets.symmetric(horizontal: 24.w),
                        sliver: SliverToBoxAdapter(
                          child: Column(
                            children: [
                              SizedBox(height: 8.h),
                              const TrendingCardWidget(),
                              SizedBox(height: 24.h),
                              const StudyGroupsCardWidget(),
                            ],
                          ),
                        ),
                      ),

                      // 5. مسافة في آخر الصفحة عشان البار العائم
                      SliverToBoxAdapter(child: SizedBox(height: 140.h)),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      );

  void _showCommentDialog(BuildContext context, String postId) {
    showDialog(
      context: context,
      builder: (dialogContext) => BlocProvider.value(
        value: context.read<HubCubit>(),
        child: CommentDialog(postId: postId),
      ),
    );
  }

  void _showCreatePostDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => BlocProvider.value(
        value: context.read<HubCubit>(),
        child: const CreatePostDialog(),
      ),
    );
  }

  Widget _buildFilterButtons() => Row(
        children: [
          _buildFilterButton(
            title: 'All',
            gradientColors: const [Color(0xFF1E2A7B), Color(0xFF0A0E29)],
          ),
          SizedBox(width: 20.w),
          _buildFilterButton(
            title: 'My Dept',
            gradientColors: const [Color(0xFF5B6CD7), Color(0xFF141C52)],
          ),
        ],
      );

  Widget _buildFilterButton(
          {required String title, required List<Color> gradientColors}) =>
      Expanded(
        child: ScaleClickable(
          onTap: () {},
          child: Container(
            height: 34.h,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: gradientColors,
              ),
              borderRadius: BorderRadius.circular(16.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.25),
                  offset: const Offset(0, 4),
                  blurRadius: 4,
                ),
              ],
            ),
            child: Center(
              child: Text(
                title,
                style: TextStyle(
                  fontFamily: 'Montserrat',
                  fontWeight: FontWeight.w500,
                  fontSize: 14.sp,
                  color: const Color(0xFFEAEDFA),
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
        ),
      );

  Widget _buildShareUpdateCard(BuildContext context) => Container(
        width: double.infinity,
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFAFAFA), Color(0xFFD6DAF5)],
          ),
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.25),
              offset: const Offset(0, 4),
              blurRadius: 4,
            ),
            const BoxShadow(
              color: Color(0x111F2687),
              offset: Offset(0, 8),
              blurRadius: 32,
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 24.r,
                  backgroundColor: Colors.grey.shade300,
                  child: Icon(Icons.person, color: Colors.grey.shade600),
                ),
                SizedBox(width: 16.w),
                Expanded(
                  child: InkWell(
                    onTap: () => _showCreatePostDialog(context),
                    borderRadius: BorderRadius.circular(12.r),
                    child: Container(
                      height: 38.h,
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0xFFFAFAFA), Color(0xFFD6DAF5)],
                        ),
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(color: Colors.white, width: 1),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Share an update',
                          style: TextStyle(
                            fontFamily: 'Montserrat',
                            fontStyle: FontStyle.italic,
                            fontSize: 13.sp,
                            color: const Color(0xFF141C52),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 24.h),
            Row(
              children: [
                _buildShareAction(Icons.image_outlined, 'Image'),
                SizedBox(width: 16.w),
                _buildShareAction(Icons.attach_file_outlined, 'File'),
                const Spacer(),
                ScaleClickable(
                  onTap: () => _showCreatePostDialog(context),
                  child: Container(
                    width: 100.w,
                    height: 36.h,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFF5B6CD7), Color(0xFF141C52)],
                      ),
                      borderRadius: BorderRadius.circular(16.r),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.25),
                          offset: const Offset(0, 4),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                    child: Text(
                      'Post',
                      style: TextStyle(
                        fontFamily: 'Montserrat',
                        fontWeight: FontWeight.w500,
                        fontSize: 14.sp,
                        color: const Color(0xFFEAEDFA),
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );

  Widget _buildShareAction(IconData icon, String label) => ScaleClickable(
        onTap: () {},
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFF1349EC), size: 20.sp),
            SizedBox(width: 6.w),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Montserrat',
                fontWeight: FontWeight.w500,
                fontSize: 14.sp,
                color: const Color(0xFF141C52),
              ),
            ),
          ],
        ),
      );
}
