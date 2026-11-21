import 'dart:async';

import 'package:flutter/material.dart';

void main() {
  runApp(const WorkTimeApp());
}

// COLORI
const Color verde = Color(0xFF397A65);
const Color sfondo = Color(0xFFF5F7F6);
const Color testo = Color(0xFF26332D);

// APP PRINCIPALE
class WorkTimeApp extends StatelessWidget {
  const WorkTimeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'WorkTime',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: sfondo,
        colorScheme: ColorScheme.fromSeed(seedColor: verde),
        appBarTheme: const AppBarTheme(
          backgroundColor: sfondo,
          foregroundColor: testo,
          elevation: 0,
        ),
      ),
      home: const MainNavigation(),
    );
  }
}

// MODELLO DI UN TURNO
class WorkDay {
  final DateTime data;
  final DateTime entrata;
  final DateTime uscita;
  final Duration durata;

  WorkDay({
    required this.data,
    required this.entrata,
    required this.uscita,
    required this.durata,
  });
}

// NAVIGAZIONE PRINCIPALE
class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int paginaSelezionata = 0;

  DateTime? inizioTurno;
  DateTime? fineTurno;

  Duration tempoTrascorso = Duration.zero;

  Timer? timer;

  final List<WorkDay> storico = [];

  bool get turnoAttivo => inizioTurno != null && fineTurno == null;

  Duration get oreLavorate {
    final minuti = tempoTrascorso.inMinutes - 60;
    return Duration(minutes: minuti > 0 ? minuti : 0);
  }

  void iniziaTurno() {
    setState(() {
      inizioTurno = DateTime.now();
      fineTurno = null;
      tempoTrascorso = Duration.zero;
    });

    timer?.cancel();

    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (inizioTurno != null && mounted) {
        setState(() {
          tempoTrascorso = DateTime.now().difference(inizioTurno!);
        });
      }
    });
  }

  void terminaTurno() {
    if (inizioTurno == null) return;

    final uscita = DateTime.now();
    final durata = uscita.difference(inizioTurno!);
    final minutiLavorati = durata.inMinutes - 60;

    setState(() {
      fineTurno = uscita;

      storico.insert(
        0,
        WorkDay(
          data: inizioTurno!,
          entrata: inizioTurno!,
          uscita: uscita,
          durata: Duration(minutes: minutiLavorati > 0 ? minutiLavorati : 0),
        ),
      );

      tempoTrascorso = durata;
      inizioTurno = null;
    });

    timer?.cancel();
    timer = null;
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pagine = [
      HomeScreen(
        turnoAttivo: turnoAttivo,
        tempoTrascorso: tempoTrascorso,
        oreLavorate: oreLavorate,
        inizioTurno: inizioTurno,
        onInizia: iniziaTurno,
        onTermina: terminaTurno,
        storico: storico,
      ),
      HistoryScreen(storico: storico),
      MonthlyScreen(storico: storico),
      const SettingsScreen(),
    ];

    return Scaffold(
      body: SafeArea(child: pagine[paginaSelezionata]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: paginaSelezionata,
        onDestinationSelected: (index) {
          setState(() {
            paginaSelezionata = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(icon: Icon(Icons.history), label: 'Storico'),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            label: 'Mensile',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            label: 'Impostazioni',
          ),
        ],
      ),
    );
  }
}

// SCHERMATA HOME
class HomeScreen extends StatelessWidget {
  final bool turnoAttivo;
  final Duration tempoTrascorso;
  final Duration oreLavorate;
  final DateTime? inizioTurno;
  final VoidCallback onInizia;
  final VoidCallback onTermina;
  final List<WorkDay> storico;

