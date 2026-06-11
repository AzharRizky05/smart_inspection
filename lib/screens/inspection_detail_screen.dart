import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/inspection_model.dart';
import 'inspection_form_screen.dart';
import 'photo_view_screen.dart';

class InspectionDetailScreen extends StatelessWidget {
  final Inspection inspection;

  const InspectionDetailScreen({
    super.key,
    required this.inspection,
  });

  Widget section({required String title, required Widget child}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style:
                  const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          const SizedBox(height: 10),
          child
        ],
      ),
    );
  }

  Widget infoItem(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    /// ================= LOGIC TARGET =================
    final now = DateTime.now();

    final status =
        inspection.displayStatus.toUpperCase();

    DateTime? targetSelesai = inspection.targetSelesai;

    /// fallback jika belum ada di DB → pakai default 7 hari
    if (targetSelesai == null && inspection.tanggal != null) {
      targetSelesai = inspection.tanggal!.add(const Duration(days: 7));
    }

    String sisaHari = "-";
    String statusDeadline = "-";
    Color warna = Colors.grey;

    if (targetSelesai != null) {

      final diff =
          targetSelesai.difference(now).inDays;

      final selesai =
          status == "CLOSED" ||
          status == "APPROVED";

      if (selesai) {

        sisaHari = "Selesai";
        statusDeadline = "✅ Selesai";
        warna = Colors.green;

      } else {

        sisaHari = "$diff hari";

        if (diff < 0) {

          statusDeadline = "🔴 Terlambat";
          warna = Colors.red;

        } else if (diff <= 2) {

          statusDeadline = "🟡 Mendekati deadline";
          warna = Colors.orange;

        } else {

          statusDeadline = "🟢 Belum lewat";
          warna = Colors.green;

        }
      }
    }

    return Scaffold(
      backgroundColor: Colors.grey[100],

      appBar: AppBar(
        title: const Text(
          "Detail Inspeksi",
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.green,
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.green,
        child: const Icon(Icons.edit, color: Colors.white),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => InspectionFormScreen(
                area: inspection.area,
                inspectionId: inspection.id,
              ),
            ),
          );
        },
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            /// ================= FOTO TEMUAN =================
            if (inspection.temuanImage != null)
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PhotoViewScreen(
                        imageUrl: inspection.temuanImage!,
                      ),
                    ),
                  );
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 12,
                      )
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: Image.network(
                      inspection.temuanImage!,
                      width: double.infinity,
                      height: 220,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),

            /// ================= DATA UTAMA =================
            section(
              title: "Informasi Utama",
              child: Column(
                children: [
                  infoItem(
                    "Tanggal Temuan",
                    inspection.tanggal != null
                        ? DateFormat("dd/MM/yyyy").format(inspection.tanggal!)
                        : "-",
                  ),
                  infoItem("Lokasi", inspection.lokasi ?? "-"),
                  infoItem("Kategori", inspection.kategori ?? "-"),
                  infoItem("Klasifikasi", inspection.klasifikasi ?? "-"),
                ],
              ),
            ),

            section(
              title: "Detail Temuan",
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  infoItem("Kategori Level", inspection.kategoriLevel ?? "-"),
                  infoItem("Kategori Temuan", inspection.kategoriTemuan ?? "-"),
                  infoItem(
                    "Frekuensi",
                    inspection.frekuensiTemuan?.toString() ?? "-",
                  ),
                  const SizedBox(height: 12),

                  const Text(
                    "Penjelasan Temuan",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.centerLeft,
                    child: Text(
                      inspection.penjelasanTemuan ?? "-",
                      textAlign: TextAlign.left,
                      style: const TextStyle(
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            /// ================= TARGET (BARU) =================
            section(
              title: "Target Penyelesaian",
              child: Column(
                children: [
                  infoItem(
                    "Target Selesai",
                    targetSelesai != null
                        ? DateFormat("dd/MM/yyyy").format(targetSelesai)
                        : "-",
                  ),
                  infoItem("Sisa Hari", sisaHari),

                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        const SizedBox(
                          width: 130,
                          child: Text(
                            "Status Deadline",
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                        Text(
                          statusDeadline,
                          style: TextStyle(
                            color: warna,
                            fontWeight: FontWeight.bold,
                          ),
                        )
                      ],
                    ),
                  ),
                ],
              ),
            ),

            /// ================= TINDAKAN =================
            section(
              title: "Tindakan Perbaikan",
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  if (inspection.tindakanImage != null)
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => PhotoViewScreen(
                              imageUrl: inspection.tindakanImage!,
                            ),
                          ),
                        );
                      },
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Image.network(
                          inspection.tindakanImage!,
                          width: double.infinity,
                          height: 200,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),

                  const SizedBox(height: 12),

                  infoItem(
                    "Tanggal",
                    inspection.tanggalPerbaikan != null
                        ? DateFormat("dd/MM/yyyy")
                            .format(inspection.tanggalPerbaikan!)
                        : "-",
                  ),

                  const SizedBox(height: 12),

                  const Text(
                    "Penjelasan Perbaikan",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      inspection.penjelasanPerbaikan ?? "-",
                    ),
                  ),

                  infoItem("PIC", inspection.pic ?? "-"),

                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        const SizedBox(
                          width: 130,
                          child: Text(
                            "Status",
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: (
                              inspection.displayStatus == "CLOSED" ||
                              inspection.displayStatus == "APPROVED"
                            )
                                ? Colors.green.withOpacity(0.15)
                                : Colors.orange.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            inspection.displayStatus ?? "-",
                            style: TextStyle(
                              color: (
                                inspection.displayStatus == "CLOSED" ||
                                inspection.displayStatus == "APPROVED"
                              )
                                  ? Colors.green
                                  : Colors.orange,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        )
                      ],
                    ),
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