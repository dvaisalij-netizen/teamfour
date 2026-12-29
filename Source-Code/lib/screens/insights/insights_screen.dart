import 'package:flutter/material.dart';
import '../../core/constants/safety_constants.dart';
import '../../models/safety_issue.dart';
import '../../models/safety_marker.dart';
import '../../services/pdf_report_service.dart';
import '../../state/app_controller.dart';
import '../../widgets/safety_banner.dart';
import '../map/plan_summary_screen.dart';

class InsightsScreen extends StatelessWidget {
  final AppController controller;

  const InsightsScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final s = controller.strings;
    final issues = controller.allIssues;
    final activeBuilding = controller.activeBuilding;

    return Scaffold(
      appBar: AppBar(
        title: Text(s.t('insights_title')),
        actions: [
          if (activeBuilding != null)
            IconButton(
              tooltip: s.t('generate_pdf'),
              icon: const Icon(Icons.picture_as_pdf_rounded, color: AppColors.emergencyRed),
              onPressed: () => PdfReportService.shareOrPrintReport(
                building: activeBuilding,
                plans: controller.plans,
                generatedBy: controller.currentUser?.name ?? 'Safety Manager',
              ),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SafetyBanner(message: s.t('safety_warning'), compact: true),
          const SizedBox(height: 14),
          if (activeBuilding != null)
            FilledButton.icon(
              onPressed: () async {
                try {
                  await PdfReportService.shareOrPrintReport(
                    building: activeBuilding,
                    plans: controller.plans,
                    generatedBy: controller.currentUser?.name ?? 'Safety Manager',
                  );
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('PDF error: $e')),
                    );
                  }
                }
              },
              icon: const Icon(Icons.picture_as_pdf_rounded),
              label: Text('${s.t("generate_pdf")} — ${activeBuilding.name}'),
            ),
          const SizedBox(height: 20),
          Text(
            '${s.t("smart_analysis")} (${issues.length})',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          if (issues.isEmpty)
            const Card(
              child: ListTile(
                leading: Icon(Icons.verified_rounded, color: AppColors.safeGreen),
                title: Text('All checks passed!'),
              ),
            )
          else
            ...issues.take(12).map((i) {
              final color = i.severity == IssueSeverity.critical
                  ? AppColors.emergencyRed
                  : i.severity == IssueSeverity.warning
                      ? AppColors.warningAmber
                      : AppColors.primaryBlue;
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: Icon(
                    i.severity == IssueSeverity.critical
                        ? Icons.error_rounded
                        : i.severity == IssueSeverity.warning
                            ? Icons.warning_amber_rounded
                            : Icons.info_outline_rounded,
                    color: color,
                  ),
                  title: Text(i.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(
                    '${i.buildingName}${i.floorLabel != null ? " • ${i.floorLabel}" : ""}\n${i.recommendation}',
                  ),
                  isThreeLine: true,
                ),
              );
            }),
          const SizedBox(height: 20),
          Text(
            s.t('floor_breakdown'),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          if (activeBuilding != null)
            ...activeBuilding.floors.map((f) {
              final ext = f.markers.where((m) => m.type == SafetyMarkerType.extinguisher).length;
              final aid = f.markers.where((m) => m.type == SafetyMarkerType.firstAid).length;
              final alm = f.markers.where((m) => m.type == SafetyMarkerType.fireAlarm).length;
              final asm = f.assemblyPoints.length;
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  title: Text('${activeBuilding.name} — ${f.label}',
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(
                    'Exits: ${f.availableExits.length}/${f.exits.length} • Extinguishers: $ext • First Aid: $aid • Alarms: $alm • Assembly: $asm',
                  ),
                ),
              );
            }),
          const SizedBox(height: 20),
          Text(
            '${s.t("plan_history")} (${controller.plans.length})',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          if (controller.plans.isEmpty)
            Card(child: Padding(padding: const EdgeInsets.all(16), child: Text(s.t('no_plans_yet'))))
          else
            ...controller.plans.map(
              (p) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: Icon(
                    p.isApproved ? Icons.verified_rounded : Icons.description_outlined,
                    color: p.isApproved ? AppColors.safeGreen : AppColors.primaryBlue,
                  ),
                  title: Text(p.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text('${p.buildingName} • ${p.isApproved ? "Approved" : "Draft"}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline, color: AppColors.emergencyRed),
                    onPressed: () => controller.deletePlan(p.id),
                  ),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => PlanSummaryScreen(controller: controller, plan: p),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
