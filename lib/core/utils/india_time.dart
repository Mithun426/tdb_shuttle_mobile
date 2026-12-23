class IndiaTime {
  IndiaTime._();

  static const Duration offset = Duration(hours: 5, minutes: 30);

  static DateTime toIst(DateTime time) =>
      time.isUtc ? time.add(offset) : DateTime.utc(
            time.year,
            time.month,
            time.day,
            time.hour,
            time.minute,
            time.second,
          );

  static String formatDate(DateTime time) {
    final ist = toIst(time);
    return '${ist.year}-${ist.month.toString().padLeft(2, '0')}-${ist.day.toString().padLeft(2, '0')}';
  }

  static String formatTime(DateTime time) {
    final ist = toIst(time);
    return '${ist.hour.toString().padLeft(2, '0')}:${ist.minute.toString().padLeft(2, '0')} IST';
  }

  static bool hasDeparted(DateTime departureTime) {
    final now = DateTime.now();
    final nowIst = now.isUtc
        ? now.add(offset)
        : DateTime.utc(now.year, now.month, now.day, now.hour, now.minute);
    final departureIst = toIst(departureTime);
    return departureIst.isBefore(nowIst);
  }
}