  const HomeScreen({
    super.key,
    required this.turnoAttivo,
    required this.tempoTrascorso,
    required this.oreLavorate,
    required this.inizioTurno,
    required this.onInizia,
    required this.onTermina,
    required this.storico,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(22),
      children: [
        const Text(
          'WorkTime',
          style: TextStyle(
            fontSize: 27,
            fontWeight: FontWeight.bold,
            color: testo,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Gestisci le tue ore lavorative.',
          style: TextStyle(color: Colors.grey.shade600),
        ),
        const SizedBox(height: 28),

        // TIMER
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            children: [
              Icon(
                turnoAttivo ? Icons.timer : Icons.access_time_rounded,
                color: verde,
                size: 45,
              ),
              const SizedBox(height: 14),
              Text(
                turnoAttivo ? 'Turno in corso' : 'Pronto per iniziare?',
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 15),
              Text(
                formattaDurata(tempoTrascorso),
                style: const TextStyle(
                  fontSize: 43,
                  fontWeight: FontWeight.bold,
                  color: verde,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                turnoAttivo && inizioTurno != null
                    ? 'Entrata: ${formattaOra(inizioTurno!)}'
                    : 'Tempo trascorso del turno',
                style: TextStyle(color: Colors.grey.shade600),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton.icon(
                  onPressed: turnoAttivo ? onTermina : onInizia,
                  icon: Icon(turnoAttivo ? Icons.stop : Icons.play_arrow),
                  label: Text(turnoAttivo ? 'Termina turno' : 'Inizia turno'),
                  style: FilledButton.styleFrom(
                    backgroundColor: turnoAttivo ? Colors.red.shade600 : verde,
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 26),

        const Text(
          'Riepilogo di oggi',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 14),

        Row(
          children: [
            Expanded(
              child: SummaryCard(
                titolo: 'Ore lavorate',
                valore: formattaOre(oreLavorate),
                icona: Icons.work_outline,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: SummaryCard(
                titolo: 'Pausa pranzo',
                valore: '1 ora',
                icona: Icons.restaurant_outlined,
              ),
            ),
          ],
        ),

        const SizedBox(height: 26),

        const Text(
          'Ultimo turno',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),

        if (storico.isEmpty)
          const EmptyState(messaggio: 'Non hai ancora registrato nessun turno.')
        else
          WorkDayCard(giorno: storico.first),
      ],
    );
  }
}

// SCHERMATA STORICO
class HistoryScreen extends StatelessWidget {
  final List<WorkDay> storico;

  const HistoryScreen({super.key, required this.storico});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Storico',
            style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            'Tutti i tuoi turni lavorativi.',
            style: TextStyle(color: Colors.grey.shade600),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: storico.isEmpty
                ? const EmptyState(
                    messaggio: 'Non ci sono ancora turni registrati.',
                  )
                : ListView.separated(
                    itemCount: storico.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      return WorkDayCard(giorno: storico[index]);
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

// SCHERMATA RIEPILOGO MENSILE
class MonthlyScreen extends StatelessWidget {
  final List<WorkDay> storico;

  const MonthlyScreen({super.key, required this.storico});

  @override
  Widget build(BuildContext context) {
    final oggi = DateTime.now();

    final turniMese = storico.where((giorno) {
      return giorno.data.year == oggi.year && giorno.data.month == oggi.month;
    }).toList();

    final totaleMinuti = turniMese.fold<int>(
      0,
      (totale, giorno) => totale + giorno.durata.inMinutes,
    );

    final media = turniMese.isEmpty ? 0 : totaleMinuti ~/ turniMese.length;

    return ListView(
      padding: const EdgeInsets.all(22),
      children: [
        const Text(
          'Riepilogo mensile',
          style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        Text(
          'La tua attività lavorativa.',
          style: TextStyle(color: Colors.grey.shade600),
        ),
        const SizedBox(height: 26),

        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: verde,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Totale ore lavorate',
                style: TextStyle(color: Colors.white70, fontSize: 16),
              ),
              const SizedBox(height: 12),
              Text(
                formattaOre(Duration(minutes: totaleMinuti)),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 38,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${nomeMese(oggi.month)} ${oggi.year}',
                style: const TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ),

        const SizedBox(height: 18),

        Row(
          children: [
            Expanded(
              child: SummaryCard(
                titolo: 'Giorni lavorati',
                valore: '${turniMese.length}',
                icona: Icons.calendar_today_outlined,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SummaryCard(
                titolo: 'Media giornaliera',
                valore: formattaOre(Duration(minutes: media)),
                icona: Icons.trending_up,
              ),
            ),
          ],
        ),

        const SizedBox(height: 24),

        const Text(
          'Dettaglio del mese',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),

        if (turniMese.isEmpty)
          const EmptyState(
            messaggio: 'Non ci sono ancora dati per questo mese.',
          )
        else
          ...turniMese.map(
            (giorno) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: WorkDayCard(giorno: giorno),
            ),
          ),
      ],
    );
  }
}

// SCHERMATA IMPOSTAZIONI
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(22),
      children: [
        const Text(
          'Impostazioni',
          style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        Text(
          'Personalizza WorkTime.',
          style: TextStyle(color: Colors.grey.shade600),
        ),
        const SizedBox(height: 26),

        const SettingsTile(
          icona: Icons.restaurant_outlined,
          titolo: 'Pausa pranzo',
          descrizione: 'Deduzione automatica di 1 ora',
          valore: '60 min',
        ),

        const SettingsTile(
          icona: Icons.access_time,
          titolo: 'Orario lavorativo',
          descrizione: 'Monitora il tempo del tuo turno',
        ),

        const SettingsTile(
          icona: Icons.storage_outlined,
          titolo: 'Archiviazione',
          descrizione: 'Dati salvati localmente sul dispositivo',
        ),

        const SettingsTile(
          icona: Icons.info_outline,
          titolo: 'Informazioni',
          descrizione: 'WorkTime - Gestione delle ore lavorative',
        ),

        const SizedBox(height: 24),

        const Center(
          child: Text('WorkTime v1.0.0', style: TextStyle(color: Colors.grey)),
        ),
      ],
    );
  }
}

// COMPONENTE RIEPILOGO
class SummaryCard extends StatelessWidget {
  final String titolo;
  final String valore;
  final IconData icona;

  const SummaryCard({
    super.key,
    required this.titolo,
    required this.valore,
    required this.icona,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icona, color: verde, size: 25),
          const SizedBox(height: 14),
          Text(
            titolo,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
          ),
          const SizedBox(height: 6),
          Text(
            valore,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: testo,
            ),
          ),
        ],
      ),
    );
  }
}

// COMPONENTE SINGOLO TURNO
class WorkDayCard extends StatelessWidget {
  final WorkDay giorno;

  const WorkDayCard({super.key, required this.giorno});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.calendar_month, color: verde),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  formattaData(giorno.data),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              Text(
                formattaOre(giorno.durata),
                style: const TextStyle(
                  color: verde,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const Divider(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Entrata: ${formattaOra(giorno.entrata)}'),
              Text('Uscita: ${formattaOra(giorno.uscita)}'),
            ],
          ),
        ],
      ),
    );
  }
}

