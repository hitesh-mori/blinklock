class TimeUtils {
  static String formatTimeDisplay(int totalSeconds) {
    if (totalSeconds >= 3600) {
      final hours = totalSeconds ~/ 3600;
      final mins = (totalSeconds % 3600) ~/ 60;
      final secs = totalSeconds % 60;
      if (mins == 0 && secs == 0) return '${hours}h';
      if (secs == 0) return '${hours}h ${mins}m';
      return '${hours}h ${mins}m ${secs}s';
    } else if (totalSeconds >= 60) {
      final mins = totalSeconds ~/ 60;
      final secs = totalSeconds % 60;
      if (secs == 0) return '${mins}m';
      return '${mins}m ${secs}s';
    } else {
      return '${totalSeconds}s';
    }
  }
}
