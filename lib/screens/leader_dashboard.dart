import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

import 'package:smart_inspection/services/inspection_service.dart';

import 'package:smart_inspection/screens/chart_screen.dart';
import 'package:smart_inspection/screens/info_screen.dart';
import 'package:smart_inspection/screens/leader_inspection_list_screen.dart';

class LeaderDashboard extends StatefulWidget {
  const LeaderDashboard({super.key});

  @override
  State<LeaderDashboard> createState() => _LeaderDashboardState();
}

class _LeaderDashboardState extends State<LeaderDashboard> {
  int currentIndex = 0;

  final pages = const [
    LeaderHomePage(),
    LeaderAreaPage(),
    LeaderGrafikPage(),
    InfoScreen(),
  ];

  @override
    Widget build(BuildContext context) {
      return Scaffold(
        body: pages[currentIndex],
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: currentIndex,
          selectedItemColor: Colors.green,
          type: BottomNavigationBarType.fixed,
          onTap: (value) {
            setState(() {
              currentIndex = value;
            });
          },
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard),
              label: "Dashboard",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.factory),
              label: "Area",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.bar_chart),
              label: "Grafik",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.info),
              label: "Info",
            ),
          ],
        ),
      );
    }
  }

  Widget appBarTitleWithLogo(String title) {
    return Row(
      children: [
        Image.asset(
          "assets/logo.png",
          height: 28,
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }

Widget welcomeHeader() {
  final hour = DateTime.now().hour;

  String greeting = "Selamat Datang";

  if (hour >= 4 && hour <= 10) {
    greeting = "Selamat Pagi";
  } else if (hour <= 14) {
    greeting = "Selamat Siang";
  } else if (hour <= 18) {
    greeting = "Selamat Sore";
  } else {
    greeting = "Selamat Malam";
  }

  return Container(
    width: double.infinity,
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [
          Colors.green,
          Colors.greenAccent,
        ],
      ),
      borderRadius: BorderRadius.circular(18),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        Text(
          greeting,
          style: const TextStyle(
            color: Colors.white,
          ),
        ),

        const SizedBox(height: 6),

        const Text(
          "LEADER DASHBOARD",
          style: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 4),

        const Text(
          "Monitoring seluruh temuan inspeksi",
          style: TextStyle(
            color: Colors.white70,
          ),
        ),
      ],
    ),
  );
}

class LeaderHomePage extends StatefulWidget {
  const LeaderHomePage({super.key});

  @override
  State<LeaderHomePage> createState() => _LeaderHomePageState();
}

class _LeaderHomePageState extends State<LeaderHomePage> {
  final service = InspectionService();

  int total = 0;

  int open = 0;
  int progress = 0;
  int closed = 0;
  int waiting = 0;
  int approved = 0;
  int overdue = 0;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    final process =
        await service.getInspections("process");

    final lab =
        await service.getInspections("laboratorium");

    final k3 =
        await service.getInspections("k3");

    final data = [
      ...process,
      ...lab,
      ...k3,
    ];

    int o = 0;
    int p = 0;
    int c = 0;
    int w = 0;
    int a = 0;
    int od = 0;

    for (var item in data) {

      final status =
          (item.status ?? "").toUpperCase();

      if (status == "OPEN") {
        o++;
      }

      if (status == "IN_PROGRESS") {
        p++;
      }

      if (status == "CLOSED") {
        c++;
      }

      if (status == "WAITING") {
        w++;
      }

      if (status == "APPROVED") {
        a++;
      }

      if (item.tanggal != null &&
          status != "APPROVED") {

        final target =
            item.tanggal!.add(
          const Duration(days: 7),
        );

        if (target.isBefore(DateTime.now())) {
          od++;
        }
      }
    }

