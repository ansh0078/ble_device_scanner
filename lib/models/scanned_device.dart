class ScannedDevice {
  final String id;
  final String name;
  final int rssi;
  final DateTime lastSeen;
  final List<String> services;

  const ScannedDevice({
    required this.id,
    required this.name,
    required this.rssi,
    required this.lastSeen,
    this.services = const [],
  });

  ScannedDevice copyWith({
    String? name,
    int? rssi,
    DateTime? lastSeen,
    List<String>? services,
  }) {
    return ScannedDevice(
      id: id,
      name: name ?? this.name,
      rssi: rssi ?? this.rssi,
      lastSeen: lastSeen ?? this.lastSeen,
      services: services ?? this.services,
    );
  }
}
