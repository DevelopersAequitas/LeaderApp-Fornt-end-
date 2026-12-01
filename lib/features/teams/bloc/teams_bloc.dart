import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/repositories/teams_repository.dart';

import '../../../core/helpers/session_manager.dart';
import '../model/teams_model.dart';
import 'teams_event.dart';
import 'teams_state.dart';

/// Business Logic Component for managing Teams & Circles directory via Clean Architecture.
class TeamsBloc extends Bloc<TeamsEvent, TeamsState> {
  final TeamsRepository _teamsRepository;

  TeamsBloc({TeamsRepository? teamsRepository})
      : _teamsRepository = teamsRepository ?? TeamsRepositoryImpl(),
        super(const TeamsState()) {
    on<LoadTeamsData>(_onLoadTeamsData);
    on<SearchCirclesQueryChanged>(_onSearchCirclesQueryChanged);
    on<StatusCirclesFilterChanged>(_onStatusCirclesFilterChanged);
    on<IndustryCirclesFilterChanged>(_onIndustryCirclesFilterChanged);
  }

  Future<void> _onLoadTeamsData(LoadTeamsData event, Emitter<TeamsState> emit) async {
    if (state.allCircles.isEmpty) {
      emit(state.copyWith(isLoading: true, errorMessage: ''));
    }

    final session = SessionManager().currentSession;
    final permissions = SessionManager().permissions;
    final isSuper = SessionManager().isSuperAdmin;
    final isRestricted = !isSuper && !permissions.canAccessTeamsTab;

    final permissionModel = TeamsPermissionModel(
      role: session.customRoleLabel ?? session.role.label,
      isRestricted: isRestricted,
      requiredCapabilities: const ['Access Circles & Teams', 'Manage Circles Directory'],
    );

    if (isRestricted) {
      emit(
        state.copyWith(
          isLoading: false,
          permission: permissionModel,
          allCircles: const [],
          filteredCircles: const [],
        ),
      );
      return;
    }

    final activeCircle = event.selectedCircle ?? state.selectedCircle ?? '';

    try {
      final industriesResponse = await _teamsRepository.getIndustriesList();
      final circlesResponse = await _teamsRepository.getCircles();

      final allCircles = circlesResponse.data ?? const [];
      final filtered = _filterAndSortCircles(
        allCircles,
        state.searchQuery,
        state.selectedStatusFilter,
        state.selectedIndustryFilter,
        circleId: activeCircle,
      );

      final List<IndustryModel> rawIndustries = industriesResponse.data ?? [];
      final List<String> industriesSet = ['All Industries'];
      for (final ind in rawIndustries) {
        final name = ind.name.trim();
        if (name.isNotEmpty && !industriesSet.contains(name)) {
          industriesSet.add(name);
        }
      }

      // Also ensure all categories present on user's scoped circles are included
      for (final c in allCircles) {
        final cat = c.category.trim();
        if (cat.isNotEmpty && !industriesSet.contains(cat)) {
          industriesSet.add(cat);
        }
      }

      // If non-super admin (CD, CF, Chair), only keep industries present in their scoped circles
      if (!SessionManager().isSuperAdmin && allCircles.isNotEmpty) {
        final circleCategories = allCircles
            .map((c) => c.category.toLowerCase().trim())
            .where((c) => c.isNotEmpty)
            .toSet();

        industriesSet.retainWhere((ind) =>
            ind == 'All Industries' ||
            circleCategories.contains(ind.toLowerCase().trim()));
      }

      emit(
        state.copyWith(
          isLoading: false,
          permission: permissionModel,
          allCircles: allCircles,
          filteredCircles: filtered,
          selectedCircle: activeCircle,
          availableIndustries: industriesSet,
          industriesList: rawIndustries,
        ),
      );
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  void _onSearchCirclesQueryChanged(
    SearchCirclesQueryChanged event,
    Emitter<TeamsState> emit,
  ) {
    final filtered = _filterAndSortCircles(
      state.allCircles,
      event.query,
      state.selectedStatusFilter,
      state.selectedIndustryFilter,
    );
    emit(state.copyWith(searchQuery: event.query, filteredCircles: filtered));
  }

  void _onStatusCirclesFilterChanged(
    StatusCirclesFilterChanged event,
    Emitter<TeamsState> emit,
  ) {
    final filtered = _filterAndSortCircles(
      state.allCircles,
      state.searchQuery,
      event.status,
      state.selectedIndustryFilter,
    );
    emit(
      state.copyWith(
        selectedStatusFilter: event.status,
        filteredCircles: filtered,
      ),
    );
  }

  void _onIndustryCirclesFilterChanged(
    IndustryCirclesFilterChanged event,
    Emitter<TeamsState> emit,
  ) {
    final filtered = _filterAndSortCircles(
      state.allCircles,
      state.searchQuery,
      state.selectedStatusFilter,
      event.industry,
    );
    emit(
      state.copyWith(
        selectedIndustryFilter: event.industry,
        filteredCircles: filtered,
      ),
    );
  }

  List<CircleTeamModel> _filterAndSortCircles(
    List<CircleTeamModel> list,
    String query,
    String status,
    String industry, {
    String? circleId,
  }) {
    var result = list;

    // Honor the header circle switcher: when one specific circle is selected,
    // only that circle is listed. Empty means every circle in role scope.
    final scopedCircle = (circleId ?? state.selectedCircle ?? '').trim();
    if (scopedCircle.isNotEmpty) {
      result = result.where((c) => c.id.trim() == scopedCircle).toList();
    }

    if (query.trim().isNotEmpty) {
      final cleanQuery = query.toLowerCase().trim();
      final queryWords = cleanQuery
          .split(RegExp(r'\s+'))
          .where((w) => w.isNotEmpty)
          .toList();

      result = result.where((c) {
        final nameLower = c.name.toLowerCase();
        final catLower = c.category.toLowerCase();
        final locLower = c.location.toLowerCase();
        final founderLower = c.founderName.toLowerCase();
        final chairLower = c.chairName.toLowerCase();
        final directorLower = c.directorName.toLowerCase();
        final tagsLower = c.tags.map((t) => t.toLowerCase()).join(' ');
        final leadersLower = [
          ...c.chairs.map((ch) => ch.name.toLowerCase()),
          ...c.founders.map((f) => f.name.toLowerCase()),
          ...c.directors.map((d) => d.name.toLowerCase()),
        ].join(' ');

        // Compute acronym/initials (e.g. "ad" for Ahmedabad District, "ae" for Ahmedabad Events)
        final initials = c.name
            .split(RegExp(r'\s+'))
            .where((w) => w.isNotEmpty)
            .map((w) => w[0].toLowerCase())
            .join();

        // 1. Direct match on full lowercase query across all metadata and initials
        if (nameLower.contains(cleanQuery) ||
            catLower.contains(cleanQuery) ||
            locLower.contains(cleanQuery) ||
            founderLower.contains(cleanQuery) ||
            chairLower.contains(cleanQuery) ||
            directorLower.contains(cleanQuery) ||
            tagsLower.contains(cleanQuery) ||
            leadersLower.contains(cleanQuery) ||
            initials.contains(cleanQuery)) {
          return true;
        }

        // 2. Multi-word match: each word must match somewhere in the circle metadata
        if (queryWords.length > 1) {
          final searchable = '$nameLower $catLower $locLower $founderLower $chairLower $directorLower $tagsLower $leadersLower';
          return queryWords.every((w) => searchable.contains(w));
        }

        return false;
      }).toList();
    }

    if (status != 'All') {
      result = result
          .where((c) => c.status.toLowerCase().trim() == status.toLowerCase().trim())
          .toList();
    }

    if (industry != 'All Industries') {
      final cleanIndustry = industry.toLowerCase().trim();
      result = result
          .where((c) => c.category.toLowerCase().trim() == cleanIndustry)
          .toList();
    }

    return result;
  }
}
