import 'package:flutter/material.dart';
import '../../peers/model/peer_model.dart';
import '../model/peer_profile_model.dart';
import '../presenter/peer_profile_presenter.dart';

@immutable
class PeerProfileState {
  final bool isLoading;
  final PeerModel? peer;
  final PeerProfileDetailModel? details;
  final int activeSubTab;
  final PeerProfileSection activeSection;
  final String? impactStatusFilter;
  final String errorMessage;
  final bool isDeleting;
  final String successMessage;
  final int postsPage;
  final bool hasMorePosts;
  final bool isLoadingMorePosts;

  const PeerProfileState({
    this.isLoading = false,
    this.peer,
    this.details,
    this.activeSubTab = 0,
    this.activeSection = PeerProfileSection.overview,
    this.impactStatusFilter,
    this.errorMessage = '',
    this.isDeleting = false,
    this.successMessage = '',
    this.postsPage = 1,
    this.hasMorePosts = false,
    this.isLoadingMorePosts = false,
  });

  PeerProfileState copyWith({
    bool? isLoading,
    PeerModel? peer,
    PeerProfileDetailModel? details,
    int? activeSubTab,
    PeerProfileSection? activeSection,
    String? impactStatusFilter,
    bool clearImpactStatusFilter = false,
    String? errorMessage,
    bool? isDeleting,
    String? successMessage,
    int? postsPage,
    bool? hasMorePosts,
    bool? isLoadingMorePosts,
  }) {
    return PeerProfileState(
      isLoading: isLoading ?? this.isLoading,
      peer: peer ?? this.peer,
      details: details ?? this.details,
      activeSubTab: activeSubTab ?? this.activeSubTab,
      activeSection: activeSection ?? this.activeSection,
      impactStatusFilter: clearImpactStatusFilter
          ? null
          : (impactStatusFilter ?? this.impactStatusFilter),
      errorMessage: errorMessage ?? this.errorMessage,
      isDeleting: isDeleting ?? this.isDeleting,
      successMessage: successMessage ?? this.successMessage,
      postsPage: postsPage ?? this.postsPage,
      hasMorePosts: hasMorePosts ?? this.hasMorePosts,
      isLoadingMorePosts: isLoadingMorePosts ?? this.isLoadingMorePosts,
    );
  }
}
