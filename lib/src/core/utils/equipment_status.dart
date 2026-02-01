

enum EquipmentStatus {
  operativo('operativo'),
  mantenimiento('mantenimiento'),
  critico('critico');

  final String value;
  const EquipmentStatus(this.value);

  static EquipmentStatus fromString(String value) {
    return EquipmentStatus.values.firstWhere(
      (e) => e.value == value,
      orElse: () => EquipmentStatus.operativo,
    );
  }
}
