class ScannedDevice {
  final String id;
  final String name;
  final int rssi;
  final DateTime lastSeen;

  const ScannedDevice({
    required this.id,
    required this.name,
    required this.rssi,
    required this.lastSeen,
  });

  ScannedDevice copyWith({String? name, int? rssi, DateTime? lastSeen}) {
    return ScannedDevice(
      id: id,
      name: name ?? this.name,
      rssi: rssi ?? this.rssi,
      lastSeen: lastSeen ?? this.lastSeen,
    );
  }
}
