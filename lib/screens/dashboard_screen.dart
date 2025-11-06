import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  // Track which tasks are visible
  bool showExercise = true;
  bool showBrushTeeth = true;
  bool showMorningRoutine = true;
  bool showPhoneLimit = true;

  // Mock data for the last 10 days
  List<DayStats> _getMockData() {
    final now = DateTime.now();
    return List.generate(10, (index) {
      final date = now.subtract(Duration(days: 9 - index));
      // Mock completion data - varies each day
      return DayStats(
        date: date,
        exercise: index % 3 != 0, // Exercise completed except every 3rd day
        brushTeeth: index % 2 == 0, // Brush teeth every other day
        morningRoutine: index > 3, // Morning routine after day 3
        phoneLimit: index % 4 != 0, // Phone limit except every 4th day
      );
    });
  }

  int _getCompletedCount(DayStats stats) {
    int count = 0;
    if (stats.exercise) count++;
    if (stats.brushTeeth) count++;
    if (stats.morningRoutine) count++;
    if (stats.phoneLimit) count++;
    return count;
  }

  @override
  Widget build(BuildContext context) {
    final mockData = _getMockData();
    final totalTasks = 4;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Dashboard'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Summary Cards
            Row(
              children: [
                Expanded(
                  child: _buildSummaryCard(
                    context,
                    'Total Tasks',
                    '$totalTasks',
                    Icons.assignment,
                    Colors.blue,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildSummaryCard(
                    context,
                    'Avg/Day',
                    '${(mockData.map(_getCompletedCount).reduce((a, b) => a + b) / mockData.length).toStringAsFixed(1)}',
                    Icons.trending_up,
                    Colors.green,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Chart Title
            const Text(
              'Last 10 Days Progress',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),

            // Line Chart
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: SizedBox(
                  height: 300,
                  child: LineChart(
                    LineChartData(
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        horizontalInterval: 1,
                      ),
                      titlesData: FlTitlesData(
                        show: true,
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 30,
                            getTitlesWidget: (value, meta) {
                              if (value.toInt() >= mockData.length) {
                                return const Text('');
                              }
                              final date = mockData[value.toInt()].date;
                              return Padding(
                                padding: const EdgeInsets.only(top: 8.0),
                                child: Text(
                                  DateFormat('dd').format(date),
                                  style: const TextStyle(fontSize: 12),
                                ),
                              );
                            },
                          ),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 28,
                            interval: 1,
                            getTitlesWidget: (value, meta) {
                              if (value == 0) return const Text('');
                              return Text(
                                value.toInt().toString(),
                                style: const TextStyle(fontSize: 12),
                              );
                            },
                          ),
                        ),
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                      ),
                      borderData: FlBorderData(
                        show: true,
                        border: Border(
                          bottom: BorderSide(color: Colors.grey[300]!, width: 1),
                          left: BorderSide(color: Colors.grey[300]!, width: 1),
                        ),
                      ),
                      minX: 0,
                      maxX: (mockData.length - 1).toDouble(),
                      minY: 0,
                      maxY: 1.2,
                      lineBarsData: [
                        // Exercise line
                        if (showExercise)
                          LineChartBarData(
                            spots: List.generate(
                              mockData.length,
                              (index) => FlSpot(
                                index.toDouble(),
                                mockData[index].exercise ? 1.0 : 0.0,
                              ),
                            ),
                            isCurved: true,
                            color: Colors.blue,
                            barWidth: 3,
                            isStrokeCapRound: true,
                            dotData: FlDotData(
                              show: true,
                              getDotPainter: (spot, percent, barData, index) {
                                return FlDotCirclePainter(
                                  radius: 4,
                                  color: Colors.blue,
                                  strokeWidth: 2,
                                  strokeColor: Colors.white,
                                );
                              },
                            ),
                          ),
                        // Brush teeth line
                        if (showBrushTeeth)
                          LineChartBarData(
                            spots: List.generate(
                              mockData.length,
                              (index) => FlSpot(
                                index.toDouble(),
                                mockData[index].brushTeeth ? 1.0 : 0.0,
                              ),
                            ),
                            isCurved: true,
                            color: Colors.green,
                            barWidth: 3,
                            isStrokeCapRound: true,
                            dotData: FlDotData(
                              show: true,
                              getDotPainter: (spot, percent, barData, index) {
                                return FlDotCirclePainter(
                                  radius: 4,
                                  color: Colors.green,
                                  strokeWidth: 2,
                                  strokeColor: Colors.white,
                                );
                              },
                            ),
                          ),
                        // Morning routine line
                        if (showMorningRoutine)
                          LineChartBarData(
                            spots: List.generate(
                              mockData.length,
                              (index) => FlSpot(
                                index.toDouble(),
                                mockData[index].morningRoutine ? 1.0 : 0.0,
                              ),
                            ),
                            isCurved: true,
                            color: Colors.orange,
                            barWidth: 3,
                            isStrokeCapRound: true,
                            dotData: FlDotData(
                              show: true,
                              getDotPainter: (spot, percent, barData, index) {
                                return FlDotCirclePainter(
                                  radius: 4,
                                  color: Colors.orange,
                                  strokeWidth: 2,
                                  strokeColor: Colors.white,
                                );
                              },
                            ),
                          ),
                        // Phone limit line
                        if (showPhoneLimit)
                          LineChartBarData(
                            spots: List.generate(
                              mockData.length,
                              (index) => FlSpot(
                                index.toDouble(),
                                mockData[index].phoneLimit ? 1.0 : 0.0,
                              ),
                            ),
                            isCurved: true,
                            color: Colors.purple,
                            barWidth: 3,
                            isStrokeCapRound: true,
                            dotData: FlDotData(
                              show: true,
                              getDotPainter: (spot, percent, barData, index) {
                                return FlDotCirclePainter(
                                  radius: 4,
                                  color: Colors.purple,
                                  strokeWidth: 2,
                                  strokeColor: Colors.white,
                                );
                              },
                            ),
                          ),
                      ],
                      lineTouchData: LineTouchData(
                        touchTooltipData: LineTouchTooltipData(
                          getTooltipItems: (touchedSpots) {
                            return touchedSpots.map((spot) {
                              final date = mockData[spot.x.toInt()].date;
                              String taskName = '';
                              Color color = Colors.white;
                              
                              if (spot.barIndex == 0) {
                                taskName = 'Exercise';
                                color = Colors.blue;
                              } else if (spot.barIndex == 1) {
                                taskName = 'Brush teeth';
                                color = Colors.green;
                              } else if (spot.barIndex == 2) {
                                taskName = 'Morning routine';
                                color = Colors.orange;
                              } else if (spot.barIndex == 3) {
                                taskName = 'Phone limit';
                                color = Colors.purple;
                              }
                              
                              return LineTooltipItem(
                                '${DateFormat('MMM d').format(date)}\n$taskName: ${spot.y == 1.0 ? '✓' : '✗'}',
                                TextStyle(
                                  color: color,
                                  fontWeight: FontWeight.bold,
                                ),
                              );
                            }).toList();
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Legend
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Tap to show/hide tasks',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 16,
                      runSpacing: 8,
                      children: [
                        _buildLegendItem('Exercise', Colors.blue, showExercise, () {
                          setState(() => showExercise = !showExercise);
                        }),
                        _buildLegendItem('Brush teeth', Colors.green, showBrushTeeth, () {
                          setState(() => showBrushTeeth = !showBrushTeeth);
                        }),
                        _buildLegendItem('Morning routine', Colors.orange, showMorningRoutine, () {
                          setState(() => showMorningRoutine = !showMorningRoutine);
                        }),
                        _buildLegendItem('Phone limit', Colors.purple, showPhoneLimit, () {
                          setState(() => showPhoneLimit = !showPhoneLimit);
                        }),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Task Breakdown
            const Text(
              'Task Details',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildTaskBreakdown(context, 'Exercise', mockData.where((d) => d.exercise).length, mockData.length),
            _buildTaskBreakdown(context, 'Brush your teeth', mockData.where((d) => d.brushTeeth).length, mockData.length),
            _buildTaskBreakdown(context, 'Morning routine', mockData.where((d) => d.morningRoutine).length, mockData.length),
            _buildTaskBreakdown(context, 'Look at the phone just 30 mins', mockData.where((d) => d.phoneLimit).length, mockData.length),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(
    BuildContext context,
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color, bool isVisible, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 20,
              height: 3,
              decoration: BoxDecoration(
                color: isVisible ? color : Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: isVisible ? Colors.black : Colors.grey,
                decoration: isVisible ? TextDecoration.none : TextDecoration.lineThrough,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTaskBreakdown(
    BuildContext context,
    String taskName,
    int completed,
    int total,
  ) {
    final percentage = (completed / total * 100).toInt();
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    taskName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                Text(
                  '$completed/$total ($percentage%)',
                  style: TextStyle(
                    fontSize: 14,
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: completed / total,
              backgroundColor: Colors.grey[200],
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
            ),
          ],
        ),
      ),
    );
  }
}

class DayStats {
  final DateTime date;
  final bool exercise;
  final bool brushTeeth;
  final bool morningRoutine;
  final bool phoneLimit;

  DayStats({
    required this.date,
    required this.exercise,
    required this.brushTeeth,
    required this.morningRoutine,
    required this.phoneLimit,
  });
}
