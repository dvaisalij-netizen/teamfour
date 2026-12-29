import 'package:flutter/material.dart';
import '../../core/constants/safety_constants.dart';
import '../../services/pdf_report_service.dart';
import '../../services/safety_analyzer_service.dart';
import '../../state/app_controller.dart';
import '../../widgets/safety_banner.dart';

class BuildingDetailScreen extends StatelessWidget {
  final AppController controller;
  final String buildingId;

  const BuildingDetailScreen({
    super.key,
    required this.controller,
    required this.buildingId,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final match = controller.buildings.where((b) => b.id == buildingId);
        if (match.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: const Text('Building')),
            body: const Center(child: Text('Building not found.')),
          );
        }
        final b = match.first;
        final issues = SafetyAnalyzerService.analyzeBuilding(b, controller.plans);
        final score = SafetyAnalyzerService.safetyScore(b, controller.plans);

        return Scaffold(
          appBar: AppBar(
            title: Text(b.name),
            actions: [
              IconButton(
                tooltip: 'Export PDF Report',
                icon: const Icon(Icons.picture_as_pdf_rounded, color: AppColors.emergencyRed),
                onPressed: () => PdfReportService.shareOrPrintReport(
                  building: b,
                  plans: controller.plans,
                  generatedBy: controller.currentUser?.name ?? 'Safety Manager',
                ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _addFloorDialog(context, b.id),
            icon: const Icon(Icons.add_rounded),
            label: Text(controller.strings.t('add_floor')),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
            children: [
              SafetyBanner(message: controller.strings.t('safety_warning'), compact: true),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(b.type, style: const TextStyle(color: AppColors.primaryBlue, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      Text(b.address),
                      const SizedBox(height: 10),
                      Text(
                        'Floors: ${b.floors.length}  •  Exits: ${b.totalExits}  •  Routes: ${b.totalRoutes}  •  Score: $score/100',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      if (issues.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            '${issues.length} safety finding(s) detected in Insights.',
                            style: const TextStyle(color: AppColors.warningAmber, fontSize: 12),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Building Floors',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              ...b.floors.map((f) {
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppColors.softBlue,
                      child: Text(
                        'F${f.level}',
                        style: const TextStyle(
                          color: AppColors.primaryBlue,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    title: Text(f.label, style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text(
                      '${f.availableExits.length}/${f.exits.length} active exits • ${f.zones.length} zones • ${f.routes.length} routes',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Open on Map',
                          icon: const Icon(Icons.map_rounded, color: AppColors.primaryBlue),
                          onPressed: () {
                            controller.selectBuilding(b.id, floorId: f.id);
                            controller.setNavIndex(2);
                            Navigator.of(context).popUntil((r) => r.isFirst);
                          },
                        ),
                        IconButton(
                          tooltip: 'Delete Floor',
                          icon: const Icon(Icons.delete_outline, color: AppColors.emergencyRed),
                          onPressed: () => controller.deleteFloor(b.id, f.id),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }

  Future<void> _addFloorDialog(BuildContext context, String buildingId) async {
    final ctrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Floor'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(
            labelText: 'Floor Name (e.g. Third Floor)',
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Add')),
        ],
      ),
    );
    if (ok == true) {
      await controller.addFloor(buildingId, ctrl.text);
    }
    ctrl.dispose();
  }
}
