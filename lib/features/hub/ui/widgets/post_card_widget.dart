import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/utils/app_styles.dart';
import '../../data/post_model.dart';

class PostCardWidget extends StatefulWidget {
  const PostCardWidget({
    required this.post,
    super.key,
    this.currentUserId,
    this.onLike,
    this.onComment,
    this.onShare,
    this.onDelete,
  });

  final PostModel post;
  final String? currentUserId;
  final VoidCallback? onLike;
  final VoidCallback? onComment;
  final VoidCallback? onShare;
  final VoidCallback? onDelete;

  @override
  State<PostCardWidget> createState() => _PostCardWidgetState();
}

class _PostCardWidgetState extends State<PostCardWidget> {
  late int _likesCount;
  bool _isLiked = false;

  @override
  void initState() {
    super.initState();
    _likesCount = widget.post.likes;
  }

  @override
  void didUpdateWidget(PostCardWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.post.id != widget.post.id) {
      _likesCount = widget.post.likes;
      _isLiked = false;
    }
  }

  void _handleLike() {
    setState(() {
      if (_isLiked) {
        _likesCount -= 1;
        _isLiked = false;
      } else {
        _likesCount += 1;
        _isLiked = true;
      }
    });
    widget.onLike?.call();
  }

  @override
  Widget build(BuildContext context) {
    final timeAgo = widget.post.createdAt.isNotEmpty
        ? widget.post.createdAt.split('T').first
        : 'Just now';

    return Container(
      width: 345.w,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: const [
          BoxShadow(
            color: Color(0x40000000),
            offset: Offset(0, 4),
            blurRadius: 4,
          ),
          BoxShadow(
            color: Color(0x121F2687),
            offset: Offset(0, 8),
            blurRadius: 32,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16.r),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFFAFAFA), Color(0xFFD6DAF5)],
              ),
              border: Border.all(
                color: const Color(0xFFEAEDFA),
                width: 1,
              ),
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. User Info Header
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 40.w,
                      height: 40.w,
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        border: Border.all(
                            color: const Color(0xFFEAEDFA), width: 2),
                        shape: BoxShape.circle,
                      ),
                      child: CircleAvatar(
                        backgroundColor: Colors.grey.shade300,
                        child: Icon(Icons.person, color: Colors.grey.shade600),
                      ),
                    ),
                    SizedBox(width: 16.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.post.authorName,
                            style: AppStyles.pMedium16.copyWith(
                              color: const Color(0xFF0A0E29),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 8.h),
                          Text(
                            'General • $timeAgo',
                            style: TextStyle(
                              fontFamily: 'Montserrat',
                              fontStyle: FontStyle.italic,
                              fontSize: 13.sp,
                              color: const Color(0xFF141C52)
                                  .withValues(alpha: 0.6),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (widget.currentUserId != null &&
                        widget.currentUserId == widget.post.authorId)
                      IconButton(
                        icon:
                            const Icon(Icons.delete_outline, color: Colors.red),
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text('Delete Post'),
                              content: const Text(
                                  'Are you sure you want to delete this post?'),
                              actions: [
                                TextButton(
                                    onPressed: () => Navigator.pop(ctx),
                                    child: const Text('Cancel')),
                                TextButton(
                                  onPressed: () {
                                    Navigator.pop(ctx);
                                    widget.onDelete?.call();
                                  },
                                  child: const Text('Delete',
                                      style: TextStyle(color: Colors.red)),
                                ),
                              ],
                            ),
                          );
                        },
                      )
                    else
                      Icon(Icons.more_horiz,
                          color:
                              const Color(0xFF0A0E29).withValues(alpha: 0.4)),
                  ],
                ),

                SizedBox(height: 24.h),

                // 2. Post Title (if exists or use content logic)
                if (widget.post.title.isNotEmpty) ...[
                  Text(
                    widget.post.title,
                    style: AppStyles.pMedium16.copyWith(
                      color: const Color(0xFF0A0E29),
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      height: 1.5,
                    ),
                  ),
                  SizedBox(height: 8.h),
                ],

                // 2. Post Content
                Text(
                  widget.post.content,
                  style: AppStyles.pMedium16.copyWith(
                    color: const Color(0xFF141C52),
                    fontSize: 15.sp,
                    height: 1.5,
                  ),
                ),

                SizedBox(height: 16.h),

                // 3. Attached Image/Card
                if (widget.post.imageUrl != null &&
                    widget.post.imageUrl!.isNotEmpty)
                  Container(
                    width: double.infinity,
                    height: 169.h,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAEDFA),
                      borderRadius: BorderRadius.circular(16.r),
                      image: DecorationImage(
                        image: NetworkImage(widget.post.imageUrl!),
                        fit: BoxFit.cover,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          offset: const Offset(0, 4),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                  ),

                SizedBox(height: 24.h),
                const Divider(height: 1, color: Color(0xFFEAEDFA)),
                SizedBox(height: 16.h),

                // 4. Action Buttons (Like, Comment, Share)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildInteractionButton(
                      _isLiked ? Icons.favorite : Icons.favorite_border,
                      '$_likesCount',
                      _handleLike,
                      iconColor:
                          _isLiked ? Colors.red : const Color(0xFF1349EC),
                    ),
                    _buildInteractionButton(Icons.chat_bubble_outline,
                        '${widget.post.comments.length}', widget.onComment),
                    _buildInteractionButton(
                        Icons.share_outlined, 'Share', widget.onShare),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInteractionButton(
          IconData icon, String label, VoidCallback? onTap,
          {Color? iconColor}) =>
      InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8.r),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 4.h),
          child: Row(
            children: [
              Icon(icon,
                  color: iconColor ?? const Color(0xFF1349EC), size: 22.sp),
              SizedBox(width: 8.w),
              Text(
                label,
                style: AppStyles.pMedium16.copyWith(
                  color: const Color(0xFF0A0E29),
                  fontSize: 14.sp,
                ),
              ),
            ],
          ),
        ),
      );
}
