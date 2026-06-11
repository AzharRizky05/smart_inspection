import 'package:flutter/material.dart';

import '../models/inspection_model.dart';
import '../services/inspection_service.dart';
import 'pic_detail_screen.dart';

class PicAreaPage extends StatefulWidget {
  final String area;

  const PicAreaPage({
    super.key,
    required this.area,
  });

  @override
  State<PicAreaPage> createState() =>
      _PicAreaPageState();
}

class _PicAreaPageState
    extends State<PicAreaPage> {

  final service = InspectionService();

  List<Inspection> inspections = [];

  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {

    try {

      final data =
          await service.getPicAreaInspections(
        widget.area,
      );

      setState(() {
        inspections = data;
        loading = false;
      });

    } catch (e) {

      setState(() {
        loading = false;
      });

    }
  }

  Color statusColor(String status) {

    switch (status.toUpperCase()) {

      case "OPEN":
        return Colors.red;

      case "IN_PROGRESS":
        return Colors.orange;

      case "CLOSED":
        return Colors.blue;

      case "APPROVED":
        return Colors.green;

      case "REJECTED":
        return Colors.red;

      default:
        return Colors.grey;
    }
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
              fontWeight:
                  FontWeight.bold,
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

    final total = inspections.length;

    final progress = inspections
        .where(
          (e) =>
              e.status ==
              "IN_PROGRESS",
        )
        .length;

    final waiting = inspections
        .where(
          (e) =>
              e.status == "CLOSED" &&
              !e.isApproved,
        )
        .length;

    return Scaffold(
      backgroundColor:
          Colors.grey.shade100,

      appBar: AppBar(
        backgroundColor: Colors.green,
        title: Text(
          widget.area.toUpperCase(),
        ),
      ),

      body: loading
          ? const Center(
              child:
                  CircularProgressIndicator(),
            )
          : RefreshIndicator(
              onRefresh: loadData,
              child: Column(
                children: [

                  Padding(
                    padding:
                        const EdgeInsets.all(
                      16,
                    ),
                    child: Row(
                      children: [

                        Expanded(
                          child: statCard(
                            "Total",
                            total,
                            Colors.blue,
                          ),
                        ),

                        const SizedBox(
                          width: 8,
                        ),

                        Expanded(
                          child: statCard(
                            "Progress",
                            progress,
                            Colors.orange,
                          ),
                        ),

                        const SizedBox(
                          width: 8,
                        ),

                        Expanded(
                          child: statCard(
                            "Waiting",
                            waiting,
                            Colors.green,
                          ),
                        ),
                      ],
                    ),
                  ),

                  Expanded(
                    child: inspections.isEmpty
                        ? const Center(
                            child: Text(
                              "Belum ada tugas",
                            ),
                          )
                        : ListView.builder(
                            itemCount:
                                inspections.length,
                            itemBuilder:
                                (context,
                                    index) {

                              final item =
                                  inspections[
                                      index];

                              return Card(
                                margin:
                                    const EdgeInsets.symmetric(
                                  horizontal:
                                      16,
                                  vertical:
                                      6,
                                ),
                                child: ListTile(

                                  leading:
                                      CircleAvatar(
                                    backgroundColor:
                                        statusColor(
                                      item.displayStatus,
                                    ),
                                    child:
                                        const Icon(
                                      Icons.assignment,
                                      color: Colors
                                          .white,
                                    ),
                                  ),

                                  title: Text(
                                    item.penjelasanTemuan ??
                                        "-",
                                    maxLines: 1,
                                    overflow:
                                        TextOverflow.ellipsis,
                                  ),

                                  subtitle:
                                      Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [

                                      Text(
                                        item.lokasi ??
                                            "-",
                                      ),

                                      Text(
                                        item.displayStatus,
                                        style:
                                            TextStyle(
                                          color:
                                              statusColor(
                                            item.displayStatus,
                                          ),
                                          fontWeight:
                                              FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),

                                  trailing:
                                      item.isOverdue
                                          ? const Icon(
                                              Icons.warning,
                                              color:
                                                  Colors.red,
                                            )
                                          : null,

                                  onTap: () {

                                    Navigator
                                        .push(
                                      context,
                                      MaterialPageRoute(
                                        builder:
                                            (_) =>
                                                PicDetailScreen(
                                          inspection:
                                              item,
                                        ),
                                      ),
                                    ).then(
                                      (_) =>
                                          loadData(),
                                    );
                                  },
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
    );
  }
}