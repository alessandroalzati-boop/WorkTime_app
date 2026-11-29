
import 'dart:async';

import 'package:flutter/material.dart';

import '../models/work_day.dart';
import '../services/database_services.dart';
import '../widgets/app_widgets.dart';
import '../widgets/summary_card.dart';

class MonthlyScreen extends StatefulWidget {
  const MonthlyScreen({super.key});

  @override
  State<MonthlyScreen> createState() => _MonthlyScreenState();
}

class _MonthlyScreenState extends State<MonthlyScreen> {
  DateTime _selectedMonth = DateTime.now();

  List<WorkDay> _allDays = [];

  Timer? _refreshTimer;

  bool _isLoading = true;
  String? _error;

  final List<String> _monthNames = [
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

  @override
  void initState() {
    super.initState();

    _loadDays();

    // Aggiorna il riepilogo ogni minuto.
    _refreshTimer = Timer.periodic(
      const Duration(minutes: 1),
      (_) => _loadDays(),
    );
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  // Recupera le giornate dal database.
  Future<void> _loadDays() async {
    try {
      final days = await DatabaseService.instance.getAllWorkDays();

      if (!mounted) return;

      setState(() {
        _allDays = days;
        _error = null;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _error = error.toString();
        _isLoading = false;
      });
    }
  }

  // Cambia mese.
  void _changeMonth(int difference) {
    setState(() {
      _selectedMonth = DateTime(
        _selectedMonth.year,
        _selectedMonth.month + difference,
      );
    });
  }

  // Restituisce le giornate del mese selezionato.
  List<WorkDay> get _monthDays {
    return _allDays.where((day) {
      return day.date.year == _selectedMonth.year &&
          day.date.month == _selectedMonth.month;
    }).toList();
  }

  // Calcola i minuti totali del mese.
  int get _totalMinutes {
    return _monthDays.fold(
      0,
      (total, day) => total + day.workedMinutes,
    );
  }

  // Calcola le giornate lavorate.
  int get _totalDays {
    return _monthDays.length;
  }

  // Calcola la media giornaliera.
  int get _averageMinutes {
    if (_totalDays == 0) return 0;

    return (_totalMinutes / _totalDays).round();
  }

  // Divide le ore nelle settimane del mese.
  Map<int, int> get _weeklyMinutes {
    final Map<int, int> weeks = {};

    for (final day in _monthDays) {
      final firstDay = DateTime(
        _selectedMonth.year,
        _selectedMonth.month,
        1,
      );

      // La settimana inizia di lunedì.
      final offset = firstDay.weekday - 1;

      final weekNumber = ((day.date.day + offset - 1) ~/ 7) + 1;

      weeks[weekNumber] =
          (weeks[weekNumber] ?? 0) + day.workedMinutes;
    }

    return weeks;
  }

  // Numero di settimane presenti nel mese.
  int get _numberOfWeeks {
    final firstDay = DateTime(
      _selectedMonth.year,
      _selectedMonth.month,
      1,
    );

    final daysInMonth = DateTime(
      _selectedMonth.year,
      _selectedMonth.month + 1,
      0,
    ).day;

    return ((firstDay.weekday - 1 + daysInMonth - 1) ~/ 7) + 1;
  }

  // Converte i minuti in ore e minuti.
  String _formatDuration(int minutes) {
    final hours = minutes ~/ 60;
    final remainingMinutes = minutes % 60;

    return '${hours}h ${remainingMinutes.toString().padLeft(2, '0')}m';
  }

  String get _formattedMonth {
    return '${_monthNames[_selectedMonth.month - 1]} '
        '${_selectedMonth.year}';
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: appGreen),
      );
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                size: 45,
                color: Colors.red,
              ),
              const SizedBox(height: 12),
              const Text('Errore nel caricamento del riepilogo'),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () {
                  setState(() {
                    _isLoading = true;
                  });
                  _loadDays();
                },
                child: const Text('Riprova'),
              ),
            ],
          ),
        ),
      );
    }

    final weeklyData = _weeklyMinutes;

    return SafeArea(
      child: RefreshIndicator(
        color: appGreen,
        onRefresh: _loadDays,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          children: [
            const AppHeader(
              title: 'Riepilogo mensile',
              subtitle: 'Controlla le tue ore lavorative',
            ),

            const SizedBox(height: 25),

            // Selezione del mese.
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: () => _changeMonth(-1),
                    icon: const Icon(
                      Icons.chevron_left,
                      color: appGreen,
                    ),
                  ),
                  Text(
                    _formattedMonth,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: appText,
                    ),
                  ),
                  IconButton(
                    onPressed: () => _changeMonth(1),
                    icon: const Icon(
                      Icons.chevron_right,
                      color: appGreen,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Ore totali.
            SummaryCard(
              title: 'Ore totali',
              value: _formatDuration(_totalMinutes),
              subtitle: 'Ore lavorate nel mese',
              icon: Icons.access_time,
            ),

            const SizedBox(height: 12),

            // Giornate e media.
            Row(
              children: [
                Expanded(
                  child: SummaryCard(
                    title: 'Giornate',
                    value: '$_totalDays',
                    subtitle: 'Giorni lavorati',
                    icon: Icons.calendar_today,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SummaryCard(
                    title: 'Media',
                    value: _formatDuration(_averageMinutes),
                    subtitle: 'Al giorno',
                    icon: Icons.trending_up,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 28),

            const SectionTitle(
              title: 'Andamento settimanale',
            ),

            const SizedBox(height: 15),

            if (_totalDays == 0)
              const EmptyState(
                icon: Icons.bar_chart,
                title: 'Nessuna giornata registrata',
                description:
                    'Non ci sono ancora ore lavorate per questo mese.',
              )
            else
              ...List.generate(_numberOfWeeks, (index) {
                final weekNumber = index + 1;
                final minutes = weeklyData[weekNumber] ?? 0;

                // Barra proporzionata a 40 ore settimanali.
                final progress = (minutes / 2400).clamp(0.0, 1.0);

                return Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Settimana $weekNumber',
                            style: const TextStyle(
                              color: appText,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            _formatDuration(minutes),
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
                          value: progress,
                          minHeight: 10,
                          backgroundColor: const Color(0xFFE2EAE5),
                          valueColor:
                              const AlwaysStoppedAnimation<Color>(
                            appGreen,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),

            const SizedBox(height: 10),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F1EC),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: appGreen,
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'I dati vengono calcolati automaticamente '
                      'dalle giornate salvate in SQLite.',
                      style: TextStyle(
                        color: appText,
                        fontSize: 13,
                      ),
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
