import 'floor_plan.dart';
import 'safety_marker.dart';

class Building {
  final String id;
  final String name;
  final String address;
  final String type;
  final bool isTemplate;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<FloorPlan> floors;

  const Building({
    required this.id,
    required this.name,
    required this.address,
    required this.type,
    this.isTemplate = false,
    required this.createdAt,
    required this.updatedAt,
    this.floors = const [],
  });

  int get totalExits => floors.fold(
        0,
        (sum, f) =>
            sum + f.markers.where((m) => m.type == SafetyMarkerType.exit).length,
      );

  int get totalEquipment => floors.fold(
        0,
        (sum, f) =>
            sum +
            f.markers
                .where((m) =>
                    m.type == SafetyMarkerType.extinguisher ||
                    m.type == SafetyMarkerType.firstAid ||
                    m.type == SafetyMarkerType.fireAlarm)
                .length,
      );

  int get totalRoutes => floors.fold(0, (sum, f) => sum + f.routes.length);

  Building copyWith({
    String? id,
    String? name,
    String? address,
    String? type,
    bool? isTemplate,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<FloorPlan>? floors,
  }) {
    return Building(
      id: id ?? this.id,
      name: name ?? this.name,
      address: address ?? this.address,
      type: type ?? this.type,
      isTemplate: isTemplate ?? this.isTemplate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      floors: floors ?? this.floors,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'address': address,
        'type': type,
        'isTemplate': isTemplate,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'floors': floors.map((e) => e.toJson()).toList(),
      };

  factory Building.fromJson(Map<String, dynamic> json) => Building(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? 'Building',
        address: json['address'] as String? ?? '',
        type: json['type'] as String? ?? 'Office',
        isTemplate: json['isTemplate'] as bool? ?? false,
        createdAt: json['createdAt'] != null
            ? (DateTime.tryParse(json['createdAt'] as String) ?? DateTime.now())
            : DateTime.now(),
        updatedAt: json['updatedAt'] != null
            ? (DateTime.tryParse(json['updatedAt'] as String) ?? DateTime.now())
            : DateTime.now(),
        floors: (json['floors'] as List<dynamic>? ?? [])
            .map((e) => FloorPlan.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
      );
}
