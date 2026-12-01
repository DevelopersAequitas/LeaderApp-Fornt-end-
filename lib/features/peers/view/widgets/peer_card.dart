import 'package:leaderapp/core/models/peer_identity.dart';
import 'package:leaderapp/core/widgets/peer_identity_tile.dart';
import 'package:flutter/material.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/app_color.dart';
import '../../model/peer_model.dart';

/// Standard Peer Card matching the Peers Global Unity app design and theme:
/// - Clean white surface (`AppColor.lightSurface`) with `AppColor.lightBorder`
/// - Left: 38px Avatar (`AppColor.primaryBlue`)
/// - Center:
///   1. Peer Profile Name (Uppercase, `FontWeight.w500`) + Verified Badge
///   2. City / Location with `Icons.location_on_rounded`
///   3. Designation · Company with `Icons.business_center_rounded`
///   4. Category (Level 4 Specialization) rendered in `AppColor.brandGradient` via `ShaderMask`
/// - Right: Main count badge (`impactCount` + optional active sort count) in theme colors only.
///   Full detailed breakdowns are shown when tapping into `PeerProfileView`.
class PeerCard extends StatelessWidget {
  final PeerModel peer;
  final String? selectedSort;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? margin;
  final bool showBorder;

  const PeerCard({
    super.key,
    required this.peer,
    this.selectedSort,
    this.onTap,
    this.margin,
    this.showBorder = true,
  });

  @override
  Widget build(BuildContext context) {
    final displayCategory = peer.level4Category != null &&
            peer.level4Category!.trim().isNotEmpty
        ? peer.level4Category!.trim()
        : (peer.tags.isNotEmpty ? peer.tags : (peer.industry ?? ''));

    String? secondaryMainCount;
    if (selectedSort == 'Deals' &&
        peer.dealsFormatted.isNotEmpty &&
        peer.dealsFormatted != '₹0') {
      secondaryMainCount = peer.dealsFormatted;
    } else if (selectedSort == 'Coins' && peer.coins > 0) {
      secondaryMainCount = '${peer.coins} Coins';
    } else if (selectedSort == 'Attendance' && peer.attendance.isNotEmpty) {
      secondaryMainCount = peer.attendance;
    }

    return Container(
      margin:
          margin ?? const EdgeInsets.symmetric(horizontal: 16, vertical: 4.5),
      decoration: BoxDecoration(
        color: showBorder ? AppColor.lightSurface : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        border: showBorder ? Border.all(color: AppColor.lightBorder) : null,
        boxShadow: showBorder
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.02),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap ??
              () {
                Navigator.of(context).pushNamed(
                  AppRoutes.peerProfile,
                  arguments: peer,
                );
              },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1 & 2. Shared peer identity (avatar, name, designation · company, city · circle)
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      PeerIdentityTile(
                        identity: PeerIdentity.from(
                          id: peer.id,
                          name: peer.name,
                          avatarUrl: peer.avatarUrl,
                          designation: peer.designation,
                          company: peer.company,
                          city: peer.location,
                          circleName: peer.circle,
                          isVerified: peer.isVerified,
                        ),
                        avatarRadius: 19,
                      ),
                      // Row 4: Brand Gradient Category Text (No box, matching Peers Global Unity)
                      if (displayCategory.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        ShaderMask(
                          shaderCallback: (bounds) =>
                              AppColor.brandGradient.createShader(
                            Rect.fromLTWH(0, 0, bounds.width, bounds.height),
                          ),
                          blendMode: BlendMode.srcIn,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.sell_outlined,
                                size: 9.0,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 3),
                              Flexible(
                                child: Text(
                                  displayCategory,
                                  style: const TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.white,
                                    height: 1.2,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                // 3. Right Column: Main Counts Only (Theme-aligned)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3.5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColor.lightSurfaceMuted,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: AppColor.lightBorder.withValues(alpha: 0.8),
                          width: 0.8,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.person_rounded,
                            size: 13,
                            color: AppColor.primaryBlue,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            '${peer.impactCount}',
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w500,
                              color: AppColor.primaryBlue,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (secondaryMainCount != null) ...[
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColor.badgeBlueBg,
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Text(
                          secondaryMainCount,
                          style: const TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w500,
                            color: AppColor.primaryBlue,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
