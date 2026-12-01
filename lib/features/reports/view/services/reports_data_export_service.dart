import 'dart:convert';

import '../../../../data/repositories/peers_repository.dart';
import '../../../../data/repositories/teams_repository.dart';
import '../../../peers/model/peer_model.dart';
import '../../model/report_model.dart';
import 'report_export_service.dart';

/// What a direct (Super Admin) export contains.
enum ReportsExportData {
  /// The submitted reports currently listed (respecting the History filters).
  submittedReports,

  /// Live Peer activity for the selected Circle, or every Circle in scope.
  livePeerData,
}

/// File format of a direct export.
enum ReportsExportFormat {
  /// CSV that opens in Excel / Google Sheets.
  excel,

  /// Printable HTML document (print or "Save as PDF" from the viewer).
  printable,
}

/// Result of a direct export, for the caller to show feedback.
class ReportsExportResult {
  final bool success;
  final String message;

  /// The exported file, so the caller can offer Share; null when nothing was built.
  final String? fileName;
  final List<int>? bytes;
  final String? mimeType;

  const ReportsExportResult(
    this.success,
    this.message, {
    this.fileName,
    this.bytes,
    this.mimeType,
  });

  /// Opens Android's share sheet (WhatsApp, Drive, Email, ...) for the file.
  Future<bool> share() async {
    if (fileName == null || bytes == null || mimeType == null) return false;
    return NativeFileExportHelper.shareFile(
      fileName: fileName!,
      bytes: bytes!,
      mimeType: mimeType!,
    );
  }
}

/// Direct exports for Super Admin from the Reports screen, independent of any
/// single submitted report. Files are saved to Downloads and opened from this
/// app; nothing is handed to other apps by URL.
class ReportsDataExportService {
  ReportsDataExportService._();

  static Future<ReportsExportResult> export({
    required ReportsExportData data,
    required ReportsExportFormat format,
    required List<ReportModel> submittedReports,
    required String scopeName,
    String? circleId,
  }) async {
    if (!ReportExportService.canExport) {
      return const ReportsExportResult(false, 'Only Super Admin can export reports.');
    }

    final isAllCircles = circleId == null || circleId.isEmpty;
    final scopeLabel = isAllCircles ? 'All Circles' : scopeName;
    final generatedAt = DateTime.now();
    final stamp = generatedAt.millisecondsSinceEpoch;
    final safeScope = scopeLabel.replaceAll(RegExp(r'[^a-zA-Z0-9_\-]'), '_');

    late final String body;
    late final int rowCount;
    late final String kind;

    if (data == ReportsExportData.submittedReports) {
      kind = 'reports';
      rowCount = submittedReports.length;
      if (rowCount == 0) {
        return const ReportsExportResult(false, 'No submitted reports match the current filters.');
      }
      body = format == ReportsExportFormat.excel
          ? _reportsCsv(submittedReports, scopeLabel, generatedAt)
          : _reportsHtml(submittedReports, scopeLabel, generatedAt);
    } else {
      kind = 'peer_data';
      final peers = await _loadPeers(circleId);
      if (peers == null) {
        return const ReportsExportResult(false, 'Peer data could not be loaded. Please try again.');
      }
      rowCount = peers.length;
      if (rowCount == 0) {
        return const ReportsExportResult(false, 'No Peers found for this scope.');
      }
      body = format == ReportsExportFormat.excel
          ? _peersCsv(peers, scopeLabel, generatedAt)
          : _peersHtml(peers, scopeLabel, generatedAt);
    }

    final isExcel = format == ReportsExportFormat.excel;
    final fileName = '${safeScope}_${kind}_$stamp.${isExcel ? 'csv' : 'html'}';
    final mimeType = isExcel ? 'text/csv' : 'text/html';
    // The BOM lets Excel read the CSV as UTF-8.
    final bytes = utf8.encode(isExcel ? '﻿$body' : body);

    // Saved only; never auto-opened, so Android cannot hand the file to
    // whichever single app happens to accept it. The caller offers Share.
    final saved = await NativeFileExportHelper.saveFileToDownloads(
      fileName: fileName,
      bytes: bytes,
      mimeType: mimeType,
    );

    final what = '$rowCount ${data == ReportsExportData.submittedReports ? 'reports' : 'Peers'}';
    return ReportsExportResult(
      true,
      saved != null
          ? '$what exported. Saved to $saved.'
          : '$what exported. Could not save to Downloads; use Share.',
      fileName: fileName,
      bytes: bytes,
      mimeType: mimeType,
    );
  }

  /// Peers for one Circle, or every Peer the signed-in leader can see.
  static Future<List<PeerModel>?> _loadPeers(String? circleId) async {
    try {
      final res = (circleId == null || circleId.isEmpty)
          ? await PeersRepositoryImpl().getPeers(perPage: 500)
          : await TeamsRepositoryImpl().getCirclePeers(circleId, perPage: 500);
      if (!res.success) return null;
      return res.data ?? const <PeerModel>[];
    } catch (_) {
      return null;
    }
  }

  // ---------------------------------------------------------------- CSV

