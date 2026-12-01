// ==============================================================================
// File: lib/features/peer_profile/view/peer_profile_view.dart
// Description: Founder-Level Peer Profile View (single scrolling page)
// Framework: Flutter | Architecture: MVP View Layer + BLoC
// ==============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/enums/user_role.dart';
import '../../../core/helpers/session_manager.dart';
import '../../../core/theme/app_color.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/widgets.dart';
import '../../peers/model/peer_model.dart';
import '../bloc/peer_profile_bloc.dart';
import '../bloc/peer_profile_event.dart';
import '../bloc/peer_profile_state.dart';
import '../model/peer_profile_model.dart';
import '../model/peer_profile_sections_model.dart';
import '../presenter/peer_profile_presenter.dart';
import 'widgets/edit_peer_bottom_sheet.dart';
import 'widgets/peer_profile_activity_section.dart';
import 'widgets/peer_profile_business_section.dart';
import 'widgets/peer_profile_collaborations_section.dart';
import 'widgets/peer_profile_hero_card.dart';
import 'widgets/peer_profile_leadership_section.dart';
import 'widgets/peer_profile_life_impact_section.dart';
import 'widgets/peer_profile_organization_section.dart';
import 'widgets/peer_profile_overview_section.dart';
import 'widgets/peer_profile_performance_section.dart';
import 'widgets/peer_profile_forms_section.dart';
import 'widgets/peer_profile_posts_section.dart';
import 'widgets/peer_profile_shimmer_skeleton.dart';

/// Screen component rendering the Founder-Level Peer Profile as one scrolling
/// page: header, counts, supporting sections, then posts.
class PeerProfileView extends StatelessWidget {
  final PeerModel peer;
  final PeerProfileBloc? bloc;

  const PeerProfileView({
    super.key,
    required this.peer,
    this.bloc,
  });

  @override
  Widget build(BuildContext context) {
    if (bloc != null) {
      return BlocProvider<PeerProfileBloc>.value(
        value: bloc!,
        child: _PeerProfileContent(initialPeer: peer),
      );
    }
    return BlocProvider<PeerProfileBloc>(
      create: (context) => PeerProfileBloc()..add(LoadPeerProfile(peer)),
      child: _PeerProfileContent(initialPeer: peer),
    );
  }
}

class _PeerProfileContent extends StatefulWidget {
  final PeerModel initialPeer;

  const _PeerProfileContent({required this.initialPeer});

  @override
  State<_PeerProfileContent> createState() => _PeerProfileContentState();
}

