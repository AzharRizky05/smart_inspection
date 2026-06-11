import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

import '../services/inspection_service.dart';

class ChartScreen extends StatefulWidget {

  final String area;

  const ChartScreen({super.key, required this.area});

  @override
  State<ChartScreen> createState() => _ChartScreenState();
}

class _ChartScreenState extends State<ChartScreen> {

  final service = InspectionService();

  late Future<Map<String, int>> futureStats;

  @override
  void initState() {
    super.initState();
    futureStats = service.getStatusStats(widget.area); // ✅ pakai status
  }

  Widget legendItem(
    Color color,
    String text,
    int value,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(width: 6),
          Text(
            "$text ($value)",
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: Colors.grey[100],

      appBar: AppBar(
        title: Text("Grafik ${widget.area.replaceAll('_', ' ')}"),
        backgroundColor: Colors.green,
      ),

      body: FutureBuilder<Map<String, int>>(

        future: futureStats,

        builder: (context, snapshot) {

          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final data = snapshot.data!;

          final open = data["Open"] ?? 0;
          final progress = data["In Progress"] ?? 0;
          final closed = data["Closed"] ?? 0;
          final waiting = data["Waiting"] ?? 0;
          final approved = data["Approved"] ?? 0;
          final overdue = data["Overdue"] ?? 0;

          return Padding(

            padding: const EdgeInsets.all(16),

            child: Column(
              children: [

                /// 🔥 CARD CHART
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                      )
                    ],
                  ),
                  child: Column(
                    children: [

                      const Text(
                        "Distribusi Status Inspeksi",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),

                      const SizedBox(height: 20),

                      SizedBox(
                        height: 280,
                        child: PieChart(
                          PieChartData(
                            sectionsSpace: 3,
                            centerSpaceRadius: 55,
                            sections: [

                              if (open > 0)
                                PieChartSectionData(
                                  value: open.toDouble(),
                                  title: open.toString(),
                                  color: Colors.blue,
                                  radius: 75,
                                  titleStyle: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                              if (progress > 0)
                                PieChartSectionData(
                                  value: progress.toDouble(),
                                  title: progress.toString(),
                                  color: Colors.orange,
                                  radius: 75,
                                  titleStyle: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                              if (closed > 0)
                                PieChartSectionData(
                                  value: closed.toDouble(),
                                  title: closed.toString(),
                                  color: Colors.red,
                                  radius: 75,
                                  titleStyle: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                              if (waiting > 0)
                                PieChartSectionData(
                                  value: waiting.toDouble(),
                                  title: waiting.toString(),
                                  color: Colors.yellow.shade700,
                                  radius: 75,
                                  titleStyle: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                              if (approved > 0)
                                PieChartSectionData(
                                  value: approved.toDouble(),
                                  title: approved.toString(),
                                  color: Colors.green,
                                  radius: 75,
                                  titleStyle: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                              if (overdue > 0)
                                PieChartSectionData(
                                  value: overdue.toDouble(),
                                  title: overdue.toString(),
                                  color: Colors.purple,
                                  radius: 75,
                                  titleStyle: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      /// 🔥 LEGEND
                      Wrap(
                        spacing: 16,
                        runSpacing: 10,
                        alignment: WrapAlignment.center,
                        children: [

                          legendItem(
                            Colors.blue,
                            "Open",
                            open,
                          ),

                          legendItem(
                            Colors.orange,
                            "Progress",
                            progress,
                          ),

                          legendItem(
                            Colors.red,
                            "Closed",
                            closed,
                          ),

                          legendItem(
                            Colors.yellow.shade700,
                            "Waiting",
                            waiting,
                          ),

                          legendItem(
                            Colors.green,
                            "Approved",
                            approved,
                          ),

                          legendItem(
                            Colors.purple,
                            "Overdue",
                            overdue,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

              ],
            ),
          );
        },
      ),
    );
  }
}