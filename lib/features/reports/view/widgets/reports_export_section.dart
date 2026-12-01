import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/widgets.dart';
import '../../model/report_model.dart';
import '../services/reports_data_export_service.dart';

/// Super Admin direct export: the submitted reports in view, or live Peer
/// activity for the selected Circle (or every Circle), as Excel or printable.
class ReportsExportSection extends StatefulWidget {
  /// Name of the selected Circle ('All Circles' or empty means every Circle).
  final String scopeName;

  /// Id of the selected Circle; empty for every Circle in scope.
  final String? circleId;

  /// Reports currently listed under the History filters.
  final List<ReportModel> submittedReports;

  const ReportsExportSection({
    super.key,
    required this.scopeName,
    this.circleId,
    this.submittedReports = const [],
  });

  @override
  State<ReportsExportSection> createState() => _ReportsExportSectionState();
}

class _ReportsExportSectionState extends State<ReportsExportSection> {
  ReportsExportData _data = ReportsExportData.livePeerData;
  ReportsExportFormat _format = ReportsExportFormat.excel;
  bool _isExporting = false;

  bool get _isAllCircles =>
      widget.circleId == null || widget.circleId!.isEmpty;

  Future<void> _handleExport() async {
    setState(() => _isExporting = true);
    final result = await ReportsDataExportService.export(
      data: _data,
      format: _format,
      submittedReports: widget.submittedReports,
      scopeName: widget.scopeName,
      circleId: widget.circleId,
    );
    if (!mounted) return;
    setState(() => _isExporting = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(result.message),
        backgroundColor: result.success ? AppColors.success : AppColors.danger,
        duration: const Duration(seconds: 6),
        action: result.bytes != null
            ? SnackBarAction(
                label: 'Share',
                textColor: Colors.white,
                onPressed: result.share,
              )
            : null,
      ),
    );
  }

  Widget _option({
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
          decoration: BoxDecoration(
            gradient: selected ? AppColors.brandGradient : null,
            color: selected ? null : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: selected ? null : Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              Icon(icon, size: 20, color: selected ? Colors.white : AppColors.primary),
              const SizedBox(height: 6),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: selected ? Colors.white : AppColors.text,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(
          text,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.4,
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final scopeText = _isAllCircles ? 'All Circles' : widget.scopeName;
    final reportsCount = widget.submittedReports.length;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const SquareRoundedGradientIcon(
                  icon: Icons.cloud_download_outlined,
                  iconSize: 20,
                  boxSize: 40,
                  showBorder: true,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Export Reports Data',
                        style: TextStyle(
                          color: AppColors.text,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Scope: $scopeText',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            _label('DATA'),
            Row(
              children: [
                Expanded(
                  child: _option(
                    label: 'Live Peer Activity',
                    icon: Icons.groups_rounded,
                    selected: _data == ReportsExportData.livePeerData,
                    onTap: () => setState(() => _data = ReportsExportData.livePeerData),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _option(
                    label: 'Submitted Reports ($reportsCount)',
                    icon: Icons.description_outlined,
                    selected: _data == ReportsExportData.submittedReports,
                    onTap: () => setState(() => _data = ReportsExportData.submittedReports),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _label('FORMAT'),
            Row(
              children: [
                Expanded(
                  child: _option(
                    label: 'Excel (CSV)',
                    icon: Icons.table_chart_outlined,
                    selected: _format == ReportsExportFormat.excel,
                    onTap: () => setState(() => _format = ReportsExportFormat.excel),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _option(
                    label: 'Printable (Save as PDF)',
                    icon: Icons.print_outlined,
                    selected: _format == ReportsExportFormat.printable,
                    onTap: () => setState(() => _format = ReportsExportFormat.printable),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            PrimaryButton(
              label: 'Download Export',
              isLoading: _isExporting,
              onPressed: _isExporting ? null : _handleExport,
            ),
          ],
        ),
      ),
    );
  }
}