class _PeerProfileContentState extends State<_PeerProfileContent> {
  final ScrollController _scrollController = ScrollController();
  final Map<PeerProfileSection, GlobalKey> _sectionKeys = {
    for (final s in PeerProfileSection.values) s: GlobalKey(),
  };

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 600) {
      context.read<PeerProfileBloc>().add(const LoadMorePeerPosts());
    }
  }

  /// Jumps to a section of the single scrolling page.
  void _scrollTo(PeerProfileSection section) {
    final target = _sectionKeys[section]?.currentContext;
    if (target == null) return;
    Scrollable.ensureVisible(
      target,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
      alignment: 0.02,
    );
  }

  void _showEditPeerSheet(BuildContext context, PeerModel currentPeer) {
    EditPeerBottomSheet.show(
      context,
      peer: currentPeer,
      onUpdated: (updated) {
        context.read<PeerProfileBloc>().add(LoadPeerProfile(updated));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<PeerProfileBloc>();
    final session = SessionManager().currentSession;
    final canEdit = SessionManager().isSuperAdmin ||
        SessionManager().permissions.canAddEditPeer ||
        session.role == UserRole.countryDirector ||
        session.role == UserRole.circleFounder;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocListener<PeerProfileBloc, PeerProfileState>(
      listenWhen: (prev, curr) =>
          (prev.errorMessage != curr.errorMessage &&
              curr.errorMessage.isNotEmpty) ||
          (prev.successMessage != curr.successMessage &&
              curr.successMessage.isNotEmpty),
      listener: (context, state) {
        if (state.errorMessage.isNotEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage),
              backgroundColor: AppColors.danger,
            ),
          );
        } else if (state.successMessage.isNotEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.successMessage),
              backgroundColor: AppColors.success,
            ),
          );
        }
      },
      child: BlocBuilder<PeerProfileBloc, PeerProfileState>(
        builder: (context, state) {
          final displayPeer = state.peer ?? widget.initialPeer;
          final details = state.details;
          final visibleSections = details == null
              ? const <PeerProfileSection>[]
              : PeerProfilePresenter.resolveVisibleSections(
                  displayPeer,
                  details,
                );

          return Scaffold(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            appBar: CustomAppBar(
              title: displayPeer.name,
              subtitle: displayPeer.circle,
              showBackButton: true,
              actions: canEdit
                  ? [
                      IconButton(
                        icon: Icon(
                          Icons.edit_outlined,
                          color: isDark
                              ? AppColor.darkTextPrimary
                              : AppColor.lightTextPrimary,
                          size: 20,
                        ),
                        onPressed: () =>
                            _showEditPeerSheet(context, displayPeer),
                      ),
                    ]
                  : null,
            ),
            body: SafeArea(
              top: false,
              child: state.isLoading && details == null
                  ? const PeerProfileSkeleton()
                  : RefreshIndicator(
                      onRefresh: () async {
                        bloc.add(LoadPeerProfile(displayPeer));
                        await bloc.stream.firstWhere((s) => !s.isLoading);
                      },
                      child: CustomScrollView(
                        controller: _scrollController,
                        physics: const AlwaysScrollableScrollPhysics(),
                        slivers: [
                          // 1. Header: who this peer is and their standing.
                          SliverToBoxAdapter(
                            child: PeerProfileHeroCard(
                              peer: displayPeer,
                              details: details,
                            ),
                          ),
                          if (details != null) ...[
                            // 2. Counts strip (tappable, opens real history).
                            SliverToBoxAdapter(
                              child: Padding(
                                padding: const EdgeInsets.only(top: 12),
                                child: PeerProfileOverviewSection(
                                  peer: displayPeer,
                                  details: details,
                                  showPosts: false,
                                  onSelectSection: _scrollTo,
                                  onRefreshProfile: () =>
                                      bloc.add(LoadPeerProfile(displayPeer)),
                                ),
                              ),
                            ),
                            // 3. Supporting sections, one after another.
                            for (final section in visibleSections)
                              if (section != PeerProfileSection.overview)
                                SliverToBoxAdapter(
                                  child: KeyedSubtree(
                                    key: _sectionKeys[section],
                                    child: _SectionBlock(
                                      section: section,
                                      child: _buildSection(
                                        bloc,
                                        state,
                                        displayPeer,
                                        details,
                                        section,
                                      ),
                                    ),
                                  ),
                                ),
                            // 4. Posts last, paginated on scroll.
                            SliverToBoxAdapter(
                              child: Padding(
                                padding: const EdgeInsets.only(top: 20),
                                child: PeerProfilePostsSection(
                                  peer: displayPeer,
                                  state: state,
                                ),
                              ),
                            ),
                          ],
                          const SliverToBoxAdapter(child: SizedBox(height: 32)),
                        ],
                      ),
                    ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSection(
    PeerProfileBloc bloc,
    PeerProfileState state,
    PeerModel displayPeer,
    PeerProfileDetailModel details,
    PeerProfileSection section,
  ) {
    void refreshProfile() => bloc.add(LoadPeerProfile(displayPeer));

    switch (section) {
      case PeerProfileSection.overview:
        return const SizedBox.shrink();
      case PeerProfileSection.business:
        return PeerProfileBusinessSection(
          business: details.business ??
              PeerBusinessInfoModel(
                companyName: displayPeer.company,
                designation: displayPeer.designation ?? '',
                industry: displayPeer.industry ?? '',
                level4Category: displayPeer.level4Category ?? '',
                shortBio: details.bio,
                industryTags: details.tags,
              ),
          fallbackBio: details.bio,
          fallbackTags: details.tags,
        );
      case PeerProfileSection.organization:
        return PeerProfileOrganizationSection(
          organization: details.organization ??
              PeerOrganizationInfoModel(
                city: displayPeer.location,
                primaryCircleName: displayPeer.circle,
                membershipStatus: displayPeer.status,
                joiningDate: details.joinedDate,
              ),
        );
      case PeerProfileSection.leadership:
        return PeerProfileLeadershipSection(
          leadership: details.leadership ?? const PeerLeadershipHistoryModel(),
        );
      case PeerProfileSection.collaborations:
        return PeerProfileCollaborationsSection(
          peer: displayPeer,
          details: details,
          collaborations: details.collaborationsInfo ??
              PeerCollaborationGrowthModel(
                dealsGivenCount: 0,
                dealsReceivedCount: 0,
                dealsTotalValueFormatted: details.dealsClosed,
                referralsGivenCount: details.referralsGiven,
                referralsReceivedCount: details.referralsReceived,
                collaborationAsksCount: details.collaborationsCount,
                introducedPeersCount: details.introducedPeersCount,
              ),
        );
      case PeerProfileSection.lifeImpact:
        return PeerProfileLifeImpactSection(
          lifeImpact: details.lifeImpact ??
              PeerLifeImpactSummaryModel(
                total: details.impactCount,
                approvedCount: details.impactCount,
                totalLivesImpacted: details.impactCount,
              ),
          activeFilter: state.impactStatusFilter,
          onFilterChanged: (status) =>
              bloc.add(FilterPeerProfileImpacts(status)),
          onRefreshProfile: refreshProfile,
        );
      case PeerProfileSection.performance:
        return PeerProfilePerformanceSection(
          peer: displayPeer,
          details: details,
          performance: details.performance ??
              PeerPerformanceInfoModel(
                p2pMeetingsCount: details.p2pSessions,
                testimonialsReceivedCount: details.testimonials.length,
                postsCount: details.posts.length,
              ),
        );
      case PeerProfileSection.forms:
        return PeerProfileFormsSection(forms: details.formsSummary);
      case PeerProfileSection.activity:
        return PeerProfileActivitySection(
          peer: displayPeer,
          details: details,
          timeline: details.timeline,
          activities: details.activities,
          onRefreshProfile: refreshProfile,
        );
    }
  }
}

/// Section heading shown above each block of the single scrolling profile page.
class _SectionBlock extends StatelessWidget {
  final PeerProfileSection section;
  final Widget child;

  const _SectionBlock({required this.section, required this.child});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary =
        isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Row(
              children: [
                Icon(section.icon, size: 18, color: AppColor.primary),
                const SizedBox(width: 8),
                Text(
                  section.label,
                  style: AppTypography.titleSmall.copyWith(
                    color: textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          child,
        ],
      ),
    );
  }
}
