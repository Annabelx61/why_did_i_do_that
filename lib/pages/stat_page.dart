import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';


import 'package:why_did_i_do_that/Services/check_in.dart';
import 'package:why_did_i_do_that/Services/check_in_service.dart';

class StatPage extends StatefulWidget {
  final VoidCallback onCheckInPressed;

  const StatPage({
    super.key,
    required this.onCheckInPressed,
  });

  @override
  State<StatPage> createState() => _StatPageState();
}

class _StatPageState extends State<StatPage> {
  final CheckInService checkInService = CheckInService();

  late final Stream<List<CheckIn>> _checkInStream = checkInService.getCheckIns();

  static const int minCorrelationSamples = 5;

  static const int minRecipeSamples = 3;

  static const Map<String, int> sleepScores = {
    'Below 4 hours': 1,
    '4-6 hours': 2,
    '6-8 hours': 3,
    '8-10 hours': 4,
    '10+ hours': 5,
  };

  static const Map<String, int> exerciseScores = {
    'No activity': 1,
    'Light activity': 2,
    'Moderate activity': 3,
    'Intense activity': 4,
  };

  static const Map<String, int> hydrationScores = {
    'Very little': 1,
    'Some': 2,
    'Enough': 3,
    'A lot': 4,
  };

  static const Map<String, int> nutritionScores = {
    'Not very balanced': 1,
    'Somewhat balanced': 2,
    'Mostly balanced': 3,
    'Very balanced': 4,
  };

  late final Map<String, int> _sleepLookup = _normalize(sleepScores);
  late final Map<String, int> _exerciseLookup = _normalize(exerciseScores);
  late final Map<String, int> _hydrationLookup = _normalize(hydrationScores);
  late final Map<String, int> _nutritionLookup = _normalize(nutritionScores);

  final Set<String> _unmapped = {};

  static Map<String, int> _normalize(Map<String, int> source) {
    return {
      for (final entry in source.entries)
        entry.key.trim().toLowerCase(): entry.value,
    };
  }

  List<_Habit> get _habits => [
    _Habit('Sleep', (c) => _scoreValues([if (c.sleep != null) c.sleep!], _sleepLookup),),
    _Habit('Exercise', (c) => _scoreValues(c.exercise, _exerciseLookup)),
    _Habit('Hydration', (c) => _scoreValues(c.hydration, _hydrationLookup)),
    _Habit('Nutrition', (c) => _scoreValues(c.nutrition, _nutritionLookup)),
  ];

  double? _scoreValues(Iterable<String> values, Map<String, int> lookup) {
    final scores = <int>[];
    for (final value in values) {
      final score = lookup[value.trim().toLowerCase()];
      if (score == null) {
        _unmapped.add(value);
      } else {
        scores.add(score);
      }
    }
    if (scores.isEmpty) return null;
    return calculateMean(scores);
  }

  double calculateMean(List<num> values) {
    if (values.isEmpty) return 0;
    final sum = values.fold<num>(0, (total, value) => total + value);
    return sum / values.length;
  }

  // Pearson correlation
  double? calculateCorrelation(List<double> first, List<double> second) {
    if (first.length < minCorrelationSamples || first.length != second.length) {
      return null;
    }

    final firstMean = calculateMean(first);
    final secondMean = calculateMean(second);

    double numerator = 0; // how much the two move together
    double firstSquared = 0; // how much the first one varies
    double secondSquared = 0; // how much the second one varies

    for (int i = 0; i < first.length; i++) {
      final firstDifference = first[i] - firstMean;
      final secondDifference = second[i] - secondMean;

      numerator += firstDifference * secondDifference;
      firstSquared += firstDifference * firstDifference;
      secondSquared += secondDifference * secondDifference;
    }

    final denominator = math.sqrt(firstSquared * secondSquared);

    if (denominator == 0) return null;

    return numerator / denominator;
  }

  static const List<String> _factorOrder = [
    'Sleep',
    'Exercise',
    'Hydration',
    'Nutrition',
    'Location',
    'Who you were with',
    'What was happening',
  ];

  Map<String, List<String>> _factorsOf(CheckIn c) {
    return {
      'Sleep': [if (c.sleep != null) c.sleep!],
      'Exercise': c.exercise,
      'Hydration': c.hydration,
      'Nutrition': c.nutrition,
      'Location': c.location,
      'Who you were with': c.whoAmIWith,
      'What was happening': c.trigger,
    };
  }

