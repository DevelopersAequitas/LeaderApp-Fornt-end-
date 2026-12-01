import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/widgets.dart';
import '../../model/peer_forms_summary_model.dart';

/// Forms the Peer submitted in the Peers Global app, with how many are
/// pending, approved and rejected, and how each form is scored.
class PeerProfileFormsSection extends StatelessWidget {
  final List<PeerFormSummaryModel> forms;

  const PeerProfileFormsSection({super.key, required this.forms});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary =
        isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final textMuted =
        isDark ? AppColor.darkTextTertiary : AppColor.lightTextMuted;

    final submitted = forms.where((f) => f.total > 0).toList();
    final notSubmitted = forms.where((f) => f.total == 0).toList();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenMargin),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (submitted.isEmpty)
            EnterpriseSurfaceCard(
              child: Text(
                'No forms submitted yet.',
                style: AppTypography.bodyMedium.copyWith(color: textMuted),
              ),
            ),
          for (final form in submitted) ...[
            _FormCard(form: form, textPrimary: textPrimary, textMuted: textMuted),
            const SizedBox(height: 10),
          ],
          if (notSubmitted.isNotEmpty) ...[
            if (submitted.isNotEmpty) const SizedBox(height: 4),
            Text(
              'NOT SUBMITTED',
              style: AppTypography.labelSmall.copyWith(color: textMuted),
            ),
            const SizedBox(height: 6),
            Text(
              notSubmitted.map((f) => f.label).join(' · '),
              style: AppTypography.bodySmall.copyWith(color: textMuted),
            ),
          ],
        ],
      ),
    );
  }
}

class _FormCard extends StatelessWidget {
  final PeerFormSummaryModel form;
  final Color textPrimary;
  final Color textMuted;

  const _FormCard({
    required this.form,
    required this.textPrimary,
    required this.textMuted,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '${form.label}: ${form.total} submitted, ${form.pending} pending, '
          '${form.approved} approved, ${form.rejected} rejected',
      child: EnterpriseSurfaceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    form.label,
                    style: AppTypography.titleSmall.copyWith(color: textPrimary),
                  ),
                ),
                Text(
                  '${form.total}',
                  style: AppTypography.titleMedium.copyWith(
                    color: textPrimary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                if (form.pending > 0)
                  EnterpriseStatusBadge(
                    label: '${form.pending} Pending',
                    tone: EnterpriseStatusTone.pending,
                    compact: true,
                  ),
                if (form.approved > 0)
                  EnterpriseStatusBadge(
                    label: '${form.approved} Approved',
                    tone: EnterpriseStatusTone.completed,
                    compact: true,
                  ),
                if (form.rejected > 0)
                  EnterpriseStatusBadge(
                    label: '${form.rejected} Rejected',
                    tone: EnterpriseStatusTone.critical,
                    compact: true,
                  ),
                if (form.other > 0)
                  Text(
                    '${form.other} other',
                    style: AppTypography.labelSmall.copyWith(color: textMuted),
                  ),
              ],
            ),
            if (form.scoring.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                'Scoring: ${form.scoring}',
                style: AppTypography.bodySmall.copyWith(color: textMuted),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
