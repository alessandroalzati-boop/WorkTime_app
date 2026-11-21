import 'package:material_ui/material_ui.dart';

import '../widgets/app_widgets.dart';
import 'schedule_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const AppHeader(
            title: 'Impostazioni',
            subtitle: 'Personalizza WorkTime',
          ),

          const SizedBox(height: 25),

          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: appGreen,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              children: [
                CircleAvatar(
                  radius: 27,
                  backgroundColor: Colors.white,
                  child: Icon(Icons.person, color: appGreen, size: 30),
                ),
                SizedBox(width: 15),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Il mio profilo',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Gestione personale',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          const SectionTitle(title: 'Preferenze'),

          const SizedBox(height: 10),

          _SettingsTile(
            icon: Icons.schedule,
            title: 'Orario di lavoro',
            subtitle: 'Entrata, uscita e pausa',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ScheduleScreen()),
              );
            },
          ),

          _SettingsTile(
            icon: Icons.notifications_outlined,
            title: 'Notifiche',
            subtitle: 'Promemoria e avvisi',
            onTap: () {
              _showMessage(context, 'Notifiche: funzione da implementare');
            },
          ),

          _SettingsTile(
            icon: Icons.palette_outlined,
            title: 'Aspetto',
            subtitle: 'Personalizzazione grafica',
            onTap: () {
              _showMessage(context, 'Tema scuro: funzione da implementare');
            },
          ),

          const SizedBox(height: 25),

          const SectionTitle(title: 'Informazioni'),

          const SizedBox(height: 10),

          _SettingsTile(
            icon: Icons.info_outline,
            title: 'Informazioni sull’app',
            subtitle: 'Versione e dettagli',
            onTap: () {
              showAboutDialog(
                context: context,
                applicationName: 'WorkTime',
                applicationVersion: '1.0.0',
                applicationLegalese: 'Gestione delle ore lavorative',
              );
            },
          ),

          _SettingsTile(
            icon: Icons.storage_outlined,
            title: 'Dati e archivio',
            subtitle: 'Gestione delle registrazioni',
            onTap: () {
              _showMessage(
                context,
                'Archivio locale: funzione da implementare',
              );
            },
          ),

          const SizedBox(height: 25),

          const Center(
            child: Text(
              'WorkTime v1.0.0',
              style: TextStyle(color: appGrey, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 17, vertical: 5),
        leading: Icon(icon, color: appGreen, size: 24),
        title: Text(
          title,
          style: const TextStyle(color: appText, fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(color: appGrey, fontSize: 12),
        ),
        trailing: const Icon(Icons.chevron_right, color: appGrey),
      ),
    );
  }
}
