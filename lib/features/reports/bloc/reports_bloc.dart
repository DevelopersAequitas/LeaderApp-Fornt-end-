import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/helpers/session_manager.dart';
import '../../../data/repositories/reports_repository.dart';
import '../../../data/repositories/teams_repository.dart';
import '../model/report_model.dart';
import 'reports_event.dart';
import 'reports_state.dart';

/// Business Logic Component for managing leadership report creations, history, analytics and PDF exports.
class ReportsBloc extends Bloc<ReportsEvent, ReportsState> {
  final ReportsRepository _reportsRepository;
  final TeamsRepository _teamsRepository;
  final Map<String, String> _circleNameToId = {};

  ReportsBloc({
    ReportsRepository? reportsRepository,
    TeamsRepository? teamsRepository,
  })  : _reportsRepository = reportsRepository ?? ReportsRepositoryImpl(),
        _teamsRepository = teamsRepository ?? TeamsRepositoryImpl(),
        super(const ReportsState()) {
    on<LoadReports>(_onLoadReports);
    on<FilterReportsByType>(_onFilterReportsByType);
    on<FilterReportsByStatus>(_onFilterReportsByStatus);
    on<ToggleReportSubTab>(_onToggleReportSubTab);
    on<ChangeReportType>(_onChangeReportType);
    on<ChangeSelectedCircle>(_onChangeSelectedCircle);
    on<ReportPeriodChanged>(_onReportPeriodChanged);
    on<ReportContentChanged>(_onReportContentChanged);
    on<ReportHighlightsChanged>(_onReportHighlightsChanged);
    on<ReportChallengesChanged>(_onReportChallengesChanged);
    on<ReportActionItemsChanged>(_onReportActionItemsChanged);
    on<ReportAttendanceChanged>(_onReportAttendanceChanged);
    on<ReportDealsValueChanged>(_onReportDealsValueChanged);
    on<ReportRevenueChanged>(_onReportRevenueChanged);
    on<TogglePeersScopeMode>(_onTogglePeersScopeMode);
    on<ToggleSelectAllPeers>(_onToggleSelectAllPeers);
    on<ToggleSelectPeer>(_onToggleSelectPeer);
    on<ToggleActivitiesScopeMode>(_onToggleActivitiesScopeMode);
    on<ToggleSelectAllActivities>(_onToggleSelectAllActivities);
    on<ToggleSelectActivity>(_onToggleSelectActivity);
    on<ToggleIncludePeerWithActivities>(_onToggleIncludePeerWithActivities);
    on<LoadCirclePeersForReport>(_onLoadCirclePeersForReport);
    on<SubmitReportForm>(_onSubmitReportForm);
    on<FetchReportDetails>(_onFetchReportDetails);
    on<DownloadReportPdf>(_onDownloadReportPdf);
  }

  /// Returns a user-facing message when submitting must be blocked because the
  /// Peer roster would be incomplete, otherwise `null`.
  ///
  /// With "All Circles" selected the roster for the leader's whole authorised
  /// scope is not loaded by the app yet (the roster endpoint is per Circle), so
  /// attaching "0 peers" would silently produce an incomplete report. See
  /// `documents/audit/LEADER_APP_ARCHITECTURE_PROPOSALS.md` §2 for the required
  /// backend support.
  static String? rosterSubmitBlocker({
    required bool isAllCircles,
    required bool includeRoster,
    required int rosterCount,
  }) {
    if (includeRoster && isAllCircles && rosterCount == 0) {
      return 'The Peer roster for "All Circles" is not available yet, so this '
          'report was not submitted with an incomplete roster. Select a '
          'specific Circle, or turn off "Peer with activities breakdown".';
    }
    return null;
  }

  static bool _isValidUuid(String? str) {
    if (str == null || str.isEmpty) return false;
    final uuidRegex = RegExp(
      r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
    );
    return uuidRegex.hasMatch(str.trim());
  }

