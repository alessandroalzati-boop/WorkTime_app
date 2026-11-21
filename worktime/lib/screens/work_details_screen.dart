import 'package:material_ui/material_ui.dart';

import '../models/work_day.dart';
import '../widgets/app_widgets.dart';

class WorkDetailsScreen extends StatelessWidget {
  final WorkDay day;

  const WorkDetailsScreen({super.key, required this.day});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appBackground,
      appBar: AppBar(
        backgroundColor: appBackground,
        title: const Text('Dettaglio turno'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              color: appGreen,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.check_circle_outline,
                  color: Colors.white,
                  size: 38,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Giornata completata',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
                const SizedBox(height: 8),
                Text(
                  day.formattedHours,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 35,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  day.formattedDate,
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),

          const Text(
            'Informazioni turno',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: appText,
            ),
          ),

          const SizedBox(height: 15),

          _DetailRow(icon: Icons.login, title: 'Entrata', value: day.startTime),

          _DetailRow(icon: Icons.logout, title: 'Uscita', value: day.endTime),

          _DetailRow(
            icon: Icons.coffee_outlined,
            title: 'Pausa',
            value: '${day.breakMinutes} minuti',
          ),

          _DetailRow(
            icon: Icons.access_time,
            title: 'Tempo lavorato',
            value: day.formattedHours,
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, color: appGreen, size: 23),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: appText,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold, color: appText),
          ),
        ],
      ),
    );
  }
}
