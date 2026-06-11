import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

import '../models/inspection_model.dart';
import '../services/inspection_service.dart';

class PicGrafikPage extends StatefulWidget {
  const PicGrafikPage({super.key});

  @override
  State<PicGrafikPage> createState() =>
      _PicGrafikPageState();
}

class _PicGrafikPageState
    extends State<PicGrafikPage> {

      Widget appBarTitleWithLogo(String title) {
        return Row(
          children: [
            Image.asset(
              "assets/logo.png",
              height: 26,
            ),
            const SizedBox(width: 8),
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        );
      }

  final service = InspectionService();

  int open = 0;
  int progress = 0;
  int closed = 0;
  int approved = 0;
  int rejected = 0;

  bool loading = false;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    final data =
        await service.getPicInspections();

    int o = 0;
    int p = 0;
    int c = 0;
    int a = 0;
    int r = 0;

    for (Inspection item in data) {
      final status =
          (item.status ?? "").toUpperCase();

      if (status == "OPEN") {
        o++;
      } else if (status == "IN_PROGRESS") {
        p++;
      } else if (status == "CLOSED") {
        c++;
      } else if (status == "APPROVED") {
        a++;
      } else if (status == "REJECTED") {
        r++;
      }
    }

    setState(() {
      open = o;
      progress = p;
      closed = c;
      approved = a;
      rejected = r;
    });
  }

  Widget legend(
    Color color,
    String title,
    int value,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 4,
      ),
      child: Row(
        children: [

          Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              color: color,
              borderRadius:
                  BorderRadius.circular(4),
            ),
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Text(title),
          ),

          Text(
            value.toString(),
            style: const TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget statCard(
    String title,
    int value,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius:
            BorderRadius.circular(14),
      ),
      child: Column(
        children: [

          Text(
            value.toString(),
            style: TextStyle(
              color: color,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 4),

          Text(
            title,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor:
          Colors.grey.shade100,

      appBar: AppBar(
        title: appBarTitleWithLogo(
          "GRAFIK PIC",
        ),
        backgroundColor: Colors.green,
      ),

      body: SingleChildScrollView(
        padding:
            const EdgeInsets.all(16),

        child: Column(
          children: [

            Row(
              children: [
                Expanded(
                  child: statCard(
                    "Open",
                    open,
                    Colors.blue,
                  ),
                ),

                const SizedBox(width: 8),

                Expanded(
                  child: statCard(
                    "Progress",
                    progress,
                    Colors.orange,
                  ),
                ),

                const SizedBox(width: 8),

                Expanded(
                  child: statCard(
                    "Closed",
                    closed,
                    Colors.teal,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            Row(
              children: [
                Expanded(
                  child: statCard(
                    "Approved",
                    approved,
                    Colors.green,
                  ),
                ),

                const SizedBox(width: 8),

                Expanded(
                  child: statCard(
                    "Rejected",
                    rejected,
                    Colors.red,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            Container(
              padding:
                  const EdgeInsets.all(16),

              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius:
                    BorderRadius.circular(18),
              ),

              child: Column(
                children: [

                  const Text(
                    "Status Inspeksi PIC",
                    style: TextStyle(
                      fontWeight:
                          FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),

                  const SizedBox(
                    height: 20,
                  ),

                  SizedBox(
                    height: 250,
                    child: PieChart(
                      PieChartData(
                        sectionsSpace: 3,
                        centerSpaceRadius: 45,
                        sections: [

                          PieChartSectionData(
                            value:
                                open.toDouble(),
                            title:
                                open.toString(),
                            color: Colors.blue,
                          ),

                          PieChartSectionData(
                            value: progress
                                .toDouble(),
                            title: progress
                                .toString(),
                            color:
                                Colors.orange,
                          ),

                          PieChartSectionData(
                            value: closed.toDouble(),
                            title: closed.toString(),
                            color: Colors.teal,
                          ),

                          PieChartSectionData(
                            value: approved
                                .toDouble(),
                            title: approved
                                .toString(),
                            color:
                                Colors.green,
                          ),

                          PieChartSectionData(
                            value: rejected
                                .toDouble(),
                            title: rejected
                                .toString(),
                            color: Colors.red,
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(
                    height: 20,
                  ),

                  legend(
                    Colors.blue,
                    "Open",
                    open,
                  ),

                  legend(
                    Colors.orange,
                    "In Progress",
                    progress,
                  ),

                  legend(
                    Colors.teal,
                    "Closed",
                    closed,
                  ),

                  legend(
                    Colors.green,
                    "Approved",
                    approved,
                  ),

                  legend(
                    Colors.red,
                    "Rejected",
                    rejected,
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