// COMPONENTE IMPOSTAZIONI
class SettingsTile extends StatelessWidget {
  final IconData icona;
  final String titolo;
  final String descrizione;
  final String? valore;

  const SettingsTile({
    super.key,
    required this.icona,
    required this.titolo,
    required this.descrizione,
    this.valore,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(14),
        leading: Icon(icona, color: verde, size: 27),
        title: Text(
          titolo,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(descrizione),
        trailing: valore != null
            ? Text(
                valore!,
                style: const TextStyle(
                  color: verde,
                  fontWeight: FontWeight.bold,
                ),
              )
            : const Icon(Icons.chevron_right),
      ),
    );
  }
}

// SCHERMATA VUOTA
class EmptyState extends StatelessWidget {
  final String messaggio;

  const EmptyState({super.key, required this.messaggio});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Icon(Icons.inbox_outlined, size: 40, color: Colors.grey.shade400),
          const SizedBox(height: 12),
          Text(
            messaggio,
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }
}

// FUNZIONI DI SUPPORTO
String formattaDurata(Duration durata) {
  final ore = durata.inHours.toString().padLeft(2, '0');
  final minuti = (durata.inMinutes % 60).toString().padLeft(2, '0');
  final secondi = (durata.inSeconds % 60).toString().padLeft(2, '0');

  return '$ore:$minuti:$secondi';
}

String formattaOre(Duration durata) {
  return '${durata.inHours}h ${durata.inMinutes % 60}m';
}

String formattaOra(DateTime data) {
  final ore = data.hour.toString().padLeft(2, '0');
  final minuti = data.minute.toString().padLeft(2, '0');

  return '$ore:$minuti';
}

String formattaData(DateTime data) {
  final giorno = data.day.toString().padLeft(2, '0');
  final mese = data.month.toString().padLeft(2, '0');

  return '$giorno/$mese/${data.year}';
}

String nomeMese(int mese) {
  const mesi = [
    'Gennaio',
    'Febbraio',
    'Marzo',
    'Aprile',
    'Maggio',
    'Giugno',
    'Luglio',
    'Agosto',
    'Settembre',
    'Ottobre',
    'Novembre',
    'Dicembre',
  ];

  return mesi[mese - 1];
}
