import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../models/day_stats.dart';
import '../widgets/summary_card.dart';
import '../widgets/chart_legend_item.dart';
import '../widgets/task_breakdown_card.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  // Track which tasks are visible
  final Map<String, bool> taskVisibility = {
    'exercise': true,
    'brushTeeth': true,
    'morningRoutine': true,
    'phoneLimit': true,
  };

  // Task configuration
  final List<Map<String, dynamic>> taskConfig = [
    {
      'key': 'exercise',
      'name': 'Exercise',
      'color': Colors.blue,
      'getValue': (DayStats stats) => stats.exercise,
    },
    {
      'key': 'brushTeeth',
      'name': 'Brush your teeth',
      'color': Colors.green,
      'getValue': (DayStats stats) => stats.brushTeeth,
    },
    {
      'key': 'morningRoutine',
      'name': 'Morning routine',
      'color': Colors.orange,
      'getValue': (DayStats stats) => stats.morningRoutine,
    },
    {
      'key': 'phoneLimit',
      'name': 'Look at the phone just 30 mins',
      'color': Colors.purple,
      'getValue': (DayStats stats) => stats.phoneLimit,
    },
  ];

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

  // Generate line chart bars programmatically
  List<LineChartBarData> _generateLineBars(List<DayStats> mockData) {
    return taskConfig.where((task) {
      return taskVisibility[task['key']] ?? false;
    }).map((task) {
      return LineChartBarData(
        spots: List.generate(
          mockData.length,
          (index) => FlSpot(
            index.toDouble(),
            task['getValue'](mockData[index]) ? 1.0 : 0.0,
          ),
        ),
        isCurved: true,
        color: task['color'] as Color,
        barWidth: 3,
        isStrokeCapRound: true,
        dotData: FlDotData(
          show: true,
          getDotPainter: (spot, percent, barData, index) {
            return FlDotCirclePainter(
              radius: 4,
              color: task['color'] as Color,
              strokeWidth: 2,
              strokeColor: Colors.white,
            );
          },
        ),
      );
    }).toList();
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
                  child: SummaryCard(
                    title: 'Total Tasks',
                    value: '$totalTasks',
                    icon: Icons.assignment,
                    color: Colors.blue,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SummaryCard(
                    title: 'Avg/Day',
                    value: '${(mockData.map(_getCompletedCount).reduce((a, b) => a + b) / mockData.length).toStringAsFixed(1)}',
                    icon: Icons.trending_up,
                    color: Colors.green,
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
                      lineBarsData: _generateLineBars(mockData),
                      lineTouchData: LineTouchData(
                        touchTooltipData: LineTouchTooltipData(
                          getTooltipItems: (touchedSpots) {
                            return touchedSpots.map((spot) {
                              final date = mockData[spot.x.toInt()].date;
                              
                              // Get visible tasks only
                              final visibleTasks = taskConfig.where((task) => 
                                taskVisibility[task['key']] ?? false
                              ).toList();
                              
                              // Get the task info for this bar
                              if (spot.barIndex < visibleTasks.length) {
                                final task = visibleTasks[spot.barIndex];
                                return LineTooltipItem(
                                  '${DateFormat('MMM d').format(date)}\n${task['name']}: ${spot.y == 1.0 ? '✓' : '✗'}',
                                  TextStyle(
                                    color: task['color'] as Color,
                                    fontWeight: FontWeight.bold,
                                  ),
                                );
                              }
                              
                              return null;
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
                      children: taskConfig.map((task) {
                        return ChartLegendItem(
                          label: task['name'] as String,
                          color: task['color'] as Color,
                          isVisible: taskVisibility[task['key']] ?? false,
                          onTap: () {
                            setState(() {
                              taskVisibility[task['key']] = !(taskVisibility[task['key']] ?? false);
                            });
                          },
                        );
                      }).toList(),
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
            ...taskConfig.map((task) {
              final getValue = task['getValue'] as bool Function(DayStats);
              final completed = mockData.where((d) => getValue(d)).length;
              return TaskBreakdownCard(
                taskName: task['name'] as String,
                completed: completed,
                total: mockData.length,
              );
            }).toList(),
          ],
        ),
      ),
    );
  }
}
