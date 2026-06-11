import 'package:flutter/material.dart';
import '../models/inspection_model.dart';
import '../screens/inspection_detail_screen.dart';

class InspectionCard extends StatelessWidget {
  final Inspection inspection;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  final bool readOnly;
  final Widget? detailPage;

  const InspectionCard({
    super.key,
    required this.inspection,
    this.onEdit,
    this.onDelete,
    this.readOnly = false,
    this.detailPage,
  });

  /// 🔥 Badge warna berdasarkan status
  Color _getStatusColor() {

    if (inspection.status == "APPROVED") {
      return Colors.green;
    }

    if (inspection.status == "REJECTED") {
      return Colors.red;
    }

    if (inspection.displayStatus ==
        "WAITING APPROVAL") {
          return Colors.blue;
        }

    if (inspection.tanggal != null) {

      final deadline =
          inspection.tanggal!.add(const Duration(days: 7));

      if (DateTime.now().isAfter(deadline) &&
          inspection.status != "CLOSED") {
        return Colors.red;
      }
    }

    if (inspection.status == "OPEN") {
      return Colors.orange;
    }

    if (inspection.status == "IN_PROGRESS") {
      return Colors.amber;
    }

    return Colors.grey;
  }

  String getStatusText() {

    /// APPROVED
    if (inspection.status == "APPROVED") {
      return "APPROVED";
    }

    /// REJECTED
    if (inspection.status == "REJECTED") {
      return "REJECTED";
    }

    /// CLOSED tapi belum approve
    if (inspection.status == "CLOSED" &&
        inspection.isApproved == false) {
      return "WAITING APPROVAL";
    }

    /// CLOSED dan sudah approve
    if (inspection.status == "CLOSED" &&
        inspection.isApproved == true) {
      return "CLOSED";
    }

    /// CEK OVERDUE
    if (inspection.tanggal != null) {

      final deadline =
          inspection.tanggal!.add(const Duration(days: 7));

      if (DateTime.now().isAfter(deadline) &&
          inspection.status != "CLOSED") {
        return "OVERDUE";
      }
    }

    /// OPEN
    if (inspection.status == "OPEN") {
      return "OPEN";
    }

    /// IN_PROGRESS
    if (inspection.status == "IN_PROGRESS") {
      return "IN PROGRESS";
    }

    return inspection.status ?? "-";
  }

  /// 🔥 HITUNG DEADLINE (TIDAK DIUBAH)
  Map<String, dynamic> _getDeadlineInfo() {

    if (
        inspection.status == "CLOSED" ||
        inspection.status == "APPROVED" ||
        inspection.tanggalPerbaikan != null
    ) {
      return {
        "label": "✅ Selesai",
        "color": Colors.green,
      };
    }

    if (inspection.tanggal == null) {
      return {
        "label": "-",
        "color": Colors.grey,
      };
    }

    final target =
        inspection.tanggal!.add(const Duration(days: 7));

    final now = DateTime.now();

    final diff =
        target.difference(now).inDays;

    if (diff < 0) {
      return {
        "label": "🔴 Terlambat",
        "color": Colors.red,
      };
    } else if (diff <= 2) {
      return {
        "label": "🟡 Mendekati deadline",
        "color": Colors.orange,
      };
    } else {
      return {
        "label": "🟢 Belum lewat",
        "color": Colors.green,
      };
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusColor =
        _getStatusColor();
    final deadline = _getDeadlineInfo();

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),

      child: Stack(
        children: [

          /// 🔹 KONTEN UTAMA
          InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () {

              if (detailPage != null) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => detailPage!,
                  ),
                );

                return;
              }

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => InspectionDetailScreen(
                    inspection: inspection,
                  ),
                ),
              );
            },

            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  /// 🔹 IMAGE
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: inspection.temuanImage != null
                        ? Image.network(
                            inspection.temuanImage!,
                            width: 60,
                            height: 60,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                const Icon(Icons.broken_image, size: 40),
                          )
                        : Container(
                            width: 60,
                            height: 60,
                            color: Colors.grey.shade200,
                            child: const Icon(Icons.image, size: 30),
                          ),
                  ),

                  const SizedBox(width: 12),

                  /// 🔹 TEXT CONTENT
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                inspection.penjelasanTemuan ?? "Temuan Tanpa Judul",
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const Icon(Icons.arrow_forward_ios, size: 14),
                          ],
                        ),

                        const SizedBox(height: 6),

                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [

                            Text(
                              "Lokasi : ${inspection.lokasi ?? "-"}",
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),

                            const SizedBox(height: 4),

                            Text(
                              "PIC : ${inspection.pic ?? "-"}",
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),

                            const SizedBox(height: 4),

                            Text(
                              "Tanggal : ${inspection.tanggal?.day}/${inspection.tanggal?.month}/${inspection.tanggal?.year}",
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 8),

                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            getStatusText(),
                            style: TextStyle(
                              color: statusColor,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),

                        const SizedBox(height: 6),

                        Text(
                          inspection.tanggal != null
                              ? "Deadline : ${inspection.tanggal!.add(const Duration(days: 7)).day}/${inspection.tanggal!.add(const Duration(days: 7)).month}/${inspection.tanggal!.add(const Duration(days: 7)).year}"
                              : "-",
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),

                        const SizedBox(height: 6),

                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: deadline["color"].withOpacity(0.15),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            deadline["label"],
                            style: TextStyle(
                              color: deadline["color"],
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),

                        const SizedBox(height: 28),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          /// 🔥 TOMBOL DIPERBESAR (FIX UNTUK USER TUA)
          Positioned(
            right: 8,
            bottom: 8,
            child: Row(
              children: [

                if (onEdit != null)
                  GestureDetector(
                    onTap: onEdit,
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.edit,
                        size: 24,
                        color: Colors.blue,
                      ),
                    ),
                  ),

                if (onEdit != null && onDelete != null)
                  const SizedBox(width: 10),

                if (onDelete != null)
                  GestureDetector(
                    onTap: onDelete,
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.delete,
                        size: 24,
                        color: Colors.red,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}