import 'package:flutter/material.dart';

import '../models/inspection_model.dart';
import '../services/inspection_service.dart';
import 'pic_detail_screen.dart';

class PicTaskScreen extends StatefulWidget {
  const PicTaskScreen({super.key});

  @override
  State<PicTaskScreen> createState() => _PicTaskScreenState();
}

class _PicTaskScreenState extends State<PicTaskScreen>
    with SingleTickerProviderStateMixin {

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

  late TabController tabController;

  @override
  void initState() {
    super.initState();

    tabController = TabController(
      length: 3,
      vsync: this,
    );
  }

  Widget statusChip(String status) {

    Color color = Colors.grey;

    switch (status.toUpperCase()) {

      case "OPEN":
        color = Colors.red;
        break;

      case "IN_PROGRESS":
        color = Colors.orange;
        break;

      case "CLOSED":
        color = Colors.blue;
        break;

      case "APPROVED":
        color = Colors.green;
        break;

      case "REJECTED":
        color = Colors.red;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget inspectionCard(Inspection item) {
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => PicDetailScreen(
                inspection: item,
              ),
            ),
          );

          setState(() {});
        },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [

              /// ICON
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.assignment,
                  color: Colors.green,
                  size: 30,
                ),
              ),

              const SizedBox(width: 14),

              /// ISI
              Expanded(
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
                        fontSize: 17,
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Row(
                      children: [
                        const Icon(
                          Icons.location_on,
                          size: 16,
                          color: Colors.grey,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            item.lokasi ?? "-",
                            style: TextStyle(
                              color:
                                  Colors.grey.shade700,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    statusChip(
                      item.displayStatus,
                    ),
                  ],
                ),
              ),

              const Icon(
                Icons.chevron_right,
                color: Colors.grey,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildPendingTab() {

    return FutureBuilder<List<Inspection>>(
      future: service.getPendingInspections(),
      builder: (context, snapshot) {

        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        final data = snapshot.data!;

        if (data.isEmpty) {
          return const Center(
            child: Text(
              "Tidak ada tugas",
            ),
          );
        }

        return ListView.builder(
          itemCount: data.length,
          itemBuilder: (_, i) =>
              inspectionCard(data[i]),
        );
      },
    );
  }

  Widget buildWaitingApprovalTab() {

    return FutureBuilder<List<Inspection>>(
      future: service.getWaitingApproval(),
      builder: (context, snapshot) {

        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        final data = snapshot.data!;

        if (data.isEmpty) {
          return const Center(
            child: Text(
              "Tidak ada data approval",
            ),
          );
        }

        return ListView.builder(
          itemCount: data.length,
          itemBuilder: (_, i) =>
              inspectionCard(data[i]),
        );
      },
    );
  }

  Widget buildHistoryTab() {

    return FutureBuilder<List<Inspection>>(
      future: service.getMyPicHistory(),
      builder: (context, snapshot) {

        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        final data = snapshot.data!;
     
        if (data.isEmpty) {
          return const Center(
            child: Text(
              "Belum ada riwayat",
            ),
          );
        }

        return ListView.builder(
          itemCount: data.length,
          itemBuilder: (_, i) =>
              inspectionCard(data[i]),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: appBarTitleWithLogo(
          "TUGAS SAYA",
        ),
        backgroundColor: Colors.green,

        bottom: TabBar(
          controller: tabController,
          indicatorColor: Colors.white,
          indicatorWeight: 4,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          labelStyle: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
          tabs: const [
            Tab(text: "Tugas"),
            Tab(text: "Approval"),
            Tab(text: "Riwayat"),
          ],
        ),
      ),

      body: Column(
        children: [

          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.green.shade400,
                  Colors.green.shade200,
                ],
              ),
              borderRadius:
                  BorderRadius.circular(20),
            ),
            child: const Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  "Monitoring Tugas PIC",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  "Kelola tugas perbaikan dan approval inspeksi",
                  style: TextStyle(
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: TabBarView(
              controller: tabController,
              children: [
                buildPendingTab(),
                buildWaitingApprovalTab(),
                buildHistoryTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}