import 'dart:async';

import 'package:flutter/material.dart';

import '../widgets/app_widgets.dart';
import '../widgets/summary_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  DateTime? _startTime;
  DateTime? _endTime;
  Timer? _timer;

  Duration _elapsed = Duration.zero;

  bool get _isWorking => _startTime != null && _endTime == null;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }

  // Aggiorna il tempo usando l'orario reale.
  void _updateTimer() {
    if (_startTime == null || _endTime != null) return;

    setState(() {
      _elapsed = DateTime.now().difference(_startTime!);
    });
  }

  // Avvia il turno.
  void _startWork() {
    setState(() {
      _startTime = DateTime.now();
      _endTime = null;
      _elapsed = Duration.zero;
    });

    _timer?.cancel();

    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _updateTimer());
  }

  // Termina il turno.
  void _stopWork() {
    setState(() {
      _endTime = DateTime.now();
      _elapsed = _endTime!.difference(_startTime!);
    });

    _timer?.cancel();
  }

  // Quando torni nell'app, ricalcola il tempo.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _isWorking) {
      _updateTimer();
    }
  }

  // Formatta il timer in ore, minuti e secondi.
  String get _formattedTime {
    final hours = _elapsed.inHours;
    final minutes = _elapsed.inMinutes.remainder(60);
    final seconds = _elapsed.inSeconds.remainder(60);

    return '${hours.toString().padLeft(2, '0')}:'
        '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }

  String get _startFormatted {
    if (_startTime == null) return '--:--';

    return '${_startTime!.hour.toString().padLeft(2, '0')}:'
        '${_startTime!.minute.toString().padLeft(2, '0')}';
  }

  String get _endFormatted {
    if (_endTime == null) return '--:--';

    return '${_endTime!.hour.toString().padLeft(2, '0')}:'
        '${_endTime!.minute.toString().padLeft(2, '0')}';
  }

  // Calcola le ore lavorate escludendo 60 minuti di pausa.
  Duration get _workedTime {
    final minutes = _elapsed.inMinutes - 60;

    return Duration(minutes: minutes > 0 ? minutes : 0);
  }

  String get _formattedWorkedTime {
    final hours = _workedTime.inHours;
    final minutes = _workedTime.inMinutes.remainder(60);

    return '${hours}h ${minutes.toString().padLeft(2, '0')}m';
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AppHeader(
              title: 'WorkTime',
              subtitle: 'La tua giornata lavorativa',
            ),

            const SizedBox(height: 28),

            const Text(
              'Buongiorno!',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: appText,
              ),
            ),

            const SizedBox(height: 5),

            const Text(
              'Pronto per iniziare la giornata?',
              style: TextStyle(color: appGrey),
            ),

            const SizedBox(height: 25),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(25),
              decoration: BoxDecoration(
                color: appGreen,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                children: [
                  const Text(
                    'TEMPO DI LAVORO',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                      letterSpacing: 1.2,
                    ),
                  ),

                  const SizedBox(height: 15),

                  Text(
                    _formattedTime,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 42,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    _isWorking
                        ? 'Turno in corso'
                        : _endTime != null
                        ? 'Turno terminato'
                        : 'Nessun turno attivo',
                    style: const TextStyle(color: Colors.white70, fontSize: 14),
                  ),

                  const SizedBox(height: 25),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _isWorking ? _stopWork : _startWork,
                      icon: Icon(_isWorking ? Icons.stop : Icons.play_arrow),
                      label: Text(
                        _isWorking ? 'Termina turno' : 'Inizia turno',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: appGreen,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            const SectionTitle(title: 'Riepilogo di oggi'),

            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: SummaryCard(
                    title: 'Entrata',
                    value: _startFormatted,
                    subtitle: 'Orario di ingresso',
                    icon: Icons.login,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SummaryCard(
                    title: 'Uscita',
                    value: _endFormatted,
                    subtitle: 'Orario di uscita',
                    icon: Icons.logout,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 15),

            SummaryCard(
              title: 'Ore lavorate',
              value: _formattedWorkedTime,
              subtitle: 'Totale, pausa di 60 minuti esclusa',
              icon: Icons.access_time,
            ),

            const SizedBox(height: 25),

            const SectionTitle(title: 'Attività recente'),

            const SizedBox(height: 12),

            if (_startTime == null)
              const EmptyState(
                icon: Icons.work_outline,
                title: 'Nessuna attività',
                description: 'Le tue giornate lavorative appariranno qui.',
              )
            else
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.work_outline, color: appGreen),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        '${_startFormatted} - ${_endFormatted}',
                        style: const TextStyle(
                          color: appText,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      _isWorking ? 'In corso' : _formattedWorkedTime,
                      style: const TextStyle(
                        color: appGreen,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
