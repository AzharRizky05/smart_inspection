import 'package:flutter/material.dart';
import '../models/inspection_model.dart';
import '../services/inspection_service.dart';
import '../widgets/inspection_card.dart';
import 'inspection_form_screen.dart';
import '../services/excel_service.dart';

class InspectionListScreen extends StatefulWidget {
  final String area;
  final String lokasi;

  const InspectionListScreen({
    super.key,
    required this.area,
    required this.lokasi,
  });

  @override
  State<InspectionListScreen> createState() => _InspectionListScreenState();
}

class _InspectionListScreenState extends State<InspectionListScreen> {

  final InspectionService service = InspectionService();

  late Future<List<Inspection>> futureInspections;

  @override
  void initState() {
    super.initState();
    _loadInspections();
  }

  void _loadInspections() {
    if (widget.lokasi.isEmpty) {
      futureInspections =
          service.getInspections(widget.area);
    } else {
      futureInspections =
          service.getInspectionsByLocation(
        widget.area,
        widget.lokasi,
      );
    }
  }

  Future<void> _refresh() async {
    setState(() {
      _loadInspections();
    });
  }

  Future<void> _delete(String id) async {
    final confirm = await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Hapus Data"),
        content: const Text("Yakin ingin menghapus inspeksi ini?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Batal"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Hapus"),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await service.deleteInspection(id);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Data berhasil dihapus")),
        );
        _refresh();
      }
    }
  }

  Future<void> _edit(Inspection inspection) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => InspectionFormScreen(
          area: widget.area,
          inspectionId: inspection.id,
        ),
      ),
    );

    _refresh();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: Colors.grey[100],

      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.green,
        title: Text(
          widget.lokasi.isEmpty
              ? widget.area.toUpperCase()
              : "${widget.area.toUpperCase()} - ${widget.lokasi}",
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
                  onEdit: () => _edit(inspection),
                  onDelete: () => _delete(inspection.id),
                );
              },
            ),
          );
        },
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.green,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () async {

          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                InspectionFormScreen(
                  area: widget.area,
                ),
            ),
          );

          _refresh();
        },
      ),
    );
  }
}