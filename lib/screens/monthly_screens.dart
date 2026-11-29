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

  final Set<int> _expandedWeeks = {};

  final List<String> _monthNames = [
    'Gennaio', 'Febbraio', 'Marzo', 'Aprile', 'Maggio', 'Giugno',
    'Luglio', 'Agosto', 'Settembre', 'Ottobre', 'Novembre', 'Dicembre',
  ];

  @override
  void initState() {
    super.initState();
    _loadDays();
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

  void _changeMonth(int difference) {
    setState(() {
      _selectedMonth = DateTime(
        _selectedMonth.year,
        _selectedMonth.month + difference,
      );
      _expandedWeeks.clear();
    });
  }

  // Giorni del mese AGGREGATI per data (somma minuti se più turni).
  List<WorkDay> get _monthDays {
    final Map<String, WorkDay> aggregated = {};
    for (final day in _allDays) {
      if (day.date.year == _selectedMonth.year &&
          day.date.month == _selectedMonth.month) {
        final key = '${day.date.year}-${day.date.month}-${day.date.day}';
        if (aggregated.containsKey(key)) {
          final existing = aggregated[key]!;
          aggregated[key] = WorkDay(
            date: existing.date,
            startTime: existing.startTime,
            endTime: existing.endTime,
            breakMinutes: existing.breakMinutes,
            workedMinutes: existing.workedMinutes + day.workedMinutes,
          );
        } else {
          aggregated[key] = day;
        }
      }
    }
    return aggregated.values.toList()
      ..sort((a, b) => a.date.compareTo(b.date));
  }

  int get _totalMinutes =>
      _monthDays.fold(0, (total, day) => total + day.workedMinutes);

  int get _totalDays => _monthDays.length;

  int get _averageMinutes {
    if (_totalDays == 0) return 0;
    return (_totalMinutes / _totalDays).round();
  }

  // ============================================================
  // SETTIMANE REALI DEL CALENDARIO (lunedì-domenica)
  // ============================================================

  DateTime _mondayOfWeek(DateTime date) {
    return DateTime(date.year, date.month, date.day - (date.weekday - 1));
  }

  List<DateTime> get _weekMondays {
    final firstDay = DateTime(_selectedMonth.year, _selectedMonth.month, 1);
    final lastDay = DateTime(_selectedMonth.year, _selectedMonth.month + 1, 0);

    DateTime currentMonday = _mondayOfWeek(firstDay);
    final List<DateTime> mondays = [];

    while (currentMonday.isBefore(lastDay) ||
        currentMonday.isAtSameMomentAs(lastDay)) {
      mondays.add(currentMonday);
      currentMonday = currentMonday.add(const Duration(days: 7));
    }

    return mondays;
  }

  // Restituisce TUTTI i 7 giorni della settimana (lunedì-domenica),
  // con i dati del turno se presenti, altrimenti null.
  List<_DayWithShift> _daysForWeek(DateTime monday) {
    final firstDayOfMonth =
        DateTime(_selectedMonth.year, _selectedMonth.month, 1);
    final lastDayOfMonth =
        DateTime(_selectedMonth.year, _selectedMonth.month + 1, 0);

    final List<_DayWithShift> result = [];

    for (int i = 0; i < 7; i++) {
      final day = monday.add(Duration(days: i));

      // Salta i giorni fuori dal mese selezionato.
      if (day.isBefore(firstDayOfMonth) || day.isAfter(lastDayOfMonth)) {
        continue;
      }

      // Cerca un turno per questo giorno.
      final existing = _monthDays.firstWhere(
        (d) =>
            d.date.year == day.year &&
            d.date.month == day.month &&
            d.date.day == day.day,
        orElse: () => WorkDay(
          date: day,
          startTime: '--:--',
          endTime: '--:--',
          breakMinutes: 0,
          workedMinutes: 0,
        ),
      );

      result.add(_DayWithShift(date: day, shift: existing));
    }

    return result;
  }

  String _formatDuration(int minutes) {
    final hours = minutes ~/ 60;
    final remainingMinutes = minutes % 60;
    return '${hours}h ${remainingMinutes.toString().padLeft(2, '0')}m';
  }

  String _formatDate(DateTime date) {
    final weekDays = ['Lun', 'Mar', 'Mer', 'Gio', 'Ven', 'Sab', 'Dom'];
    return '${weekDays[date.weekday - 1]} ${date.day}';
  }

  String get _formattedMonth {
    return '${_monthNames[_selectedMonth.month - 1]} '
        '${_selectedMonth.year}';
  }

  void _toggleWeek(DateTime monday) {
    final key = monday.millisecondsSinceEpoch ~/ 1000;
    setState(() {
      if (_expandedWeeks.contains(key)) {
        _expandedWeeks.remove(key);
      } else {
        _expandedWeeks.add(key);
      }
    });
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
              const Icon(Icons.error_outline, size: 45, color: Colors.red),
              const SizedBox(height: 12),
              const Text('Errore nel caricamento del riepilogo'),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () {
                  setState(() => _isLoading = true);
                  _loadDays();
                },
                child: const Text('Riprova'),
              ),
            ],
          ),
        ),
      );
    }

    final mondays = _weekMondays;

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

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: () => _changeMonth(-1),
                    icon: const Icon(Icons.chevron_left, color: appGreen),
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
                    icon: const Icon(Icons.chevron_right, color: appGreen),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            SummaryCard(
              title: 'Ore totali',
              value: _formatDuration(_totalMinutes),
              subtitle: 'Ore lavorate nel mese',
              icon: Icons.access_time,
            ),

            const SizedBox(height: 12),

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

            const SectionTitle(title: 'Andamento settimanale'),

            const SizedBox(height: 15),

            ...mondays.asMap().entries.map((entry) {
              final index = entry.key;
              final monday = entry.value;
              final weekDays = _daysForWeek(monday);
              final minutes = weekDays.fold<int>(
                0,
                (total, item) => total + item.shift.workedMinutes,
              );
              final progress = (minutes / 2400).clamp(0.0, 1.0);
              final key = monday.millisecondsSinceEpoch ~/ 1000;
              final isExpanded = _expandedWeeks.contains(key);

              final firstDayOfMonth =
                  DateTime(_selectedMonth.year, _selectedMonth.month, 1);
              final lastDayOfMonth =
                  DateTime(_selectedMonth.year, _selectedMonth.month + 1, 0);

              final startDay =
                  monday.isBefore(firstDayOfMonth) ? 1 : monday.day;
              final sunday = monday.add(const Duration(days: 6));
              final endDay =
                  sunday.isAfter(lastDayOfMonth) ? lastDayOfMonth.day : sunday.day;
              final range = '$startDay-$endDay';

              return Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    InkWell(
                      onTap: () => _toggleWeek(monday),
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 8,
                          horizontal: 4,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      isExpanded
                                          ? Icons.keyboard_arrow_down
                                          : Icons.keyboard_arrow_right,
                                      color: appGreen,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      'Settimana ${index + 1} ($range)',
                                      style: const TextStyle(
                                        color: appText,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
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
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  appGreen,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    AnimatedCrossFade(
                      firstChild: const SizedBox.shrink(),
                      secondChild: Container(
                        margin: const EdgeInsets.only(top: 10),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF5F7F6),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Column(
                          children: weekDays.map((item) {
                            final day = item.date;
                            final shift = item.shift;
                            final hasWork = shift.workedMinutes > 0;

                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Colonna sinistra: giorno.
                                  SizedBox(
                                    width: 70,
                                    child: Text(
                                      _formatDate(day),
                                      style: TextStyle(
                                        color: hasWork ? appText : appGrey,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),

                                  // Colonna centrale: orario (se lavorato).
                                  Expanded(
                                    child: hasWork
                                        ? Text(
                                            '${shift.startTime} - ${shift.endTime}',
                                            style: const TextStyle(
                                              color: appText,
                                              fontSize: 13,
                                            ),
                                          )
                                        : const Text(
                                            '—',
                                            style: TextStyle(
                                              color: appGrey,
                                              fontSize: 13,
                                            ),
                                          ),
                                  ),

                                  // Colonna destra: ore lavorate.
                                  Text(
                                    hasWork
                                        ? _formatDuration(shift.workedMinutes)
                                        : '',
                                    style: TextStyle(
                                      color: hasWork ? appGreen : appGrey,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      crossFadeState: isExpanded
                          ? CrossFadeState.showSecond
                          : CrossFadeState.showFirst,
                      duration: const Duration(milliseconds: 250),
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
                  Icon(Icons.info_outline, color: appGreen),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Tocca una settimana per vedere tutti i giorni.',
                      style: TextStyle(color: appText, fontSize: 13),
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

// ============================================================
// Classe ausiliaria per accoppiare data e turno (o null se assente)
// ============================================================
class _DayWithShift {
  final DateTime date;
  final WorkDay shift;

  const _DayWithShift({required this.date, required this.shift});
}