import 'package:material_ui/material_ui.dart';

import '../widgets/app_widgets.dart';
import '../widgets/summary_card.dart';

class MonthlyScreen extends StatelessWidget {
  const MonthlyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final weeks = [
      {'name': 'Settimana 1', 'hours': 32.0},
      {'name': 'Settimana 2', 'hours': 38.0},
      {'name': 'Settimana 3', 'hours': 35.0},
      {'name': 'Settimana 4', 'hours': 28.0},
    ];

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const AppHeader(
            title: 'Riepilogo mensile',
            subtitle: 'Controlla le tue ore lavorative',
          ),

          const SizedBox(height: 25),

          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(Icons.chevron_left, color: appGreen),
                Text(
                  'Novembre 2026',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: appText,
                  ),
                ),
                Icon(Icons.chevron_right, color: appGreen),
              ],
            ),
          ),

          const SizedBox(height: 20),

          const SummaryCard(
            title: 'Ore totali',
            value: '133h',
            subtitle: 'Ore lavorate nel mese',
            icon: Icons.access_time,
          ),

          const SizedBox(height: 12),

          const Row(
            children: [
              Expanded(
                child: SummaryCard(
                  title: 'Giornate',
                  value: '18',
                  subtitle: 'Giorni lavorati',
                  icon: Icons.calendar_today,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: SummaryCard(
                  title: 'Media',
                  value: '7h 23m',
                  subtitle: 'Al giorno',
                  icon: Icons.trending_up,
                ),
              ),
            ],
          ),

          const SizedBox(height: 28),

          const SectionTitle(title: 'Andamento settimanale'),

          const SizedBox(height: 15),

          ...weeks.map((week) {
            final hours = week['hours'] as double;

            return Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        week['name'] as String,
                        style: const TextStyle(
                          color: appText,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        '${hours.toInt()} ore',
                        style: const TextStyle(
                          color: appGreen,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 9),

                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: LinearProgressIndicator(
                      value: hours / 40,
                      minHeight: 10,
                      backgroundColor: const Color(0xFFE2EAE5),
                      valueColor: const AlwaysStoppedAnimation<Color>(appGreen),
                    ),
                  ),
                ],
              ),
            );
          }),

          const SizedBox(height: 10),

          const EmptyState(
            icon: Icons.bar_chart,
            title: 'Statistiche aggiuntive',
            description:
                'Qui potremo aggiungere grafici e confronti tra i mesi.',
          ),
        ],
      ),
    );
  }
}
