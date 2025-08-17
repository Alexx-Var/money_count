import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';

import '../db/database_helper.dart';
import '../models/transaction_entry.dart';

enum RangePreset { day, week, month, halfyear, year, custom }

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  RangePreset _preset = RangePreset.month;
  DateTimeRange? _customRange;
  List<TransactionEntry> _data = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  DateTimeRange _calcRange() {
    final now = DateTime.now();
    switch (_preset) {
      case RangePreset.day:
        return DateTimeRange(start: DateTime(now.year, now.month, now.day), end: now);
      case RangePreset.week:
        final start = now.subtract(const Duration(days: 7));
        return DateTimeRange(start: start, end: now);
      case RangePreset.month:
        final start = DateTime(now.year, now.month, 1);
        return DateTimeRange(start: start, end: now);
      case RangePreset.halfyear:
        final start = DateTime(now.year, now.month - 5, 1);
        return DateTimeRange(start: start, end: now);
      case RangePreset.year:
        final start = DateTime(now.year, 1, 1);
        return DateTimeRange(start: start, end: now);
      case RangePreset.custom:
        return _customRange ?? DateTimeRange(start: now.subtract(const Duration(days: 30)), end: now);
    }
  }

  Future<void> _load() async {
    final r = _calcRange();
    final entries = await DatabaseHelper.instance.getEntriesBetween(r.start, r.end);
    setState(() => _data = entries);
  }

  int get totalIncome => _data.where((e) => e.type == 'income').fold(0, (a, b) => a + b.amount);
  int get totalExpense => _data.where((e) => e.type == 'expense').fold(0, (a, b) => a + b.amount);

  Map<String, int> _groupByCategory(String type) {
    final map = <String, int>{};
    for (final e in _data.where((e) => e.type == type)) {
      map[e.category] = (map[e.category] ?? 0) + e.amount;
    }
    return map;
  }

  @override
  Widget build(BuildContext context) {
    final df = DateFormat('dd.MM.yyyy');
    final r = _calcRange();
    final incomeByCat = _groupByCategory('income');
    final expenseByCat = _groupByCategory('expense');

    return Scaffold(
      appBar: AppBar(title: const Text('Статистика')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                DropdownButton<RangePreset>(
                  value: _preset,
                  onChanged: (v) {
                    setState(() => _preset = v!);
                    _load();
                  },
                  items: const [
                    DropdownMenuItem(value: RangePreset.day, child: Text('День')),
                    DropdownMenuItem(value: RangePreset.week, child: Text('Неделя')),
                    DropdownMenuItem(value: RangePreset.month, child: Text('Месяц')),
                    DropdownMenuItem(value: RangePreset.halfyear, child: Text('6 месяцев')),
                    DropdownMenuItem(value: RangePreset.year, child: Text('Год')),
                    DropdownMenuItem(value: RangePreset.custom, child: Text('Период...')),
                  ],
                ),
                const SizedBox(width: 12),
                if (_preset == RangePreset.custom)
                  OutlinedButton.icon(
                    onPressed: () async {
                      final picked = await showDateRangePicker(
                        context: context,
                        firstDate: DateTime(2000),
                        lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
                        initialDateRange: _customRange ?? r,
                      );
                      if (picked != null) {
                        setState(() => _customRange = picked);
                        _load();
                      }
                    },
                    icon: const Icon(Icons.date_range),
                    label: const Text('Выбрать даты'),
                  ),
                const Spacer(),
                Text('${df.format(r.start)} — ${df.format(r.end)}'),
              ],
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Column(children: [
                      const Text('Доходы', style: TextStyle(fontWeight: FontWeight.bold)),
                      Text('₽ $totalIncome'),
                    ]),
                    Column(children: [
                      const Text('Расходы', style: TextStyle(fontWeight: FontWeight.bold)),
                      Text('₽ $totalExpense'),
                    ]),
                    Column(children: [
                      const Text('Баланс', style: TextStyle(fontWeight: FontWeight.bold)),
                      Text('₽ ${totalIncome - totalExpense}'),
                    ]),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView(
                children: [
                  const Text('Категории расходов'),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 220,
                    child: PieChart(
                      PieChartData(
                        sections: [
                          for (final e in expenseByCat.entries)
                            PieChartSectionData(
                              value: e.value.toDouble(),
                              title: '${e.key}\n${e.value}',
                            )
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text('Категории доходов'),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 220,
                    child: PieChart(
                      PieChartData(
                        sections: [
                          for (final e in incomeByCat.entries)
                            PieChartSectionData(
                              value: e.value.toDouble(),
                              title: '${e.key}\n${e.value}',
                            )
                        ],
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