  static String _csv(String? raw) {
    final value = (raw ?? '').replaceAll('\r', ' ').replaceAll('\n', ' ');
    // Neutralise spreadsheet formula injection (=, +, -, @, tab at the start).
    final safe = RegExp(r'^([=+@\t]|-.)').hasMatch(value) ? "'$value" : value;
    return '"${safe.replaceAll('"', '""')}"';
  }

  static String _csvRow(List<String?> cells) => cells.map(_csv).join(',');

  static String _reportsCsv(List<ReportModel> reports, String scope, DateTime at) {
    final b = StringBuffer()
      ..writeln(_csvRow(['Submitted Reports', scope]))
      ..writeln(_csvRow(['Generated', _date(at)]))
      ..writeln()
      ..writeln(_csvRow([
        'Circle', 'Type', 'Period', 'Submitted', 'Status', 'Attendance', 'Deals',
        'Revenue', 'Submitted By', 'Role', 'Peers', 'Summary', 'Highlights',
        'Challenges', 'Action Items',
      ]));
    for (final r in reports) {
      b.writeln(_csvRow([
        r.circleName, r.type, r.period ?? '', r.date, r.status, r.formattedAttendance,
        _orDash(r.dealsClosedValue), _orDash(r.totalRevenue), r.author, r.authorRole,
        '${r.peersRoster.length}', r.content, r.highlights, r.challengesFaced, r.actionItems,
      ]));
    }
    return b.toString();
  }

  static String _peersCsv(List<PeerModel> peers, String scope, DateTime at) {
    final b = StringBuffer()
      ..writeln(_csvRow(['Peer Activity', scope]))
      ..writeln(_csvRow(['Generated', _date(at)]))
      ..writeln()
      ..writeln(_csvRow([
        'Peer', 'Company', 'Designation', 'Circle', 'City', 'Category', 'Status',
        'P2P Meetings', 'Referrals Given', 'Deals', 'Attendance', 'Lives Impacted',
      ]));
    for (final p in peers) {
      b.writeln(_csvRow([
        p.name, p.company, p.designation, p.circle, p.location, p.level4Category,
        p.status, _count(p.p2pMeetings), _count(p.referralsGiven), _orDash(p.dealsFormatted),
        _orDash(p.attendance), '${p.impactCount}',
      ]));
    }
    return b.toString();
  }

  // --------------------------------------------------------------- HTML

  static String _h(String? value) => (value ?? '')
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;')
      .replaceAll("'", '&#39;');

  static String _htmlDoc(String title, String scope, DateTime at, List<String> headers, List<List<String?>> rows) {
    final head = headers.map((c) => '<th>${_h(c)}</th>').join();
    final body = rows
        .map((r) => '<tr>${r.map((c) => '<td>${_h(c)}</td>').join()}</tr>')
        .join('\n');
    return '''<!DOCTYPE html>
<html><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>${_h(title)} · ${_h(scope)}</title>
<style>
body{font-family:-apple-system,Roboto,Helvetica,Arial,sans-serif;color:#1e293b;margin:24px}
h1{font-size:20px;margin:0 0 4px}
p{color:#64748b;font-size:12px;margin:0 0 16px}
table{width:100%;border-collapse:collapse;font-size:11px}
th{background:#f1f5f9;text-align:left;padding:8px;border-bottom:2px solid #cbd5e1}
td{padding:8px;border-bottom:1px solid #e2e8f0;vertical-align:top}
@media print{body{margin:0}}
</style></head><body>
<h1>${_h(title)}</h1>
<p>${_h(scope)} · ${rows.length} rows · Generated ${_h(_date(at))}</p>
<table><thead><tr>$head</tr></thead><tbody>
$body
</tbody></table>
</body></html>''';
  }

  static String _reportsHtml(List<ReportModel> reports, String scope, DateTime at) => _htmlDoc(
        'Submitted Reports',
        scope,
        at,
        ['Circle', 'Type', 'Period', 'Status', 'Attendance', 'Deals', 'Revenue', 'Submitted By', 'Role'],
        [
          for (final r in reports)
            [
              r.circleName, r.type, r.period ?? r.date, r.status, r.formattedAttendance,
              _orDash(r.dealsClosedValue), _orDash(r.totalRevenue), r.author, r.authorRole,
            ],
        ],
      );

  static String _peersHtml(List<PeerModel> peers, String scope, DateTime at) => _htmlDoc(
        'Peer Activity',
        scope,
        at,
        ['Peer', 'Company', 'Circle', 'City', 'Status', 'P2P', 'Referrals', 'Deals', 'Attendance', 'Lives Impacted'],
        [
          for (final p in peers)
            [
              p.name, p.company, p.circle, p.location, p.status, _count(p.p2pMeetings),
              _count(p.referralsGiven), _orDash(p.dealsFormatted), _orDash(p.attendance),
              '${p.impactCount}',
            ],
        ],
      );

  // ------------------------------------------------------------- helpers

  /// Shows "-" for values the backend did not record, never an invented figure.
  static String _orDash(String? v) => (v == null || v.trim().isEmpty) ? '-' : v;
  static String _count(int? v) => v == null ? '-' : '$v';
  static String _date(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')} '
      '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
}
