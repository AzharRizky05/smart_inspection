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
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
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
  int open = 0;
  int progress = 0;
  int closed = 0;
  int waiting = 0;
  int approved = 0;
  int overdue = 0;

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

    int p = 0;
    int c = 0;
    int w = 0;
    int a = 0;
    int o = 0;

    for (var item in data) {

      final status =
          (item.status ?? "").toUpperCase();

      if (status == "IN_PROGRESS") {
        p++;
      }

      if (status == "CLOSED") {
        c++;
      }

      if (status == "APPROVED") {
        a++;
        c++; // approved tetap dihitung closed
      }

      if (status == "CLOSED" &&
          !item.isApproved) {
        w++;
      }

      if (item.tanggal != null &&
          status != "APPROVED") {

        final target =
            item.tanggal!.add(
          const Duration(days: 7),
        );

        if (target.isBefore(DateTime.now())) {
          o++;
        }
      }
    }

    setState(() {
      total = data.length;
      progress = p;
      closed = c;
      waiting = w;
      approved = a;
      overdue = o;

      latestActivities =
          data.take(5).toList();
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
        title: appBarTitleWithLogo("SMART INSPECTION"),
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

            const SizedBox(height: 20),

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

            const SizedBox(height: 8),

            Row(
              children: [
                Expanded(
                  child: statCard(
                    "Waiting",
                    waiting,
                    Colors.green,
                  ),
                ),

                const SizedBox(width: 8),

                Expanded(
                  child: statCard(
                    "Approved",
                    approved,
                    Colors.indigo,
                  ),
                ),

                const SizedBox(width: 8),

                Expanded(
                  child: statCard(
                    "Overdue",
                    overdue,
                    Colors.red,
                  ),
                ),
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
                          if (status == "approved") color = Colors.green;
                          if (status == "in_progress") color = Colors.orange;
                          if (status == "waiting_approval") color = Colors.blue;
                          if (status == "open") color = Colors.red;
                          if (status == "rejected") color = Colors.red;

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
                  menuCard(
                    context,
                    "5R Process",
                    Icons.factory,
                    const InspectionListScreen(
                      area: "process",
                      lokasi: "",
                    ),
                  ),
                  menuCard(context, "Grafik Process", Icons.bar_chart,
                      const ChartScreen(area: "process")),
                  menuCard(
                    context,
                    "5R Lab",
                    Icons.science,
                    const InspectionListScreen(
                      area: "laboratorium",
                      lokasi: "",
                    ),
                  ),
                  menuCard(context, "Grafik Lab", Icons.bar_chart,
                      const ChartScreen(area: "laboratorium")),
                  menuCard(
                    context,
                    "K3",
                    Icons.security,
                    const InspectionListScreen(
                      area: "k3",
                      lokasi: "",
                    ),
                  ),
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
  int progress = 0;
  int closed = 0;
  int waiting = 0;
  int approved = 0;
  int overdue = 0;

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

    int p = 0;
    int c = 0;
    int w = 0;
    int a = 0;
    int o = 0;

    for (var item in data) {

      final status =
          (item.status ?? "").toUpperCase();

      if (status == "IN_PROGRESS") {
        p++;
      }

      if (status == "CLOSED") {
        c++;
      }

      if (status == "APPROVED") {
        a++;
        c++; // approved juga dihitung closed
      }

      if (status == "CLOSED" &&
          !item.isApproved) {
        w++;
      }

      if (item.tanggal != null &&
          status != "APPROVED") {

        final target =
            item.tanggal!.add(
          const Duration(days: 7),
        );

        if (target.isBefore(DateTime.now())) {
          o++;
        }
      }
    }

    setState(() {
      total = data.length;
      progress = p;
      closed = c;
      waiting = w;
      approved = a;
      overdue = o;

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
        title: appBarTitleWithLogo("AREA"),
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

              const SizedBox(height: 8),

              Row(
                children: [
                  Expanded(
                    child: statCard(
                      "Waiting",
                      waiting,
                      Colors.green,
                    ),
                  ),

                  const SizedBox(width: 8),

                  Expanded(
                    child: statCard(
                      "Approved",
                      approved,
                      Colors.indigo,
                    ),
                  ),

                  const SizedBox(width: 8),

                  Expanded(
                    child: statCard(
                      "Overdue",
                      overdue,
                      Colors.red,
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
                height: 220,
                child: latest.isEmpty
                    ? const Center(
                        child: Text("Belum ada aktivitas"),
                      )
                    : ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: latest.length,
                        itemBuilder: (context, index) {
                          final item = latest[index];

                          return Container(
                            width: 190,
                            margin: const EdgeInsets.only(right: 12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 8,
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [

                                /// FOTO TEMUAN
                                ClipRRect(
                                  borderRadius:
                                      const BorderRadius.vertical(
                                    top: Radius.circular(16),
                                  ),
                                  child: item.temuanImage != null
                                      ? Image.network(
                                          item.temuanImage!,
                                          height: 120,
                                          width: double.infinity,
                                          fit: BoxFit.cover,
                                          errorBuilder:
                                              (context, error, stackTrace) {
                                            return Container(
                                              height: 120,
                                              color: Colors.grey.shade300,
                                              child: const Center(
                                                child: Icon(
                                                  Icons.broken_image,
                                                  size: 40,
                                                ),
                                              ),
                                            );
                                          },
                                        )
                                      : Container(
                                          height: 120,
                                          color: Colors.grey.shade300,
                                          child: const Center(
                                            child: Icon(
                                              Icons.image,
                                              size: 40,
                                            ),
                                          ),
                                        ),
                                ),

                                Padding(
                                  padding: const EdgeInsets.all(10),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [

                                      Text(
                                        item.penjelasanTemuan ?? "-",
                                        maxLines: 2,
                                        overflow:
                                            TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight:
                                              FontWeight.bold,
                                        ),
                                      ),

                                      const SizedBox(height: 8),

                                      Container(
                                        padding:
                                            const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.green
                                              .withOpacity(0.15),
                                          borderRadius:
                                              BorderRadius.circular(
                                                  20),
                                        ),
                                        child: Text(
                                          item.displayStatus,
                                          style: const TextStyle(
                                            color: Colors.green,
                                            fontWeight:
                                                FontWeight.w600,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                    ],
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
                    const InspectionListScreen(
                      area: "process",
                      lokasi: "",
                    ),
                  ),
                  _menu(
                    context,
                    "5R Lab",
                    Icons.science,
                    const InspectionListScreen(
                      area: "laboratorium",
                      lokasi: "",
                    ),
                  ),
                  _menu(
                    context,
                    "K3",
                    Icons.security,
                    const InspectionListScreen(
                      area: "k3",
                      lokasi: "",
                    ),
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

  int total = 0;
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
    final process = await service.getInspections("process");
    final lab = await service.getInspections("laboratorium");
    final k3 = await service.getInspections("k3");

    final data = [...process, ...lab, ...k3];

    int p = 0;
    int c = 0;
    int w = 0;
    int a = 0;
    int o = 0;

    for (var item in data) {

      final status =
          (item.status ?? "").toUpperCase();

      if (status == "IN_PROGRESS") {
        p++;
      }

      if (status == "CLOSED") {
        c++;
      }

      if (status == "APPROVED") {
        a++;
        c++; // approved tetap dihitung closed
      }

      if (status == "CLOSED" &&
          !item.isApproved) {
        w++;
      }

      if (item.tanggal != null &&
          status != "APPROVED") {

        final target =
            item.tanggal!.add(
          const Duration(days: 7),
        );

        if (target.isBefore(DateTime.now())) {
          o++;
        }
      }
    }

    setState(() {
      total = data.length;
      progress = p;
      closed = c;
      waiting = w;
      approved = a;
      overdue = o;
    });
  }

  Widget statCard(
    String title,
    String value,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 20,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(18),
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

          const SizedBox(height: 10),

          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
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
        title: appBarTitleWithLogo("GRAFIK"),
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
                  const SizedBox(width: 8),
                  Expanded(
                    child: statCard(
                      "Progress",
                      progress.toString(),
                      Colors.orange,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: statCard(
                      "Closed",
                      closed.toString(),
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
                      "Waiting",
                      waiting.toString(),
                      Colors.green,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: statCard(
                      "Approved",
                      approved.toString(),
                      Colors.indigo,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: statCard(
                      "Overdue",
                      overdue.toString(),
                      Colors.red,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              /// MINI CHART
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [

                    const Text(
                      "Status Inspeksi",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 20),

                    SizedBox(
                      height: 250,
                      child: PieChart(
                        PieChartData(
                          sectionsSpace: 3,
                          centerSpaceRadius: 55,
                          sections: [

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
                                color: Colors.teal,
                                radius: 70,
                              ),

                            if (waiting > 0)
                              PieChartSectionData(
                                value: waiting.toDouble(),
                                title: waiting.toString(),
                                color: Colors.green,
                                radius: 70,
                              ),

                            if (approved > 0)
                              PieChartSectionData(
                                value: approved.toDouble(),
                                title: approved.toString(),
                                color: Colors.indigo,
                                radius: 70,
                              ),

                            if (overdue > 0)
                              PieChartSectionData(
                                value: overdue.toDouble(),
                                title: overdue.toString(),
                                color: Colors.red,
                                radius: 70,
                              ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    _legendRow(
                      Colors.orange,
                      "Progress",
                      progress,
                    ),

                    _legendRow(
                      Colors.teal,
                      "Closed",
                      closed,
                    ),

                    _legendRow(
                      Colors.green,
                      "Waiting",
                      waiting,
                    ),

                    _legendRow(
                      Colors.indigo,
                      "Approved",
                      approved,
                    ),

                    _legendRow(
                      Colors.red,
                      "Overdue",
                      overdue,
                    ),
                  ],
                ),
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
    Widget _legendRow(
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
                borderRadius: BorderRadius.circular(4),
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
}