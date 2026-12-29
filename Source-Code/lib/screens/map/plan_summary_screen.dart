import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/constants/safety_constants.dart';
import '../../models/evacuation_plan.dart';
import '../../models/evacuation_route.dart';
import '../../services/pdf_report_service.dart';
import '../../state/app_controller.dart';
import '../../widgets/safety_banner.dart';

class PlanSummaryScreen extends StatelessWidget {
  final AppController controller;
  final EvacuationPlan plan;

  const PlanSummaryScreen({
    super.key,
    required this.controller,
    required this.plan,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final current = controller.plans.where((p) => p.id == plan.id).firstOrNull ?? plan;
        final building = controller.buildings.where((b) => b.id == current.buildingId).firstOrNull;
        final s = controller.strings;
        final dateFmt = DateFormat('yyyy-MM-dd HH:mm');

        return Scaffold(
          appBar: AppBar(
            title: Text(s.t('plan_summary')),
            actions: [
              if (building != null)
                IconButton(
                  tooltip: s.t('export_pdf'),
                  icon: const Icon(Icons.picture_as_pdf_rounded, color: AppColors.emergencyRed),
                  onPressed: () => PdfReportService.shareOrPrintReport(
                    building: building,
                    plans: controller.plans,
                    generatedBy: controller.currentUser?.name ?? 'Safety Manager',
                  ),
                ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SafetyBanner(message: s.t('safety_warning')),
              const SizedBox(height: 14),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              current.title,
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                            ),
                          ),
                          Chip(
                            label: Text(
                              current.isApproved ? s.t('approved_status') : s.t('draft_status'),
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 11),
                            ),
                            backgroundColor: current.isApproved ? AppColors.safeGreen : AppColors.warningAmber,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text('${current.buildingName} • ${current.floorLabel} • ${current.hazardType.label}'),
                      const SizedBox(height: 12),
                      Text(current.summary, style: const TextStyle(height: 1.45)),
                      const Divider(height: 24),
                      _InfoRow(label: s.t('primary_route'), value: current.primaryExitLabel),
                      _InfoRow(label: s.t('alternative_route'), value: current.alternativeExitLabel),
                      _InfoRow(label: s.t('assembly_point'), value: current.assemblyPointLabel),
                      if (current.isApproved) ...[
                        const Divider(height: 24),
                        Row(
                          children: [
                            const Icon(Icons.verified_rounded, color: AppColors.safeGreen),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '${s.t("approved_by")} ${current.approvedBy} (${current.approvedRole}) on ${current.approvedAt != null ? dateFmt.format(current.approvedAt!) : ""}',
                                style: const TextStyle(
                                  color: AppColors.safeGreen,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${current.hazardType.label} Evacuation Instructions',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 10),
                      ...current.instructions.asMap().entries.map(
                            (e) => Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  CircleAvatar(
                                    radius: 11,
                                    backgroundColor: AppColors.primaryBlue,
                                    child: Text(
                                      '${e.key + 1}',
                                      style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(child: Text(e.value)),
                                ],
                              ),
                            ),
                          ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (!current.isApproved)
                FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: AppColors.safeGreen),
                  onPressed: () => controller.approvePlan(current.id),
                  icon: const Icon(Icons.verified_user_rounded),
                  label: Text(s.t('approve_plan')),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          SizedBox(
            width: 135,
            child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.mutedText)),
          ),
          Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w700))),
        ],
      ),
    );
  }
}