  Map<(String, String), int> _countFactors(List<CheckIn> list) {
    final counts = <(String, String), int>{};
    for (final checkIn in list) {
      _factorsOf(checkIn).forEach((category, values) {
        for (final value in values.toSet()) {
          if (value.trim().isEmpty) continue;
          final key = (category, value);
          counts[key] = (counts[key] ?? 0) + 1;
        }
      });
    }
    return counts;
  }

  List<String> _topKeys(Map<String, int> counts, int limit) {
    final entries = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return entries.take(limit).map((e) => e.key).toList();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<CheckIn>>(
      stream: _checkInStream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Text('Error loading statistics: ${snapshot.error}'),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final checkIns = snapshot.data ?? [];

        if (checkIns.isEmpty) {
          return const Center(
            child: Text('No check-ins yet. Start by adding one!'),
          );
        }

        final chronologicalCheckIns = checkIns.reversed.toList();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Statistics'),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: FilledButton.icon(
                  onPressed: widget.onCheckInPressed,
                  icon: const Icon(Icons.add),
                  label: const Text('Check In'),
                ),
              ),
            ],
          ),

        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // const Text(
            //  'Statistics',
            //  style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            // ),
            const SizedBox(height: 6),
            Text('Based on ${checkIns.length} check-ins'),
            const SizedBox(height: 24),

            // SECTION 1: RATINGS OVER TIME
            _buildSectionTitle('Ratings Over Time'),
            // const Text('See how your daily state changes across check-ins. Swipe sideways to see the full timeline.'),
            const SizedBox(height: 12),
            _buildMoodLineChart(chronologicalCheckIns),
            const SizedBox(height: 28),

            // SECTION 2: HABIT CORRELATION MATRIX
            _buildSectionTitle('Which Habits Matter Most?'),
            // const Text(
            //   'How sleep, exercise, hydration and nutrition move '
            //   'together with mood, energy, stress and focus.',
            // ),
            const SizedBox(height: 12),
            _buildHabitMatrix(checkIns),
            const SizedBox(height: 28),

            // SECTION 3: TRIGGER -> RESPONSE HEATMAP
            _buildSectionTitle('What Leads to What?'),
            // const Text(
            //   'When a situation came up, how often did you respond each way?',
            // ),
            const SizedBox(height: 12),
            _buildTriggerResponseHeatmap(checkIns),
            const SizedBox(height: 28),

            // SECTION 4: HIGH PERFORMANCE FORMULA
            _buildSectionTitle('When are you High Performing?'),
            // const Text(
            //   'What was going on in the check-ins where you felt your best?',
            // ),
            const SizedBox(height: 12),
            _buildHighPerformanceCard(checkIns),
            const SizedBox(height: 28),
          ],),
        );
      },
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
    );
  }

  Widget _messageCard(String message) {
    return Card(
      child: Padding(padding: const EdgeInsets.all(16), child: Text(message)),
    );
  }


  Widget _buildMoodLineChart(List<CheckIn> checkIns) {
    List<FlSpot> createSpots(int Function(CheckIn) getRating) {
      return [
        for (int i = 0; i < checkIns.length; i++)
          FlSpot(i.toDouble(), getRating(checkIns[i]).toDouble()),
      ];
    }

    final moodSpots = createSpots((c) => c.mood);
    final energySpots = createSpots((c) => c.energy);
    final stressSpots = createSpots((c) => c.stress);
    final focusSpots = createSpots((c) => c.focus);
    final chartWidth = math.max(320.0, checkIns.length * 52.0).toDouble();

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 20, 20, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'ratings over time',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 240,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: chartWidth,
                  child: LineChart(
                    LineChartData(
                      minY: 0.5,
                      maxY: 5.5,
                      minX: 0,
                      maxX: math.max(1, checkIns.length - 1).toDouble(),
                      gridData: FlGridData(show: true, drawVerticalLine: false),
                      borderData: FlBorderData(show: false),
                      titlesData: FlTitlesData(
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        bottomTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 30,
                            interval: 1,
                          ),
                        ),
                      ),
                      lineBarsData: [
                        LineChartBarData(
                          spots: moodSpots,
                          color: Colors.purple,
                          isCurved: true,
                          barWidth: 3,
                          dotData: FlDotData(show: true),
                        ),
                        LineChartBarData(
                          spots: energySpots,
                          color: Colors.green,
                          isCurved: true,
                          barWidth: 3,
                          dotData: FlDotData(show: true),
                        ),
                        LineChartBarData(
                          spots: stressSpots,
                          color: Colors.red,
                          isCurved: true,
                          barWidth: 3,
                          dotData: FlDotData(show: true),
                        ),
                        LineChartBarData(
                          spots: focusSpots,
                          color: Colors.blue,
                          isCurved: true,
                          barWidth: 3,
                          dotData: FlDotData(show: true),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (checkIns.length > 6) ...[
              const SizedBox(height: 6),
            ],
            const SizedBox(height: 16),
            Wrap(
              spacing: 16,
              runSpacing: 10,
              children: [
                _chartLegend('Mood', Colors.purple),
                _chartLegend('Energy', Colors.green),
                _chartLegend('Stress', Colors.red),
                _chartLegend('Focus', Colors.blue),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _formatDate(checkIns.first.dateTime),
                  style: const TextStyle(fontSize: 11),
                ),
                const Text(
                  'Oldest to Newest',
                  style: TextStyle(fontSize: 11, color: Colors.grey),
                ),
                Text(
                  _formatDate(checkIns.last.dateTime),
                  style: const TextStyle(fontSize: 11),
                ),
              ],
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Widget _chartLegend(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  Widget _buildHabitMatrix(List<CheckIn> checkIns) {
    _unmapped.clear();

    final outcomes = <String, int Function(CheckIn)>{
      'Mood': (c) => c.mood,
      'Energy': (c) => c.energy,
      'Stress': (c) => c.stress,
      'Focus': (c) => c.focus,
    };

    final tableRows = <TableRow>[
      TableRow(
        children: [
          const SizedBox(),
          for (final label in outcomes.keys) _matrixLabel(label),
        ],
      ),
    ];

    for (final habit in _habits) {
      final scoredCheckIns = <CheckIn>[];
      final habitScores = <double>[];

      for (final checkIn in checkIns) {
        final score = habit.score(checkIn);
        if (score != null) {
          scoredCheckIns.add(checkIn);
          habitScores.add(score);
        }
      }

      tableRows.add(
        TableRow(
          children: [
            _habitLabel(habit.label, scoredCheckIns.length),
            for (final getOutcome in outcomes.values)
              _correlationCell(
                calculateCorrelation(habitScores, [
                  for (final c in scoredCheckIns) getOutcome(c).toDouble(),
                ]),
              ),
          ],
        ),
      );
    }

    if (_unmapped.isNotEmpty) {
      debugPrint(
        'Stats: these answers have no score in the score maps: $_unmapped',
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Habit correlation matrix',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Table(
              columnWidths: const {0: FlexColumnWidth(1.5)},
              defaultVerticalAlignment: TableCellVerticalAlignment.middle,
              children: tableRows,
            ),
            const SizedBox(height: 12),
            // const Text(
            //   'Positive (light blue) values mean the two tend to rise together. '
            //   'Negative (red) values mean one tends to fall as the other rises. A dash means there is not enough data yet',
            //   style: TextStyle(fontSize: 12, color: Colors.grey),
            // ),
          ],
        ),
      ),
    );
  }

  Widget _matrixLabel(String label) {
    return Padding(
      padding: const EdgeInsets.all(4),
      child: Center(
        child: Text(
          label,
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _habitLabel(String label, int sampleSize) {
    return Padding(
      padding: const EdgeInsets.all(4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
          ),
          Text(
            'n = $sampleSize',
            style: const TextStyle(fontSize: 9, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _correlationCell(double? value) {
    // null = not enough data, so show a grey square with a dash.
    if (value == null) {
      return Container(
        height: 52,
        margin: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(6),
        ),
        child: const Center(
          child: Text('–', style: TextStyle(color: Colors.grey)),
        ),
      );
    }

    final color = Color.lerp(
      Colors.red.shade400,
      Colors.blue.shade100,
      (value + 1) / 2,
    )!;

    return Container(
      height: 52,
      margin: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Center(
        child: Text(
          // Show a "+" for positive numbers; negatives already have a "-".
          '${value >= 0 ? '+' : ''}${value.toStringAsFixed(2)}',
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
      ),
    );
  }

  Widget _buildTriggerResponseHeatmap(List<CheckIn> checkIns) {
    final triggerCounts = <String, int>{}; // check-ins per trigger
    final responseCounts = <String, int>{}; // check-ins per response
    // pairCounts['Conflict']['Avoid'] = check-ins with BOTH Conflict and Avoid
    final pairCounts = <String, Map<String, int>>{};

    for (final checkIn in checkIns) {
      final triggers = checkIn.trigger
          .map((value) => value.trim())
          .where((value) => value.isNotEmpty)
          .toSet();
      final responses = checkIn.response
          .map((value) => value.trim())
          .where((value) => value.isNotEmpty)
          .toSet();

      for (final trigger in triggers) {
        triggerCounts[trigger] = (triggerCounts[trigger] ?? 0) + 1;
        final row = pairCounts.putIfAbsent(trigger, () => {});
        for (final response in responses) {
          row[response] = (row[response] ?? 0) + 1;
        }
      }

      for (final response in responses) {
        responseCounts[response] = (responseCounts[response] ?? 0) + 1;
      }
    }

    final topTriggers = _topKeys(triggerCounts, 6);
    final topResponses = _topKeys(responseCounts, 4);

    if (topTriggers.isEmpty || topResponses.isEmpty) {
      return _messageCard(
        'Record what was happening and what you felt like doing in a few '
        'check-ins to see this chart.',
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Trigger & Response',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Table(
              columnWidths: const {0: FlexColumnWidth(1.6)},
              defaultVerticalAlignment: TableCellVerticalAlignment.middle,
              children: [
                TableRow(
                  children: [
                    const SizedBox(),
                    for (final response in topResponses) _matrixLabel(response),
                  ],
                ),
                for (final trigger in topTriggers)
                  TableRow(
                    children: [
                      _habitLabel(trigger, triggerCounts[trigger]!),
                      for (final response in topResponses)
                        // percent = both happened / trigger happened
                        _heatCell(
                          (pairCounts[trigger]?[response] ?? 0) /
                              triggerCounts[trigger]!,
                        ),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 12),
            const Text(
              'Red = a strong link, grey = in the middle, blue = a weak link.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _heatCell(double fraction) {
    final Color color;
    if (fraction < 0.5) {
      // Lower half: blend blue -> grey.
      color = Color.lerp(
        Colors.blue.shade100,
        Colors.grey.shade200,
        fraction / 0.5,
      )!;
    } else {
      // Upper half: blend grey -> red.
      color = Color.lerp(
        Colors.grey.shade200,
        Colors.red.shade400,
        (fraction - 0.5) / 0.5,
      )!;
    }

    return Container(
      height: 44,
      margin: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Center(
        child: Text(
          '${(fraction * 100).round()}%',
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
      ),
    );
  }

  Widget _buildHighPerformanceCard(List<CheckIn> checkIns) {

    final best = checkIns
        .where((c) => c.mood >= 4 && c.energy >= 4 && c.focus >= 4 && c.stress <= 2,)
        .toList();

    if (best.length < minRecipeSamples) {
      return _messageCard(
        'The best check-ins have mood, energy and focus of 4 or 5 and '
        'stress of 1 or 2. You have ${best.length} so far. Once you have '
        '$minRecipeSamples, your formula for high performance will appear here.',
      );
    }

    final bestCounts = _countFactors(best);
    // final overallCounts = _countFactors(checkIns);

    final sections = <Widget>[];

    for (final category in _factorOrder) {
      final inCategory =
          bestCounts.entries
              .where((e) => e.key.$1 == category) 
              .toList()
            ..sort((a, b) => b.value.compareTo(a.value));

      if (inCategory.isEmpty) continue; 

      sections.add(
        Padding(
          padding: const EdgeInsets.only(top: 12, bottom: 4),
          child: Text(
            category,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      );

      for (final entry in inCategory.take(2)) {
        final bestPercent = entry.value / best.length;
        // final overallPercent =
        //     (overallCounts[entry.key] ?? 0) / checkIns.length;

        sections.add(
          _percentRow(
            label: entry.key.$2,
            percent: bestPercent,
            // comparison: overallPercent,
          ),
        );
      }
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ...sections,
            const SizedBox(height: 12),
            // const Text(
            //   'The percent is how often an answer appeared in the best check-ins. "Overall" is how often it appears in all of it.',
            //   style: TextStyle(fontSize: 12, color: Colors.grey),
            // ),
          ],
        ),
      ),
    );
  }

  Widget _percentRow({
    required String label,
    required double percent,
    // required double comparison,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Text(
            '${(percent * 100).round()}%',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          // const SizedBox(width: 10),
          // SizedBox(
          //   width: 80,
          //   child: Text(
          //     'overall ${(comparison * 100).round()}%',
          //     textAlign: TextAlign.right,
          //     style: const TextStyle(color: Colors.grey, fontSize: 12),
          //   ),
          // ),
        ],
      ),
    );
  }

  // Formats date like 11/28/2026.
  String _formatDate(DateTime date) {
    return '${date.month}/${date.day}/${date.year}';
  }
}

class _Habit {
  const _Habit(this.label, this.score);

  final String label;
  final double? Function(CheckIn) score;
}
