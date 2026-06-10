/// Konfigurasi kapasitas slot pickup per jam.
abstract final class PickupSlotConfig {
  static const maxOrdersPerHour = 10;
  static const slotDuration = Duration(hours: 1);
}
