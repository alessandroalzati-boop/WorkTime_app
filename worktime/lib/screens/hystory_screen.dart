import 'package:material_ui/material_ui.dart';

import '../models/work_day.dart';
import '../widgets/app_widgets.dart';
import 'work_details_screen.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  static final List<WorkDay> _days = [
    WorkDay(
      date: DateTime(2026, 11, 20),
      startTime: '09:00',
      endTime: '17:30',
      breakMinutes: 60,
      workedMinutes: 450,
    ),
    WorkDay(
      date: DateTime(2026, 11, 19),
      startTime: '08:30',
      endTime: '17:00',
      breakMinutes: 60,
      workedMinutes: 450,
    ),
    WorkDay(
      date: DateTime(2026, 11, 18),
      startTime: '09:00',
      endTime: '16:00',
      breakMinutes: 60,
      workedMinutes: 360,
    ),
    WorkDay(
      date: DateTime(2026, 11, 17),
      startTime: '08:45',
      endTime: '17:15',
      breakMinutes: 60,
      workedMinutes: 450,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const AppHeader(
            title: 'Storico',
            subtitle: 'Tutte le tue giornate lavorative',
          ),

          const SizedBox(height: 25),

          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: appGreen,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Giornate registrate',
                  style: TextStyle(color: Colors.white70),
                ),
                SizedBox(height: 8),
                Text(
                  '4 giornate',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 27,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),

          const SectionTitle(title: 'Novembre 2026'),

          const SizedBox(height: 12),

          ..._days.map(
            (day) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _HistoryItem(
                day: day,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => WorkDetailsScreen(day: day),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryItem extends StatelessWidget {
  final WorkDay day;
  final VoidCallback onTap;

  const _HistoryItem({required this.day, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(17),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F1EC),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.work_outline, color: appGreen),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      day.formattedDate,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: appText,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${day.startTime} - ${day.endTime}',
                      style: const TextStyle(color: appGrey, fontSize: 13),
                    ),
                  ],
                ),
              ),

              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    day.formattedHours,
                    style: const TextStyle(
                      color: appGreen,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: appGrey),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
