import 'package:flutter/material.dart';
import '../../core/constants/safety_constants.dart';
import '../../state/app_controller.dart';
import 'building_detail_screen.dart';
import 'building_form_screen.dart';

class BuildingsScreen extends StatefulWidget {
  final AppController controller;

  const BuildingsScreen({super.key, required this.controller});

  @override
  State<BuildingsScreen> createState() => _BuildingsScreenState();
}

class _BuildingsScreenState extends State<BuildingsScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final s = widget.controller.strings;
    final filtered = widget.controller.buildings.where((b) {
      if (_query.isEmpty) return true;
      final q = _query.toLowerCase();
      return b.name.toLowerCase().contains(q) ||
          b.type.toLowerCase().contains(q) ||
          b.address.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(s.t('buildings_title')),
        actions: [
          IconButton(
            tooltip: 'Restore sample templates',
            icon: const Icon(Icons.auto_awesome_mosaic_outlined),
            onPressed: () async {
              await widget.controller.restoreTemplates();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Editable sample templates added.')),
                );
              }
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => BuildingFormScreen(controller: widget.controller),
            ),
          );
        },
        icon: const Icon(Icons.add_rounded),
        label: Text(s.t('add_building')),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: s.t('search_buildings'),
                prefixIcon: const Icon(Icons.search_rounded),
              ),
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? const Center(child: Text('No buildings found.'))
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
                    itemCount: filtered.length,
                    itemBuilder: (context, idx) {
                      final b = filtered[idx];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryBlue.withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(
                                      _typeIcon(b.type),
                                      color: AppColors.primaryBlue,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          b.name,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 15.5,
                                          ),
                                        ),
                                        Text(
                                          b.address,
                                          style: Theme.of(context).textTheme.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (b.isTemplate)
                                    Chip(
                                      label: Text(
                                        s.t('template_badge'),
                                        style: const TextStyle(fontSize: 10),
                                      ),
                                      visualDensity: VisualDensity.compact,
                                      backgroundColor: AppColors.softAmber,
                                    ),
                                ],
                              ),
                              if (b.isTemplate) ...[
                                const SizedBox(height: 6),
                                Text(
                                  s.t('template_disclaimer'),
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: AppColors.warningAmber,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                children: [
                                  _MiniChip(label: b.type, icon: Icons.category_outlined),
                                  _MiniChip(label: '${b.floors.length} floors', icon: Icons.layers_outlined),
                                  _MiniChip(label: '${b.totalExits} exits', icon: Icons.exit_to_app_rounded),
                                  _MiniChip(label: '${b.totalEquipment} gear', icon: Icons.local_fire_department_outlined),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  TextButton.icon(
                                    onPressed: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (_) => BuildingFormScreen(
                                            controller: widget.controller,
                                            existing: b,
                                          ),
                                        ),
                                      );
                                    },
                                    icon: const Icon(Icons.edit_outlined, size: 18),
                                    label: Text(s.t('edit')),
                                  ),
                                  TextButton.icon(
                                    onPressed: () => _confirmDelete(context, b.id, b.name),
                                    icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.emergencyRed),
                                    label: Text(
                                      s.t('delete'),
                                      style: const TextStyle(color: AppColors.emergencyRed),
                                    ),
                                  ),
                                  FilledButton.tonalIcon(
                                    onPressed: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (_) => BuildingDetailScreen(
                                            controller: widget.controller,
                                            buildingId: b.id,
                                          ),
                                        ),
                                      );
                                    },
                                    icon: const Icon(Icons.open_in_new_rounded, size: 17),
                                    label: const Text('Floors'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  IconData _typeIcon(String type) {
    switch (type) {
      case 'Apartment':
        return Icons.home_work_rounded;
      case 'School':
        return Icons.school_rounded;
      case 'College':
        return Icons.account_balance_rounded;
      case 'Hospital':
        return Icons.local_hospital_rounded;
      default:
        return Icons.business_rounded;
    }
  }

  Future<void> _confirmDelete(BuildContext context, String id, String name) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete building?'),
        content: Text('Remove "$name" and its saved evacuation plans?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.emergencyRed),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await widget.controller.deleteBuilding(id);
    }
  }
}

class _MiniChip extends StatelessWidget {
  final String label;
  final IconData icon;

  const _MiniChip({required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 4),
          Text(label, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
