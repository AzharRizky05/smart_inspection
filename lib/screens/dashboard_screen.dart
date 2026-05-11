import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart'; // 1. TAMBAHKAN IMPORT INI
import '../services/inspection_service.dart';

import 'inspection_list_screen.dart';
import 'chart_screen.dart';
import 'info_screen.dart';
import 'inspection_detail_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int currentIndex = 0;

  final pages = [
    const _DashboardHome(),
    const _AreaPage(),
    const _GrafikPage(),
    const InfoScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: pages[currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: (index) {
          setState(() {
            currentIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.green,
        unselectedItemColor: Colors.grey,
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

/// Helper Function untuk Logo di AppBar
Widget appBarTitleWithLogo(String title) {
  return Row(
    children: [
      Image.asset(
        "assets/logo.png",
        height: 26,
      ),
      const SizedBox(width: 8),
      // ignore: unnecessary_const
      Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
    ],
  );
}

/// ================= DASHBOARD =================
class _DashboardHome extends StatefulWidget {
  const _DashboardHome();

  @override
  State<_DashboardHome> createState() => _DashboardHomeState();
}

class _DashboardHomeState extends State<_DashboardHome> {
  final InspectionService service = InspectionService();

  int total = 0;
  int close = 0;
  int terlambat = 0;
  int inProgress = 0;

  List latestActivities = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final process = await service.getInspections("process");
    final lab = await service.getInspections("laboratorium");
    final k3 = await service.getInspections("k3");

    final data = [...process, ...lab, ...k3];

    int t = data.length;
    int c = 0;
    int telat = 0;

    for (var item in data) {
      if ((item.status ?? "").toLowerCase() == "close") {
        c++;
      }

      if (item.tanggal != null &&
          (item.status ?? "").toLowerCase() != "close") {
        final target = item.tanggal!.add(const Duration(days: 7));
        final diff = target.difference(DateTime.now()).inDays;

        if (diff < 0) {
          telat++;
        }
      }
    }

    final recent = data
        .where((e) =>
            (e.status ?? "").toLowerCase() == "close" ||
            (e.status ?? "").toLowerCase() == "in progress")
        .take(5)
        .toList();

    setState(() {
      total = t;
      close = c;
      terlambat = telat;
      inProgress = t - c;
      latestActivities = recent;
    });
  }

  Widget statCard(String title, int value, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Text(
            value.toString(),
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(title, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }

  Widget menuCard(
      BuildContext context, String title, IconData icon, Widget page) {
    return GestureDetector(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => page));
      },
      child: Container(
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
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 32, color: Colors.green),
            const SizedBox(height: 10),
            Text(title,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w600))
          ],
        ),
      ),
    );
  }

  Widget welcomeHeader() {
    final hour = DateTime.now().hour;

    String greeting = "Selamat Datang";

    if (hour >= 4 && hour <= 10) {
      greeting = "Selamat Pagi";
    } else if (hour >= 11 && hour <= 14) {
      greeting = "Selamat Siang";
    } else if (hour >= 15 && hour <= 18) {
      greeting = "Selamat Sore";
    } else {
      greeting = "Selamat Malam";
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Colors.green, Colors.greenAccent],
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
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            "Smart Inspection Dashboard",
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: appBarTitleWithLogo("Smart Inspection"),
        backgroundColor: Colors.green,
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
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            /// 🔥 HEADER WELCOME
            welcomeHeader(),

            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                    child: statCard("In Progress", inProgress, Colors.orange)),
                const SizedBox(width: 8),
                Expanded(child: statCard("Close", close, Colors.green)),
                const SizedBox(width: 8),
                Expanded(child: statCard("Total", total, Colors.blue)),
              ],
            ),
            const SizedBox(height: 20),
            Align(
              alignment: Alignment.centerLeft,
              child: const Text(
                "Aktivitas Terakhir",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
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
              child: SizedBox(
                height: 180,
                child: latestActivities.isEmpty
                    ? const Center(child: Text("Belum ada aktivitas"))
                    : ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: latestActivities.length,
                        itemBuilder: (context, index) {
                          final item = latestActivities[index];
                          final status = (item.status ?? "").toLowerCase();

                          Color color = Colors.grey;
                          if (status == "close") color = Colors.green;
                          if (status == "in progress") color = Colors.orange;

                          return GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => InspectionDetailScreen(
                                    inspection: item,
                                  ),
                                ),
                              );
                            },
                            child: Container(
                              width: 180,
                              margin: const EdgeInsets.only(right: 10),
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade100,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  /// FOTO TEMUAN
                                  Expanded(
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: item.temuanImage != null
                                          ? Image.network(
                                              item.temuanImage!,
                                              width: double.infinity,
                                              fit: BoxFit.cover,
                                              errorBuilder: (context, error,
                                                  stackTrace) {
                                                return Container(
                                                  color: Colors.grey.shade300,
                                                  child: const Icon(
                                                      Icons.broken_image),
                                                );
                                              },
                                            )
                                          : Container(
                                              color: Colors.grey.shade300,
                                              child: const Center(
                                                child: Icon(Icons.image,
                                                    size: 40),
                                              ),
                                            ),
                                    ),
                                  ),

                                  const SizedBox(height: 8),

                                  Text(
                                    item.penjelasanTemuan ?? "Tanpa Judul",
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),

                                  const SizedBox(height: 6),

                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: color.withOpacity(0.15),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      item.status ?? "-",
                                      style: TextStyle(
                                        color: color,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                children: [
                  menuCard(context, "5R Process", Icons.factory,
                      const InspectionListScreen(area: "process")),
                  menuCard(context, "Grafik Process", Icons.bar_chart,
                      const ChartScreen(area: "process")),
                  menuCard(context, "5R Lab", Icons.science,
                      const InspectionListScreen(area: "laboratorium")),
                  menuCard(context, "Grafik Lab", Icons.bar_chart,
                      const ChartScreen(area: "laboratorium")),
                  menuCard(context, "K3", Icons.security,
                      const InspectionListScreen(area: "k3")),
                  menuCard(context, "Grafik K3", Icons.bar_chart,
                      const ChartScreen(area: "k3")),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// ================= AREA =================
class _AreaPage extends StatefulWidget {
  const _AreaPage();

  @override
  State<_AreaPage> createState() => _AreaPageState();
}

class _AreaPageState extends State<_AreaPage> {
  final InspectionService service = InspectionService();

  int total = 0;
  int close = 0;
  int progress = 0;

  List latest = [];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    final process = await service.getInspections("process");
    final lab = await service.getInspections("laboratorium");
    final k3 = await service.getInspections("k3");

    final data = [...process, ...lab, ...k3];

    int c = 0;

    for (var item in data) {
      if ((item.status ?? "").toLowerCase() == "close") {
        c++;
      }
    }

    setState(() {
      total = data.length;
      close = c;
      progress = data.length - c;
      latest = data.take(3).toList();
    });
  }

  Widget statCard(String title, int value, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Text(
            value.toString(),
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(title),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: appBarTitleWithLogo("Area"),
        backgroundColor: Colors.green,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            children: [
              /// STATISTIK
              Row(
                children: [
                  Expanded(
                    child: statCard(
                      "Total",
                      total,
                      Colors.blue,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: statCard(
                      "Close",
                      close,
                      Colors.green,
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
                ],
              ),

              const SizedBox(height: 20),

              /// AKTIVITAS TERBARU
              Align(
                alignment: Alignment.centerLeft,
                child: const Text(
                  "Aktivitas Area",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),

              const SizedBox(height: 10),

              SizedBox(
                height: 100,
                child: latest.isEmpty
                    ? const Center(child: Text("Belum ada aktivitas"))
                    : ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: latest.length,
                        itemBuilder: (context, index) {
                          final item = latest[index];

                          return Container(
                            width: 180,
                            margin: const EdgeInsets.only(right: 10),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.penjelasanTemuan ?? "-",
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  item.status ?? "-",
                                  style: const TextStyle(
                                    color: Colors.green,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),

              const SizedBox(height: 20),

              /// MENU AREA
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                children: [
                  _menu(
                    context,
                    "5R Process",
                    Icons.factory,
                    const InspectionListScreen(area: "process"),
                  ),
                  _menu(
                    context,
                    "5R Lab",
                    Icons.science,
                    const InspectionListScreen(area: "laboratorium"),
                  ),
                  _menu(
                    context,
                    "K3",
                    Icons.security,
                    const InspectionListScreen(area: "k3"),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _menu(BuildContext context, String title, IconData icon, Widget page) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => page),
        );
      },
      child: Container(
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
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 32,
              color: Colors.green,
            ),
            const SizedBox(height: 10),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
              ),
            )
          ],
        ),
      ),
    );
  }
}

/// ================= GRAFIK =================
class _GrafikPage extends StatefulWidget {
  const _GrafikPage();

  @override
  State<_GrafikPage> createState() => _GrafikPageState();
}

class _GrafikPageState extends State<_GrafikPage> {
  final InspectionService service = InspectionService();

  int close = 0;
  int inProgress = 0;
  int overdue = 0;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    final process = await service.getInspections("process");
    final lab = await service.getInspections("laboratorium");
    final k3 = await service.getInspections("k3");

    final data = [...process, ...lab, ...k3];

    int c = 0;
    int p = 0;
    int o = 0;

    for (var item in data) {
      final status = (item.status ?? "").toLowerCase();

      if (status == "close") {
        c++;
      } else {
        p++;
      }

      if (item.tanggal != null && status != "close") {
        final target = item.tanggal!.add(const Duration(days: 7));

        final diff = target.difference(DateTime.now()).inDays;

        if (diff < 0) {
          o++;
        }
      }
    }

    setState(() {
      close = c;
      inProgress = p;
      overdue = o;
    });
  }

  Widget statCard(String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(title),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: appBarTitleWithLogo("Grafik"),
        backgroundColor: Colors.green,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            children: [
              /// RINGKASAN
              Row(
                children: [
                  Expanded(
                    child: statCard(
                      "Area",
                      "3",
                      Colors.blue,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: statCard(
                      "Grafik",
                      "Realtime",
                      Colors.green,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              /// MINI CHART
              Container(
                height: 220,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: BarChart(
                  BarChartData(
                    borderData: FlBorderData(show: false),
                    titlesData: const FlTitlesData(
                      topTitles: AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      rightTitles: AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                    ),
                    barGroups: [
                      BarChartGroupData(
                        x: 0,
                        barRods: [
                          BarChartRodData(
                            toY: close.toDouble(),
                            color: Colors.green,
                          ),
                        ],
                      ),
                      BarChartGroupData(
                        x: 1,
                        barRods: [
                          BarChartRodData(
                            toY: inProgress.toDouble(),
                            color: Colors.orange,
                          ),
                        ],
                      ),
                      BarChartGroupData(
                        x: 2,
                        barRods: [
                          BarChartRodData(
                            toY: overdue.toDouble(),
                            color: Colors.red,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 12),

              /// 🔥 LEGEND (Ditambahkan di bawah chart)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: Colors.green,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Text("Close", style: TextStyle(fontSize: 12)),
                    ],
                  ),
                  Row(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: Colors.orange,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Text("In Progress", style: TextStyle(fontSize: 12)),
                    ],
                  ),
                  Row(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Text("Overdue", style: TextStyle(fontSize: 12)),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 20),

              /// MENU GRAFIK
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                children: [
                  _menu(
                    context,
                    "Grafik Process",
                    Icons.bar_chart,
                    const ChartScreen(area: "process"),
                  ),
                  _menu(
                    context,
                    "Grafik Lab",
                    Icons.bar_chart,
                    const ChartScreen(area: "laboratorium"),
                  ),
                  _menu(
                    context,
                    "Grafik K3",
                    Icons.bar_chart,
                    const ChartScreen(area: "k3"),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _menu(BuildContext context, String title, IconData icon, Widget page) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => page),
        );
      },
      child: Container(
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
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 32,
              color: Colors.green,
            ),
            const SizedBox(height: 10),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
              ),
            )
          ],
        ),
      ),
    );
  }
}