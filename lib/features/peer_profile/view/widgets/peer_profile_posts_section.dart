import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/helpers/session_manager.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../peers/model/peer_model.dart';
import '../../bloc/peer_profile_bloc.dart';
import '../../bloc/peer_profile_event.dart';
import '../../bloc/peer_profile_state.dart';
import '../../model/peer_profile_model.dart';
import 'peer_post_card.dart';

/// Posts & creatives, always the last block of the peer profile. The page
/// scroll view asks the bloc for the next page when the user nears the end.
class PeerProfilePostsSection extends StatelessWidget {
  final PeerModel peer;
  final PeerProfileState state;

  const PeerProfilePostsSection({
    super.key,
    required this.peer,
    required this.state,
  });

  void _confirmDelete(BuildContext context, PeerPostModel post) {
    final peerId = peer.id.trim();
    if (peerId.isEmpty || post.id.isEmpty) return;
    final isCreative = post.isCreative;
    final label = isCreative ? 'creative' : 'post';

    showDialog<void>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Delete ${isCreative ? 'Creative' : 'Post'}'),
        content: Text(
          'Are you sure you want to delete this $label? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.danger,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(dialogCtx);
              final bloc = context.read<PeerProfileBloc>();
              if (isCreative) {
                bloc.add(
                    DeletePeerCreative(memberId: peerId, creativeId: post.id));
              } else {
                bloc.add(DeletePeerPost(memberId: peerId, postId: post.id));
              }
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary =
        isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final textMuted =
        isDark ? AppColor.darkTextTertiary : AppColor.lightTextMuted;
    final posts = state.details?.posts ?? const <PeerPostModel>[];

    // Only roles that manage peers may delete content.
    final canDelete = SessionManager().isSuperAdmin ||
        SessionManager().permissions.canAddEditPeer;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenMargin),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.feed_outlined,
                  size: 18, color: AppColor.primary),
              const SizedBox(width: 8),
              Text(
                'Posts & Creatives',
                style: AppTypography.titleSmall.copyWith(
                  color: textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (posts.isEmpty)
            EnterpriseSurfaceCard(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  'No posts or creatives shared yet.',
                  style: AppTypography.bodyMedium.copyWith(color: textMuted),
                ),
              ),
            )
          else
            for (final post in posts)
              PeerPostCard(
                key: ValueKey(post.id),
                post: post,
                peerName: peer.name,
                peerAvatarUrl: peer.avatarUrl,
                peerDesignation: peer.designation,
                peerCompany: peer.company,
                peerCategory: (peer.level4Category != null &&
                        peer.level4Category!.isNotEmpty)
                    ? peer.level4Category!
                    : peer.circle,
                onDelete:
                    canDelete ? () => _confirmDelete(context, post) : null,
              ),
          if (state.isLoadingMorePosts)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
