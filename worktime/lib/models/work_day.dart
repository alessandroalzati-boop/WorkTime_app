class WorkDay {
  final DateTime date;
  final String startTime;
  final String endTime;
  final int breakMinutes;
  final int workedMinutes;

  const WorkDay({
    required this.date,
    required this.startTime,
    required this.endTime,
    this.breakMinutes = 60,
    required this.workedMinutes,
  });

  String get formattedHours {
    final hours = workedMinutes ~/ 60;
    final minutes = workedMinutes % 60;

    return '${hours}h ${minutes.toString().padLeft(2, '0')}m';
  }

  String get formattedDate {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }
}