  String _resolveCircleId(String? circleNameOrId) {
    if (circleNameOrId == null || circleNameOrId.isEmpty) return '';
    if (_isValidUuid(circleNameOrId)) return circleNameOrId.trim();
    return _circleNameToId[circleNameOrId] ?? '';
  }

  /// Circle names in this leader's scope, in backend order.
  final List<String> _scopedCircleNames = [];

  /// Loads the scoped circles once and caches the name -> id map. The circles
  /// endpoint can be slow, so a failed attempt is retried once; without ids
  /// the report roster cannot load its peers.
  Future<List<String>> _ensureCircleMap() async {
    if (_scopedCircleNames.isNotEmpty) return List<String>.from(_scopedCircleNames);
    for (var attempt = 0; attempt < 2; attempt++) {
      try {
        final res = await _teamsRepository.getCircles();
        final circles = res.data;
        if (res.success && circles != null && circles.isNotEmpty) {
          for (final c in circles) {
            if (c.name.isNotEmpty && _isValidUuid(c.id)) {
              _circleNameToId[c.name] = c.id.trim();
              _scopedCircleNames.add(c.name);
            }
          }
          return List<String>.from(_scopedCircleNames);
        }
      } catch (_) {
        // Retry once, then fall back to the session's circle names.
      }
    }
    return const <String>[];
  }

  static String _defaultPeriod() {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    final now = DateTime.now();
    return '${months[now.month - 1]} ${now.year}';
  }

