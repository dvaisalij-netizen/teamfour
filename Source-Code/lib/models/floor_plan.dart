import '../core/constants/safety_constants.dart';
import 'evacuation_route.dart';
import 'safety_marker.dart';

enum ZoneType {
  room,
  corridor,
  blocked,
  locked,
  unsafe,
  accessiblePath,
}

extension ZoneTypeX on ZoneType {
  String get label {
    switch (this) {
      case ZoneType.room:
        return 'Room';
      case ZoneType.corridor:
        return 'Corridor';
      case ZoneType.blocked:
        return 'Blocked Area';
      case ZoneType.locked:
        return 'Locked Area';
      case ZoneType.unsafe:
        return 'Unsafe / Hazard';
      case ZoneType.accessiblePath:
        return 'Accessible Path';
    }
  }

  bool get isRestricted =>
      this == ZoneType.blocked ||
      this == ZoneType.locked ||
      this == ZoneType.unsafe;
}

class FloorZone {
  final String id;
  final String label;
  final ZoneType type;
  final double x;
  final double y;
  final double width;
  final double height;

  const FloorZone({
    required this.id,
    required this.label,
    required this.type,
    required this.x,
    required this.y,
    required this.width,
    required this.height,
  });

  double get centerX => x + width / 2;
  double get centerY => y + height / 2;

  bool contains(double px, double py, {double pad = 0}) {
    return px >= x - pad &&
        px <= x + width + pad &&
        py >= y - pad &&
        py <= y + height + pad;
  }

  FloorZone copyWith({
    String? id,
    String? label,
    ZoneType? type,
    double? x,
    double? y,
    double? width,
    double? height,
  }) {
    return FloorZone(
      id: id ?? this.id,
      label: label ?? this.label,
      type: type ?? this.type,
      x: x ?? this.x,
      y: y ?? this.y,
      width: width ?? this.width,
      height: height ?? this.height,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'type': type.name,
        'x': x,
        'y': y,
        'width': width,
        'height': height,
      };

  factory FloorZone.fromJson(Map<String, dynamic> json) => FloorZone(
        id: json['id'] as String? ?? '',
        label: json['label'] as String? ?? 'Zone',
        type: ZoneType.values.firstWhere(
          (e) => e.name == json['type'],
          orElse: () => ZoneType.room,
        ),
        x: (json['x'] as num?)?.toDouble() ?? 0,
        y: (json['y'] as num?)?.toDouble() ?? 0,
        width: (json['width'] as num?)?.toDouble() ?? 120,
        height: (json['height'] as num?)?.toDouble() ?? 100,
      );
}

class FloorPlan {
  final String id;
  final String buildingId;
  final int level;
  final String label;
  final double width;
  final double height;
  final String? imagePath;
  final List<FloorZone> zones;
  final List<SafetyMarker> markers;
  final List<EvacuationRoute> routes;

  const FloorPlan({
    required this.id,
    required this.buildingId,
    required this.level,
    required this.label,
    this.width = SafetyConstants.defaultFloorWidth,
    this.height = SafetyConstants.defaultFloorHeight,
    this.imagePath,
    this.zones = const [],
    this.markers = const [],
    this.routes = const [],
  });

  List<SafetyMarker> get exits =>
      markers.where((m) => m.type == SafetyMarkerType.exit).toList();

  List<SafetyMarker> get availableExits =>
      markers.where((m) => m.type == SafetyMarkerType.exit && !m.blocked).toList();

  List<SafetyMarker> get assemblyPoints =>
      markers.where((m) => m.type == SafetyMarkerType.assemblyPoint).toList();

  List<FloorZone> get rooms =>
      zones.where((z) => z.type == ZoneType.room).toList();

  List<FloorZone> get restrictedZones =>
      zones.where((z) => z.type.isRestricted).toList();

  FloorPlan copyWith({
    String? id,
    String? buildingId,
    int? level,
    String? label,
    double? width,
    double? height,
    String? imagePath,
    bool clearImage = false,
    List<FloorZone>? zones,
    List<SafetyMarker>? markers,
    List<EvacuationRoute>? routes,
  }) {
    return FloorPlan(
      id: id ?? this.id,
      buildingId: buildingId ?? this.buildingId,
      level: level ?? this.level,
      label: label ?? this.label,
      width: width ?? this.width,
      height: height ?? this.height,
      imagePath: clearImage ? null : (imagePath ?? this.imagePath),
      zones: zones ?? this.zones,
      markers: markers ?? this.markers,
      routes: routes ?? this.routes,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'buildingId': buildingId,
        'level': level,
        'label': label,
        'width': width,
        'height': height,
        'imagePath': imagePath,
        'zones': zones.map((e) => e.toJson()).toList(),
        'markers': markers.map((e) => e.toJson()).toList(),
        'routes': routes.map((e) => e.toJson()).toList(),
      };

  factory FloorPlan.fromJson(Map<String, dynamic> json) => FloorPlan(
        id: json['id'] as String? ?? '',
        buildingId: json['buildingId'] as String? ?? '',
        level: json['level'] as int? ?? 1,
        label: json['label'] as String? ?? 'Ground Floor',
        width: (json['width'] as num?)?.toDouble() ??
            SafetyConstants.defaultFloorWidth,
        height: (json['height'] as num?)?.toDouble() ??
            SafetyConstants.defaultFloorHeight,
        imagePath: json['imagePath'] as String?,
        zones: (json['zones'] as List<dynamic>? ?? [])
            .map((e) => FloorZone.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        markers: (json['markers'] as List<dynamic>? ?? [])
            .map((e) => SafetyMarker.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        routes: (json['routes'] as List<dynamic>? ?? [])
            .map((e) =>
                EvacuationRoute.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
      );
}
