import 'package:flutter/material.dart';
import '../models/peer_identity.dart';
import '../theme/app_color.dart';
import 'initials_avatar.dart';

/// The one peer header used on every card (avatar, name, designation · company,
/// city · circle). Cards add their own trailing content around it.
class PeerIdentityTile extends StatelessWidget {
  final PeerIdentity identity;
  final double avatarRadius;
  final Widget? trailing;
  final bool showLivesScore;

  const PeerIdentityTile({
    super.key,
    required this.identity,
    this.avatarRadius = 20,
    this.trailing,
    this.showLivesScore = true,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary =
        isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final secondary =
        isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        InitialsAvatar(
          name: identity.name,
          imageUrl: identity.avatarUrl,
          radius: avatarRadius,
          backgroundColor: AppColor.primaryBlue,
          fontSize: avatarRadius * 0.6,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      identity.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: primary,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        height: 1.25,
                      ),
                    ),
                  ),
                  if (identity.isVerified) ...[
                    const SizedBox(width: 4),
                    const Icon(Icons.verified_rounded,
                        size: 14, color: AppColor.primaryBlue),
                  ],
                ],
              ),
              if (identity.headline.isNotEmpty)
                Text(
                  identity.headline,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: secondary, fontSize: 11.5, height: 1.3),
                ),
              if (identity.locationLine.isNotEmpty)
                Text(
                  identity.locationLine,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: secondary, fontSize: 11, height: 1.3),
                ),
              if (identity.level4Category.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 1),
                  child: Row(
                    children: [
                      const Icon(Icons.sell_outlined,
                          size: 10, color: AppColor.primaryBlue),
                      const SizedBox(width: 3),
                      Flexible(
                        child: Text(
                          identity.level4Category,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColor.primaryBlue,
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            height: 1.3,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        if (showLivesScore) ...[
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3.5),
            decoration: BoxDecoration(
              color: isDark ? AppColor.darkSurfaceSubtle : AppColor.lightSurfaceMuted,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: (isDark ? AppColor.darkBorder : AppColor.lightBorder)
                    .withValues(alpha: 0.8),
                width: 0.8,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.volunteer_activism_rounded,
                    size: 13, color: AppColor.primaryBlue),
                const SizedBox(width: 3),
                Text(
                  '${identity.livesImpacted}',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: AppColor.primaryBlue,
                  ),
                ),
              ],
            ),
          ),
        ],
        if (trailing != null) ...[const SizedBox(width: 6), trailing!],
      ],
    );
  }
}
