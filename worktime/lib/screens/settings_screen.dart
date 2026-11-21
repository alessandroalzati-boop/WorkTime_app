import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';

import '../services/background_service.dart';
import '../widgets/app_widgets.dart';
import 'schedule_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final ImagePicker _picker = ImagePicker();

  bool _isPicking = false;

  // Seleziona una fotografia dal dispositivo.
  Future<void> _selectBackground() async {
    if (_isPicking) return;

    setState(() {
      _isPicking = true;
    });

    try {
      final pickedImage = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 1600,
      );

      if (pickedImage == null) return;

      final imageBytes = await pickedImage.readAsBytes();

      if (imageBytes.isEmpty) {
        throw Exception('Immagine non valida.');
      }

      await BackgroundService.instance.setBackground(imageBytes);

      if (!mounted) return;

      setState(() {});

      _showMessage('Sfondo personalizzato salvato!');
    } catch (error) {
      if (!mounted) return;

      _showMessage('Errore durante la selezione: $error');
    } finally {
      if (mounted) {
        setState(() {
          _isPicking = false;
        });
      }
    }
  }

  // Ripristina lo sfondo originale.
  Future<void> _removeBackground() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Ripristinare lo sfondo?'),
          content: const Text(
            'La fotografia personalizzata verrà rimossa '
            'e tornerà lo sfondo originale di WorkTime.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Annulla'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Ripristina'),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    try {
      await BackgroundService.instance.removeBackground();

      if (!mounted) return;

      setState(() {});

      _showMessage('Sfondo originale ripristinato!');
    } catch (error) {
      if (!mounted) return;

      _showMessage('Errore durante il ripristino: $error');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final backgroundImage = BackgroundService.instance.imageBytes;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const AppHeader(
            title: 'Impostazioni',
            subtitle: 'Personalizza WorkTime',
          ),

          const SizedBox(height: 25),

          // Profilo personale.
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

          // Personalizzazione dello sfondo.
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(17),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.wallpaper_outlined, color: appGreen, size: 25),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Sfondo personalizzato',
                            style: TextStyle(
                              color: appText,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: 3),
                          Text(
                            'Scegli una fotografia dal dispositivo',
                            style: TextStyle(color: appGrey, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                if (backgroundImage != null) ...[
                  const SizedBox(height: 16),

                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.memory(
                      backgroundImage,
                      width: double.infinity,
                      height: 150,
                      fit: BoxFit.cover,
                      gaplessPlayback: true,
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'Sfondo attualmente selezionato',
                    style: TextStyle(color: appGrey, fontSize: 12),
                  ),
                ],

                const SizedBox(height: 16),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _isPicking ? null : _selectBackground,
                    icon: _isPicking
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.photo_library_outlined),
                    label: Text(
                      _isPicking ? 'Caricamento...' : 'Seleziona immagine',
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: appGreen,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                    ),
                  ),
                ),

                if (backgroundImage != null) ...[
                  const SizedBox(height: 8),

                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _isPicking ? null : _removeBackground,
                      icon: const Icon(Icons.restore),
                      label: const Text('Ripristina sfondo originale'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: appGreen,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),

          _SettingsTile(
            icon: Icons.notifications_outlined,
            title: 'Notifiche',
            subtitle: 'Promemoria e avvisi',
            onTap: () {
              _showMessage('Notifiche: funzione da implementare');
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
              _showMessage('Archivio locale: funzione da implementare');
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
