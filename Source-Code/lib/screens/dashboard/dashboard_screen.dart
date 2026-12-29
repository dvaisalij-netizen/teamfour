import 'package:flutter/material.dart';
import '../../core/constants/safety_constants.dart';
import '../../models/building.dart';
import '../../models/safety_issue.dart';
import '../../services/pdf_report_service.dart';
import '../../services/safety_analyzer_service.dart';
import '../../state/app_controller.dart';
import '../../widgets/safety_banner.dart';
import '../../widgets/stat_card.dart';
import '../buildings/building_form_screen.dart';
import '../map/plan_summary_screen.dart';

class DashboardScreen extends StatelessWidget {
  final AppController controller;

  const DashboardScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final s = controller.strings;
    final issues = controller.allIssues;
    final criticalCount =
        issues.where((i) => i.severity == IssueSeverity.critical).length;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(s.t('dashboard_title')),
            Text(
              '${controller.currentUser?.name ?? "Safety Manager"} • ${SafetyConstants.tagline}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: s.t('dark_mode'),
            icon: Icon(controller.darkMode ? Icons.light_mode : Icons.dark_mode),
            onPressed: () => controller.toggleDarkMode(!controller.darkMode),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => controller.init(),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SafetyBanner(message: s.t('safety_warning')),
            const SizedBox(height: 16),
            GridView.count(
              crossAxisCount: MediaQuery.sizeOf(context).width >= 720 ? 4 : 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              childAspectRatio: 2.05,
              children: [
                StatCard(
                  label: s.t('buildings_count'),
                  value: '${controller.buildings.length}',
                  icon: Icons.apartment_rounded,
                  color: AppColors.primaryBlue,
                  onTap: () => controller.setNavIndex(1),
                ),
                StatCard(
                  label: s.t('floors_count'),
                  value: '${controller.totalFloors}',
                  icon: Icons.layers_rounded,
                  color: AppColors.purpleStairs,
                  onTap: () => controller.setNavIndex(1),
                ),
                StatCard(
                  label: s.t('exits_count'),
                  value: '${controller.totalExits}',
                  icon: Icons.exit_to_app_rounded,
                  color: AppColors.safeGreen,
                  onTap: () => controller.setNavIndex(2),
                ),
                StatCard(
                  label: s.t('issues_count'),
                  value: '${issues.length}',
                  icon: Icons.report_problem_rounded,
                  color: criticalCount > 0 ? AppColors.emergencyRed : AppColors.warningAmber,
                  onTap: () => controller.setNavIndex(3),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              s.t('quick_actions'),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                FilledButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => BuildingFormScreen(controller: controller),
                      ),
                    );
                  },
                  icon: const Icon(Icons.add_business_rounded),
                  label: Text(s.t('add_building')),
                ),
                OutlinedButton.icon(
                  onPressed: () => controller.setNavIndex(2),
                  icon: const Icon(Icons.alt_route_rounded),
                  label: Text(s.t('open_planner')),
                ),
                OutlinedButton.icon(
                  onPressed: () => controller.setNavIndex(3),
                  icon: const Icon(Icons.health_and_safety_outlined),
                  label: Text(s.t('run_analysis')),
                ),
                if (controller.activeBuilding != null)
                  OutlinedButton.icon(
                    onPressed: () => _exportPdf(context, controller.activeBuilding!),
                    icon: const Icon(Icons.picture_as_pdf_rounded, color: AppColors.emergencyRed),
                    label: Text(s.t('export_pdf')),
                  ),
              ],
            ),
            const SizedBox(height: 22),
            Text(
              s.t('building_comparison'),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            ...controller.buildings.take(5).map((b) {
              final score = SafetyAnalyzerService.safetyScore(b, controller.plans);
              final scoreColor = score >= 80
                  ? AppColors.safeGreen
                  : score >= 55
                      ? AppColors.warningAmber
                      : AppColors.emergencyRed;
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: scoreColor.withValues(alpha: 0.14),
                    child: Text(
                      '$score',
                      style: TextStyle(
                        color: scoreColor,
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  title: Row(
                    children: [
                      Expanded(
                        child: Text(
                          b.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                      if (b.isTemplate)
                        Container(
                          margin: const EdgeInsets.only(left: 6),
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.softAmber,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            s.t('template_badge'),
                            style: const TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.warningAmber,
                            ),
                          ),
                        ),
                    ],
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${b.type} • ${b.floors.length} floors • ${b.totalExits} exits'),
                      const SizedBox(height: 6),
                      LinearProgressIndicator(
                        value: score / 100,
                        minHeight: 6,
                        borderRadius: BorderRadius.circular(6),
                        color: scoreColor,
                      ),
                    ],
                  ),
                  onTap: () {
                    controller.selectBuilding(b.id);
                    controller.setNavIndex(2);
                  },
                ),
              );
            }),
            const SizedBox(height: 16),
            Text(
              s.t('recent_plans'),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            if (controller.plans.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(s.t('no_plans_yet')),
                ),
              )
            else
              ...controller.plans.take(4).map(
                    (plan) => Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: Icon(
                          plan.isApproved ? Icons.verified_rounded : Icons.edit_note_rounded,
                          color: plan.isApproved ? AppColors.safeGreen : AppColors.warningAmber,
                        ),
                        title: Text(
                          plan.title,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          '${plan.buildingName} • ${plan.isApproved ? s.t("approved_status") : s.t("draft_status")}',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => PlanSummaryScreen(
                                controller: controller,
                                plan: plan,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
          ],
        ),
      ),
    );
  }

  Future<void> _exportPdf(BuildContext context, Building building) async {
    try {
      await PdfReportService.shareOrPrintReport(
        building: building,
        plans: controller.plans,
        generatedBy: controller.currentUser?.name ?? 'Safety Manager',
      );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('PDF export failed: $e')),
        );
      }
    }
  }
}
