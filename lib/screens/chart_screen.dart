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

  Widget legendItem(Color color, String text, int value) {
    return Row(
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 8),
        Text("$text ($value)"),
      ],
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

          final inProgress = data["In Progress"] ?? 0;
          final close = data["Close"] ?? 0;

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
                        height: 220,
                        child: PieChart(
                          PieChartData(
                            sectionsSpace: 3,
                            centerSpaceRadius: 40,
                            sections: [

                              PieChartSectionData(
                                value: inProgress.toDouble(),
                                title: "$inProgress",
                                radius: 70,
                                color: Colors.orange,
                                titleStyle: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              PieChartSectionData(
                                value: close.toDouble(),
                                title: "$close",
                                radius: 70,
                                color: Colors.green,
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
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          legendItem(Colors.orange, "In Progress", inProgress),
                          const SizedBox(height: 8),
                          legendItem(Colors.green, "Close", close),
                        ],
                      )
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