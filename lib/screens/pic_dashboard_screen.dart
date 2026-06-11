import 'package:flutter/material.dart';

import 'pic_dashboard_home.dart';
import 'pic_task_screen.dart';
import 'pic_grafik_page.dart';
import 'info_screen.dart';

class PicDashboardScreen extends StatefulWidget {
  const PicDashboardScreen({super.key});

  @override
  State<PicDashboardScreen> createState() =>
      _PicDashboardScreenState();
}

class _PicDashboardScreenState
    extends State<PicDashboardScreen> {

  int currentIndex = 0;

  final pages = const [
    PicDashboardHome(),
    PicTaskScreen(),
    PicGrafikPage(),
    InfoScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: pages[currentIndex],

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,

        type: BottomNavigationBarType.fixed,

        selectedItemColor: Colors.green,

        onTap: (index) {
          setState(() {
            currentIndex = index;
          });
        },

        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: "Dashboard",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.assignment),
            label: "Tugas Saya",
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