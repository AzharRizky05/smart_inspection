import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../services/inspection_service.dart';
import '../widgets/pic_stat_card.dart';
import 'pic_area_page.dart';
import 'login_screen.dart';

class PicDashboardHome extends StatefulWidget {
  const PicDashboardHome({super.key});

  @override
  State<PicDashboardHome> createState() => _PicDashboardHomeState();
}

class _PicDashboardHomeState extends State<PicDashboardHome> {
  final service = InspectionService();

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
    final data = await service.getPicInspections();

    int p = 0;
    int c = 0;
    int w = 0;
    int a = 0;
    int o = 0;

    for (var item in data) {
      if (item.status == "IN_PROGRESS") {
        p++;
      }

      if (item.status == "CLOSED") {
        c++;
      }

      if (item.status == "CLOSED" && !item.isApproved) {
        w++;
      }

      if (item.status == "APPROVED") {
        a++;
      }

      if (item.isOverdue && item.status != "APPROVED") {
        o++;
      }
    }

    setState(() {
      total = data.length;
      progress = p;
      closed = c;
      waiting = w;
      approved = a;
      overdue = o;

      latest = data.take(5).toList();
    });
  }

  Widget appBarTitleWithLogo(String title) {
    return Row(
      children: [
        Image.asset("assets/logo.png", height: 26),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Future<void> logout() async {
    await Supabase.instance.client.auth.signOut();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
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
          colors: [Colors.green, Colors.greenAccent],
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(greeting, style: const TextStyle(color: Colors.white)),

          const SizedBox(height: 6),

          const Text(
            "DASHBOARD PIC",
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 4),

          const Text(
            "Monitoring tugas perbaikan",
            style: TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }

  Widget activityCard(item) {
    return Container(
      width: 190,
      margin: const EdgeInsets.only(right: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
              child: item.temuanImage != null
                  ? Image.network(
                      item.temuanImage!,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    )
                  : Container(color: Colors.grey),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.penjelasanTemuan ?? "-",
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 8),

                Text(
                  item.displayStatus,
                  style: const TextStyle(color: Colors.green),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget menuArea(String title, IconData icon, String area) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => PicAreaPage(area: area)),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 35, color: Colors.green),

            const SizedBox(height: 10),

            Text(title, textAlign: TextAlign.center),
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

        title: appBarTitleWithLogo("DASHBOARD PIC"),

        actions: [
          IconButton(onPressed: logout, icon: const Icon(Icons.logout)),
        ],
      ),

      body: RefreshIndicator(
        onRefresh: loadData,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            welcomeHeader(),

            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: PicStatCard(
                    title: "Total",
                    value: total.toString(),
                    color: Colors.blue,
                    icon: Icons.assignment,
                  ),
                ),

                const SizedBox(width: 8),

                Expanded(
                  child: PicStatCard(
                    title: "Progress",
                    value: progress.toString(),
                    color: Colors.orange,
                    icon: Icons.build,
                  ),
                ),

                const SizedBox(width: 8),

                Expanded(
                  child: PicStatCard(
                    title: "Closed",
                    value: closed.toString(),
                    color: Colors.teal,
                    icon: Icons.task_alt,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            Row(
              children: [
                Expanded(
                  child: PicStatCard(
                    title: "Waiting",
                    value: waiting.toString(),
                    color: Colors.green,
                    icon: Icons.check,
                  ),
                ),

                const SizedBox(width: 8),

                Expanded(
                  child: PicStatCard(
                    title: "Approved",
                    value: approved.toString(),
                    color: Colors.indigo,
                    icon: Icons.verified,
                  ),
                ),

                const SizedBox(width: 8),

                Expanded(
                  child: PicStatCard(
                    title: "Overdue",
                    value: overdue.toString(),
                    color: Colors.red,
                    icon: Icons.warning,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            const Text(
              "Aktivitas Terakhir",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            SizedBox(
              height: 220,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: latest.length,
                itemBuilder: (context, index) {
                  return activityCard(latest[index]);
                },
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              "Area Tugas",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              children: [
                menuArea("5R Process", Icons.factory, "process"),

                menuArea("5R Lab", Icons.science, "laboratorium"),

                menuArea("K3", Icons.security, "k3"),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