    setState(() {
      total = data.length;

      open = o;
      progress = p;
      closed = c;
      waiting = w;
      approved = a;
      overdue = od;
    });
  }

  Widget _legend(
    Color color,
    String text,
  ) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 6),
        Text(text),
      ],
    );
  }

  Widget buildPieChart() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        children: [

          const Text(
            "Status Temuan",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 20),

          SizedBox(
            height: 260,
            child: PieChart(
              PieChartData(
                centerSpaceRadius: 55,
                sectionsSpace: 2,
                sections: [

                  if (open > 0)
                    PieChartSectionData(
                      value: open.toDouble(),
                      title: open.toString(),
                      color: Colors.blue,
                      radius: 70,
                    ),

                  if (progress > 0)
                    PieChartSectionData(
                      value: progress.toDouble(),
                      title: progress.toString(),
                      color: Colors.orange,
                      radius: 70,
                    ),

                  if (closed > 0)
                    PieChartSectionData(
                      value: closed.toDouble(),
                      title: closed.toString(),
                      color: Colors.red,
                      radius: 70,
                    ),

                  if (waiting > 0)
                    PieChartSectionData(
                      value: waiting.toDouble(),
                      title: waiting.toString(),
                      color: Colors.yellow.shade700,
                      radius: 70,
                    ),

                  if (approved > 0)
                    PieChartSectionData(
                      value: approved.toDouble(),
                      title: approved.toString(),
                      color: Colors.green,
                      radius: 70,
                    ),

                  if (overdue > 0)
                    PieChartSectionData(
                      value: overdue.toDouble(),
                      title: overdue.toString(),
                      color: Colors.purple,
                      radius: 70,
                    ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          Column(
            children: [

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _legend(Colors.blue, "Open"),
                  _legend(Colors.orange, "Progress"),
                  _legend(Colors.red, "Closed"),
                ],
              ),

              const SizedBox(height: 10),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _legend(Colors.yellow.shade700, "Waiting"),
                  _legend(Colors.green, "Approved"),
                  _legend(Colors.purple, "Overdue"),
                ],
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget statCard(
      String title,
      int value,
      Color color,
      IconData icon,
      ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(.1),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Icon(icon,color: color),
            const SizedBox(height: 8),
            Text(
              value.toString(),
              style: TextStyle(
                color: color,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(title),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        backgroundColor: Colors.green,
        title: appBarTitleWithLogo("LEADER DASHBOARD"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              Navigator.pushReplacementNamed(
                context,
                '/login',
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            welcomeHeader(),

            const SizedBox(height: 20),

            Row(
              children: [
                statCard(
                  "Open",
                  open,
                  Colors.blue,
                  Icons.assignment,
                ),

                const SizedBox(width: 12),

                statCard(
                  "Progress",
                  progress,
                  Colors.orange,
                  Icons.pending_actions,
                ),

                const SizedBox(width: 12),

                statCard(
                  "Closed",
                  closed,
                  Colors.red,
                  Icons.lock_clock,
                ),
              ],
            ),

            const SizedBox(height: 10),

            Row(
              children: [
                statCard(
                  "Waiting",
                  waiting,
                  Colors.yellow.shade700,
                  Icons.hourglass_bottom,
                ),

                const SizedBox(width: 12),

                statCard(
                  "Approved",
                  approved,
                  Colors.green,
                  Icons.check_circle,
                ),

                const SizedBox(width: 12),

                statCard(
                  "Overdue",
                  overdue,
                  Colors.purple,
                  Icons.warning,
                ),
              ],
            ),

            const SizedBox(height: 24),

            buildPieChart(),
          ],
        ),
      ),
    );
  }
}

class LeaderAreaPage extends StatelessWidget {
  const LeaderAreaPage({super.key});

  Widget menu(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    Color color,
    Widget page,
  ) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => page,
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                icon,
                color: color,
                size: 32,
              ),
            ),

            const SizedBox(width: 16),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),

            const Icon(
              Icons.arrow_forward_ios,
              size: 18,
              color: Colors.grey,
            ),
          ],
        ),
      ),
    );
  }

  @override
    Widget build(BuildContext context) {
      return Scaffold(
        backgroundColor: Colors.grey.shade100,
        appBar: AppBar(
          title: appBarTitleWithLogo("AREA"),
          backgroundColor: Colors.green,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Colors.green,
                      Colors.greenAccent,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Area Inspeksi",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    SizedBox(height: 4),

                    Text(
                      "Pilih area untuk melihat laporan inspeksi",
                      style: TextStyle(
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              menu(
                context,
                "5R Process Area",
                "Lihat seluruh temuan area process",
                Icons.factory,
                Colors.blue,
                const LeaderInspectionListScreen(
                  area: "process",
                ),
              ),

              menu(
                context,
                "5R Laboratorium",
                "Lihat seluruh temuan laboratorium",
                Icons.science,
                Colors.orange,
                const LeaderInspectionListScreen(
                  area: "laboratorium",
                ),
              ),

              menu(
                context,
                "K3 Safety",
                "Lihat seluruh temuan K3",
                Icons.security,
                Colors.red,
                const LeaderInspectionListScreen(
                  area: "k3",
                ),
              ),
            ],
          ),
        ),
      );
    }
}

class LeaderGrafikPage extends StatelessWidget {
  const LeaderGrafikPage({super.key});

  Widget menu(
    BuildContext context,
    String title,
    String subtitle,
    Color color,
    Widget page,
  ) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => page,
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
            ),
          ],
        ),
        child: Row(
          children: [

            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                Icons.bar_chart,
                color: color,
                size: 32,
              ),
            ),

            const SizedBox(width: 16),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),

            const Icon(
              Icons.arrow_forward_ios,
              size: 18,
              color: Colors.grey,
            ),
          ],
        ),
      ),
    );
  }

  @override
    Widget build(BuildContext context) {
      return Scaffold(
        backgroundColor: Colors.grey.shade100,
        appBar: AppBar(
          title: appBarTitleWithLogo("GRAFIK"),
          backgroundColor: Colors.green,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Colors.green,
                      Colors.greenAccent,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    Text(
                      "Grafik Inspeksi",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    SizedBox(height: 4),

                    Text(
                      "Lihat statistik dan distribusi status inspeksi setiap area",
                      style: TextStyle(
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              menu(
                context,
                "Grafik 5R Process Area",
                "Analisis temuan dan status area process",
                Colors.blue,
                const ChartScreen(
                  area: "process",
                ),
              ),

              menu(
                context,
                "Grafik 5R Laboratorium",
                "Analisis temuan dan status laboratorium",
                Colors.orange,
                const ChartScreen(
                  area: "laboratorium",
                ),
              ),

              menu(
                context,
                "Grafik K3",
                "Analisis temuan keselamatan kerja",
                Colors.red,
                const ChartScreen(
                  area: "k3",
                ),
              ),
            ],
          ),
        ),
      );
    }
}