  Future<void> _onLoadReports(
    LoadReports event,
    Emitter<ReportsState> emit,
  ) async {
    if (state.submittedReports.isEmpty) {
      emit(state.copyWith(isLoading: true, errorMessage: ''));
    }

    final isSuperAdmin = SessionManager().isSuperAdmin;
    final activeCircle = event.selectedCircle ?? state.selectedCircle ?? '';

    // Retrieve available circles for this user's scope (cached after first load)
    List<String> circlesList = List<String>.from(state.availableCircles);
    final scopedCircleNames = await _ensureCircleMap();
    if (scopedCircleNames.isNotEmpty) {
      circlesList = scopedCircleNames;
    }

    if (circlesList.isEmpty) {
      final sessionCircles = SessionManager().currentSession.managedCircles;
      if (sessionCircles.isNotEmpty) {
        circlesList = List<String>.from(sessionCircles);
      }
    }

    // Super Admin and any leader with several Circles (e.g. a DED's district) can
    // review reports across their whole scope; the backend limits what they see.
    circlesList.remove('All Circles');
    final canViewAllCircles = isSuperAdmin || circlesList.length > 1;
    if (canViewAllCircles) {
      circlesList.insert(0, 'All Circles');
    }

    final String resolvedCircleName;
    if (canViewAllCircles &&
        state.circleName.isEmpty &&
        (activeCircle.isEmpty || activeCircle == 'All Circles')) {
      resolvedCircleName = 'All Circles';
    } else {
      resolvedCircleName = state.circleName.isNotEmpty
          ? state.circleName
          : (activeCircle.isNotEmpty
              ? (_circleNameToId.entries
                      .where((e) => e.value == activeCircle)
                      .map((e) => e.key)
                      .firstOrNull ??
                  (circlesList.isNotEmpty ? circlesList.first : ''))
              : (circlesList.isNotEmpty ? circlesList.first : ''));
    }

    final resolvedCircleId = (resolvedCircleName == 'All Circles' || resolvedCircleName.isEmpty)
        ? ''
        : _resolveCircleId(resolvedCircleName.isNotEmpty ? resolvedCircleName : activeCircle);

    final currentPeriod = state.period.isNotEmpty ? state.period : _defaultPeriod();

    try {
      final reportsResponse = await _reportsRepository.getReports(
        circleId: resolvedCircleId.isNotEmpty ? resolvedCircleId : null,
        reportType: event.reportType ?? state.filterType,
        status: event.status ?? state.filterStatus,
        districtId: event.districtId,
      );

      final reportsList = (reportsResponse.data ?? const <ReportModel>[])
          .where((r) => !ReportModel.isDummyReport(r))
          .toList();

      // ReportsTrendCard is preserved for the future Attendance Trend chart
      // feature (store listing requirement), but is currently unmounted while
      // the backend returns empty trend data (`data: []`). Skip the unused
      // `getAttendanceTrend` network call and never synthesize fallback points.
      const List<ReportsChartPoint> trendList = <ReportsChartPoint>[];

      emit(
        state.copyWith(
          isLoading: false,
          submittedReports: reportsList,
          attendanceTrend: trendList,
          selectedCircle: activeCircle,
          availableCircles: circlesList,
          circleName: resolvedCircleName,
          selectedCircleId: resolvedCircleId,
          period: currentPeriod,
        ),
      );

      // Automatically fetch circle peers for report roster
      if (resolvedCircleId.isNotEmpty) {
        add(LoadCirclePeersForReport(resolvedCircleId));
      }
    } catch (e) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: e.toString(),
          availableCircles: circlesList,
          circleName: resolvedCircleName,
          selectedCircleId: resolvedCircleId,
          period: currentPeriod,
        ),
      );
      // The roster does not depend on the reports list; still load it.
      if (resolvedCircleId.isNotEmpty) {
        add(LoadCirclePeersForReport(resolvedCircleId));
      }
    }
  }

  Future<void> _onFilterReportsByType(
    FilterReportsByType event,
    Emitter<ReportsState> emit,
  ) async {
    emit(state.copyWith(filterType: event.reportType, isLoading: true));
    try {
      final res = await _reportsRepository.getReports(
        circleId: state.selectedCircleId,
        reportType: event.reportType,
        status: state.filterStatus,
      );
      final list = (res.data ?? const <ReportModel>[])
          .where((r) => !ReportModel.isDummyReport(r))
          .toList();
      emit(state.copyWith(
        isLoading: false,
        submittedReports: list,
      ));
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  Future<void> _onFilterReportsByStatus(
    FilterReportsByStatus event,
    Emitter<ReportsState> emit,
  ) async {
    emit(state.copyWith(filterStatus: event.status, isLoading: true));
    try {
      final res = await _reportsRepository.getReports(
        circleId: state.selectedCircleId,
        reportType: state.filterType,
        status: event.status,
      );
      final list = (res.data ?? const <ReportModel>[])
          .where((r) => !ReportModel.isDummyReport(r))
          .toList();
      emit(state.copyWith(
        isLoading: false,
        submittedReports: list,
      ));
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  void _onToggleReportSubTab(
    ToggleReportSubTab event,
    Emitter<ReportsState> emit,
  ) {
    emit(state.copyWith(activeSubTab: event.index, isSuccess: false));
  }

  void _onChangeReportType(ChangeReportType event, Emitter<ReportsState> emit) {
    emit(state.copyWith(selectedType: event.type));
  }

  Future<void> _onChangeSelectedCircle(
    ChangeSelectedCircle event,
    Emitter<ReportsState> emit,
  ) async {
    final isAll = event.circleName == 'All Circles';
    var circleId = isAll ? '' : (event.circleId ?? _resolveCircleId(event.circleName));
    // The first circles fetch may have timed out; try again so the roster can load.
    if (!isAll && circleId.isEmpty) {
      await _ensureCircleMap();
      circleId = _resolveCircleId(event.circleName);
    }
    emit(state.copyWith(
      circleName: event.circleName,
      selectedCircleId: circleId,
      // Never show the previous Circle's roster under a new selection.
      availableCirclePeers: const [],
      selectedPeerIds: const {},
    ));
    // LoadReports also loads this Circle's roster once the reports list returns.
    add(LoadReports(selectedCircle: event.circleName));
  }

  void _onReportPeriodChanged(ReportPeriodChanged event, Emitter<ReportsState> emit) {
    emit(state.copyWith(period: event.period));
  }

  void _onReportContentChanged(
    ReportContentChanged event,
    Emitter<ReportsState> emit,
  ) {
    emit(state.copyWith(reportContent: event.content, errorMessage: ''));
  }

  void _onReportHighlightsChanged(
    ReportHighlightsChanged event,
    Emitter<ReportsState> emit,
  ) {
    emit(state.copyWith(highlights: event.highlights));
  }

  void _onReportChallengesChanged(
    ReportChallengesChanged event,
    Emitter<ReportsState> emit,
  ) {
    emit(state.copyWith(challengesFaced: event.challenges));
  }

  void _onReportActionItemsChanged(
    ReportActionItemsChanged event,
    Emitter<ReportsState> emit,
  ) {
    emit(state.copyWith(actionItems: event.actionItems));
  }

  void _onReportAttendanceChanged(
    ReportAttendanceChanged event,
    Emitter<ReportsState> emit,
  ) {
    emit(state.copyWith(attendancePercentage: event.attendance));
  }

  void _onReportDealsValueChanged(
    ReportDealsValueChanged event,
    Emitter<ReportsState> emit,
  ) {
    emit(state.copyWith(dealsClosedValue: event.dealsValue));
  }

  void _onReportRevenueChanged(
    ReportRevenueChanged event,
    Emitter<ReportsState> emit,
  ) {
    emit(state.copyWith(totalRevenue: event.revenue));
  }

  void _onTogglePeersScopeMode(
    TogglePeersScopeMode event,
    Emitter<ReportsState> emit,
  ) {
    emit(state.copyWith(peersScopeMode: event.mode));
  }

  void _onToggleSelectAllPeers(
    ToggleSelectAllPeers event,
    Emitter<ReportsState> emit,
  ) {
    if (event.selectAll) {
      final allIds = state.availableCirclePeers
          .map((p) => p.peerId)
          .where((id) => id.isNotEmpty)
          .toSet();
      emit(state.copyWith(selectedPeerIds: allIds));
    } else {
      emit(state.copyWith(selectedPeerIds: const <String>{}));
    }
  }

  void _onToggleSelectPeer(
    ToggleSelectPeer event,
    Emitter<ReportsState> emit,
  ) {
    final nextIds = Set<String>.from(state.selectedPeerIds);
    if (nextIds.contains(event.peerId)) {
      nextIds.remove(event.peerId);
    } else {
      nextIds.add(event.peerId);
    }
    emit(state.copyWith(selectedPeerIds: nextIds));
  }

  void _onToggleActivitiesScopeMode(
    ToggleActivitiesScopeMode event,
    Emitter<ReportsState> emit,
  ) {
    emit(state.copyWith(activitiesScopeMode: event.mode));
  }

  void _onToggleSelectAllActivities(
    ToggleSelectAllActivities event,
    Emitter<ReportsState> emit,
  ) {
    const allKeys = {
      'p2p_meetings',
      'referrals',
      'deals_closed',
      'testimonials',
      'visitor_registrations',
      'attendance',
    };
    if (event.selectAll) {
      emit(state.copyWith(selectedActivityKeys: allKeys));
    } else {
      emit(state.copyWith(selectedActivityKeys: const <String>{}));
    }
  }

  void _onToggleSelectActivity(
    ToggleSelectActivity event,
    Emitter<ReportsState> emit,
  ) {
    final nextKeys = Set<String>.from(state.selectedActivityKeys);
    if (nextKeys.contains(event.activityKey)) {
      nextKeys.remove(event.activityKey);
    } else {
      nextKeys.add(event.activityKey);
    }
    emit(state.copyWith(selectedActivityKeys: nextKeys));
  }

  void _onToggleIncludePeerWithActivities(
    ToggleIncludePeerWithActivities event,
    Emitter<ReportsState> emit,
  ) {
    emit(state.copyWith(includePeerWithActivities: event.include));
  }

  Future<void> _onLoadCirclePeersForReport(
    LoadCirclePeersForReport event,
    Emitter<ReportsState> emit,
  ) async {
    if (event.circleId.isEmpty) return;
    emit(state.copyWith(isLoadingPeers: true));
    try {
      final res = await _teamsRepository.getCirclePeers(event.circleId);
      if (res.success && res.data != null && res.data!.isNotEmpty) {
        final peers = res.data!
            .where((p) => !ReportModel.isDummyPeer(p.name, p.id))
            .map((p) => ReportPeerRosterItem(
                  peerId: p.id,
                  name: p.name,
                  avatarUrl: p.avatarUrl,
                  company: p.company,
                  designation: p.designation ?? '',
                  status: p.status,
                  platformMembershipStart: p.joinedDate ?? '',
                  platformMembershipEnd: '',
                  circleJoiningDate: p.joinedDate ?? '',
                  circleRenewalDate: '',
                  attendance: p.attendance,
                  dealsClosed: p.dealsFormatted,
                  p2pCount: p.p2pMeetings ?? 0,
                  referralsCount: p.referralsGiven ?? 0,
                  level4Category: p.level4Category ?? '',
                  livesImpacted: p.impactCount,
                ))
            .toList();

        final allIds = peers.map((p) => p.peerId).where((id) => id.isNotEmpty).toSet();
        emit(
          state.copyWith(
            isLoadingPeers: false,
            availableCirclePeers: peers,
            selectedPeerIds: allIds,
          ),
        );
      } else {
        emit(state.copyWith(isLoadingPeers: false));
      }
    } catch (_) {
      emit(state.copyWith(isLoadingPeers: false));
    }
  }

  Future<void> _onSubmitReportForm(
    SubmitReportForm event,
    Emitter<ReportsState> emit,
  ) async {
    if (state.reportContent.trim().isEmpty) {
      emit(state.copyWith(errorMessage: 'Report executive summary cannot be empty.'));
      return;
    }

    final targetCircleId = _resolveCircleId(
      state.selectedCircleId?.isNotEmpty == true
          ? state.selectedCircleId
          : state.circleName,
    );

    // A report always belongs to one Circle; "All Circles" is for reviewing history only.
    if (targetCircleId.isEmpty) {
      emit(state.copyWith(
        errorMessage: 'Select a specific Circle in "Report Circle Target" to submit this report.',
      ));
      return;
    }

    emit(
      state.copyWith(isSubmitting: true, errorMessage: '', isSuccess: false),
    );

    try {
      final session = SessionManager().currentSession;
      final periodToSubmit = state.period.isNotEmpty ? state.period : _defaultPeriod();

      // Filter peers roster based on scope mode & manual selection
      final List<ReportPeerRosterItem> effectivePeers = state.peersScopeMode == 'specific'
          ? state.availableCirclePeers
              .where((p) => state.selectedPeerIds.contains(p.peerId))
              .toList()
          : state.availableCirclePeers;

      // Never submit a report whose roster is known to be incomplete.
      final rosterBlocker = rosterSubmitBlocker(
        isAllCircles: state.circleName == 'All Circles',
        includeRoster: state.includePeerWithActivities,
        rosterCount: effectivePeers.length,
      );
      if (rosterBlocker != null) {
        emit(state.copyWith(isSubmitting: false, errorMessage: rosterBlocker));
        return;
      }

      // Filter activities based on scope mode & manual selection
      final List<String> effectiveActivities = state.activitiesScopeMode == 'specific'
          ? state.selectedActivityKeys.toList()
          : const [
              'p2p_meetings',
              'referrals',
              'deals_closed',
              'testimonials',
              'visitor_registrations',
              'attendance',
            ];

      // Build JSON roster if peer with activities breakdown is enabled
      final peersRosterJson = state.includePeerWithActivities
          ? effectivePeers.map((p) => p.toJson()).toList()
          : <Map<String, dynamic>>[];

      final response = await _reportsRepository.submitReport(
        circleId: targetCircleId,
        reportType: state.selectedType,
        period: periodToSubmit,
        summaryText: state.reportContent.trim(),
        attendancePercentage: state.attendancePercentage,
        dealsClosedValue: state.dealsClosedValue.isNotEmpty ? state.dealsClosedValue : null,
        totalRevenue: state.totalRevenue.isNotEmpty ? state.totalRevenue : null,
        highlights: state.highlights.isNotEmpty ? state.highlights : null,
        challengesFaced: state.challengesFaced.isNotEmpty ? state.challengesFaced : null,
        actionItems: state.actionItems.isNotEmpty ? state.actionItems : null,
        includedSections: effectiveActivities,
        peersRoster: peersRosterJson,
      );

      if (response.success && response.data != null) {
        final submitData = response.data!;
        final newReport = ReportModel(
          id: submitData.reportId,
          type: state.selectedType,
          status: submitData.status,
          date: periodToSubmit,
          period: periodToSubmit,
          circleName: state.circleName,
          circleId: targetCircleId,
          content: state.reportContent,
          author: '${session.name} · ${state.circleName}',
          authorRole: session.role.label,
          authorAvatarUrl: session.avatarUrl ?? session.profilePhotoUrl,
          attendancePercentage: state.attendancePercentage,
          dealsClosedValue: state.dealsClosedValue.isNotEmpty ? state.dealsClosedValue : null,
          totalRevenue: state.totalRevenue.isNotEmpty ? state.totalRevenue : null,
          highlights: state.highlights.isNotEmpty ? state.highlights : null,
          challengesFaced: state.challengesFaced.isNotEmpty ? state.challengesFaced : null,
          actionItems: state.actionItems.isNotEmpty ? state.actionItems : null,
          includedSections: effectiveActivities,
          peersRoster: effectivePeers,
        );

        final updatedList = [newReport, ...state.submittedReports];

        emit(
          state.copyWith(
            isSubmitting: false,
            isSuccess: true,
            successMessage: response.message ?? 'Report submitted successfully and routed to higher leadership.',
            submittedReports: updatedList,
            reportContent: '',
            highlights: '',
            challengesFaced: '',
            actionItems: '',
            activeSubTab: 1, // Automatically switch to History tab so user sees new report
          ),
        );
      } else {
        emit(state.copyWith(
          isSubmitting: false,
          errorMessage: response.message ?? 'Report submission failed. Please try again.',
        ));
      }
    } catch (e) {
      emit(state.copyWith(isSubmitting: false, errorMessage: e.toString()));
    }
  }

  Future<void> _onFetchReportDetails(
    FetchReportDetails event,
    Emitter<ReportsState> emit,
  ) async {
    emit(state.copyWith(isLoadingDetail: true));
    try {
      final res = await _reportsRepository.getReportDetails(event.reportId);
      if (res.success && res.data != null) {
        final detailed = res.data!;
        final updatedList = state.submittedReports.map((r) {
          return r.id == detailed.id ? detailed : r;
        }).toList();

        emit(state.copyWith(
          isLoadingDetail: false,
          selectedReportDetail: detailed,
          submittedReports: updatedList,
        ));
      } else {
        emit(state.copyWith(isLoadingDetail: false));
      }
    } catch (e) {
      emit(state.copyWith(isLoadingDetail: false, errorMessage: e.toString()));
    }
  }

  Future<void> _onDownloadReportPdf(
    DownloadReportPdf event,
    Emitter<ReportsState> emit,
  ) async {
    // Report export is a Super Admin capability only.
    if (!SessionManager().isSuperAdmin) return;
    emit(state.copyWith(isDownloading: true));
    try {
      final res = await _reportsRepository.getReportDownloadUrl(event.reportId);
      if (res.success && res.data != null) {
        emit(state.copyWith(
          isDownloading: false,
          activeDownload: res.data,
        ));
      } else {
        emit(state.copyWith(
          isDownloading: false,
          errorMessage: res.message ?? 'Unable to retrieve PDF download link.',
        ));
      }
    } catch (e) {
      emit(state.copyWith(isDownloading: false, errorMessage: e.toString()));
    }
  }
}
