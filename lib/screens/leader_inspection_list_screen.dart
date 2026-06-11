import 'package:flutter/material.dart';
import '../models/inspection_model.dart';
import '../services/inspection_service.dart';
import '../widgets/inspection_card.dart';
import '../services/excel_service.dart';

class LeaderInspectionListScreen extends StatefulWidget {
  final String area;

  const LeaderInspectionListScreen({
    super.key,
    required this.area,
  });

  @override
  State<LeaderInspectionListScreen> createState()
      => _LeaderInspectionListScreenState();
}

class _LeaderInspectionListScreenState
    extends State<LeaderInspectionListScreen> {

  final InspectionService service = InspectionService();

  late Future<List<Inspection>> futureInspections;

  @override
  void initState() {
    super.initState();
    _loadInspections();
  }

  void _loadInspections() {
    futureInspections =
        service.getInspections(widget.area);
  }

  Future<void> _refresh() async {
    setState(() {
      _loadInspections();
    });
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: Colors.grey[100],

      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.green,
        title: Text(
          widget.area.toUpperCase(),
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),

        actions: [

          /// REFRESH
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () async {
              await _refresh();

              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Data diperbarui")),
                );
              }
            },
          ),

          /// 🔥 EXPORT (HANYA EXCEL)
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: () async {

              final data = await service.getInspections(widget.area);
              final path = await ExcelService.exportToExcel(data);

              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Export berhasil: $path")),
                );
              }
            },
          ),
        ],
      ),

      body: FutureBuilder<List<Inspection>>(
        future: futureInspections,
        builder: (context, snapshot) {

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text("Error: ${snapshot.error}"),
            );
          }

          final inspections = snapshot.data ?? [];

          if (inspections.isEmpty) {
            return const Center(
              child: Text("Belum ada data untuk area ini"),
            );
          }

          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: inspections.length,
              itemBuilder: (context, index) {

                final inspection = inspections[index];

                return InspectionCard(
                  inspection: inspection,
                  readOnly: true,
                );
              },
            ),
          );
        },
      ),
    );
  }
}