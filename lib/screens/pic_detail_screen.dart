import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'photo_view_screen.dart';

import '../widgets/image_picker_widget.dart';
import '../models/inspection_model.dart';
import '../services/inspection_service.dart';

class PicDetailScreen extends StatefulWidget {
  final Inspection inspection;

  const PicDetailScreen({
    super.key,
    required this.inspection,
  });

  @override
  State<PicDetailScreen> createState() =>
      _PicDetailScreenState();
}

class _PicDetailScreenState
    extends State<PicDetailScreen> {

  final service = InspectionService();

  final keteranganController =
      TextEditingController();

  DateTime? tanggalPerbaikan;

  File? tindakanImage;

  bool loading = false;

  Future<void> pickImage() async {
    final picker = ImagePicker();

    final image = await picker.pickImage(
      source: ImageSource.camera,
    );

    if (image == null) return;

    setState(() {
      tindakanImage = File(image.path);
    });
  }

  Future<void> startTask() async {
    await service.startInspection(
      widget.inspection.id,
    );

    if (mounted) {
      Navigator.pop(context);
    }
  }

  Future<void> saveAndClose() async {

    if (widget.inspection.isOverdue) {
      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            "Tugas sudah OVERDUE dan tidak dapat diedit",
          ),
        ),
      );
      return;
    }

    setState(() {
      loading = true;
    });

    String? imageUrl;

    if (tindakanImage != null) {
      imageUrl =
          await service.uploadImage(
        tindakanImage!,
      );
    }

    await service.updatePicAction(
      widget.inspection.id,
      tindakanImage: imageUrl,
      tanggalPerbaikan:
          tanggalPerbaikan,
      penjelasanPerbaikan:
          keteranganController.text,
    );

    await service.closeInspection(
      widget.inspection.id,
    );

    setState(() {
      loading = false;
    });

    if (mounted) {
      Navigator.pop(context);
    }
  }

  Future<void> approve() async {
    await service.approveInspection(
      widget.inspection.id,
    );

    if (mounted) {
      Navigator.pop(context);
    }
  }

  Future<void> reject() async {
    await service.rejectInspection(
      widget.inspection.id,
    );

    if (mounted) {
      Navigator.pop(context);
    }
  }

  Widget section({
    required String title,
    required Widget child,
  }) {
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
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }

  Widget infoItem(
    String title,
    String value,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 6,
      ),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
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
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final inspection = widget.inspection;

    final now = DateTime.now();

    DateTime? targetSelesai;

    if (inspection.tanggal != null) {
      targetSelesai =
          inspection.tanggal!.add(
        const Duration(days: 7),
      );
    }

    print(
      "PENJELASAN DB = ${inspection.penjelasanPerbaikan}",
    );

    String sisaHari = "-";
    String statusDeadline = "-";
    Color warna = Colors.grey;

    // TAMBAHKAN BLOK INI
    if (targetSelesai != null) {

      final diff =
          targetSelesai.difference(now).inDays;

      sisaHari = "$diff hari";

      final status =
          inspection.status?.toUpperCase() ?? "";

      if (
          status == "CLOSED" ||
          status == "APPROVED"
      ) {

        statusDeadline =
            "✅ Sudah Selesai";

        warna = Colors.green;

      } else if (diff < 0) {

        statusDeadline =
            "🔴 Terlambat";

        warna = Colors.red;

      } else if (diff <= 2) {

        statusDeadline =
            "🟡 Mendekati Deadline";

        warna = Colors.orange;

      } else {

        statusDeadline =
            "🟢 Belum Lewat";

        warna = Colors.green;
      }
    }

    Color statusColor = Colors.orange;

    if (inspection.status == "IN_PROGRESS") {
      statusColor = Colors.blue;
    }

    if (inspection.status == "CLOSED") {
      statusColor = Colors.green;
    }

    return Scaffold(
      backgroundColor: const Color(0xffF5F6F8),

      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.green,
        title: const Text(
          "Detail Tugas PIC",
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),

        child: Column(
          children: [

            /// CARD TEMUAN
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),

              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                  ),
                ],
              ),

              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [

                  Row(
                    mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                    children: [

                      Expanded(
                        child: Text(
                          inspection.penjelasanTemuan ??
                              "-",
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),
                      ),

                      Container(
                        padding:
                            const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor
                              .withOpacity(0.15),
                          borderRadius:
                              BorderRadius.circular(
                                  30),
                        ),
                        child: Text(
                          inspection.displayStatus,
                          style: TextStyle(
                            color: statusColor,
                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 15),

                  if (inspection.isOverdue)
                    Container(
                      padding:
                          const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        borderRadius:
                            BorderRadius.circular(
                                12),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.warning,
                            color: Colors.red,
                          ),
                          SizedBox(width: 8),
                          Text(
                            "OVERDUE > 7 Hari",
                            style: TextStyle(
                              color: Colors.red,
                              fontWeight:
                                  FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            /// FOTO TEMUAN
            if (inspection.temuanImage != null)
              Container(
                decoration: BoxDecoration(
                  borderRadius:
                      BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color:
                          Colors.black.withOpacity(
                              0.05),
                      blurRadius: 10,
                    )
                  ],
                ),
                child: ClipRRect(
                  borderRadius:
                      BorderRadius.circular(20),
                  child: Image.network(
                    inspection.temuanImage!,
                    width: double.infinity,
                    height: 220,
                    fit: BoxFit.cover,
                  ),
                ),
              ),

            const SizedBox(height: 20),

            section(
              title: "Informasi Utama",
              child: Column(
                children: [
                  infoItem(
                    "Tanggal",
                    inspection.tanggal != null
                        ? DateFormat("dd/MM/yyyy")
                            .format(
                            inspection.tanggal!,
                          )
                        : "-",
                  ),

                  infoItem(
                    "Lokasi",
                    inspection.lokasi ?? "-",
                  ),

                  infoItem(
                    "Kategori",
                    inspection.kategori ?? "-",
                  ),

                  infoItem(
                    "Klasifikasi",
                    inspection.klasifikasi ?? "-",
                  ),
                ],
              ),
            ),

            section(
              title: "Detail Temuan",
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  infoItem(
                    "Level",
                    inspection.kategoriLevel ?? "-",
                  ),

                  infoItem(
                    "Kategori Temuan",
                    inspection.kategoriTemuan ?? "-",
                  ),

                  infoItem(
                    "Frekuensi",
                    inspection.frekuensiTemuan
                            ?.toString() ??
                        "-",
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
                    child: Text(
                      inspection.penjelasanTemuan ?? "-",
                    ),
                  ),
                ],
              ),
            ),

            section(
              title: "Target Penyelesaian",
              child: Column(
                children: [

                  infoItem(
                    "Target Selesai",
                    targetSelesai != null
                        ? DateFormat(
                            "dd/MM/yyyy",
                          ).format(
                            targetSelesai,
                          )
                        : "-",
                  ),

                  infoItem(
                    "Sisa Hari",
                    sisaHari,
                  ),

                  Padding(
                    padding:
                        const EdgeInsets.symmetric(
                      vertical: 6,
                    ),
                    child: Row(
                      children: [

                        const SizedBox(
                          width: 130,
                          child: Text(
                            "Status Deadline",
                            style: TextStyle(
                              fontWeight:
                                  FontWeight.w600,
                            ),
                          ),
                        ),

                        Expanded(
                          child: Text(
                            statusDeadline,
                            style: TextStyle(
                              color: warna,
                              fontWeight:
                                  FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            if (
              inspection.status == "CLOSED" ||
              inspection.status == "APPROVED"
            )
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

                  const SizedBox(height: 12),

                  infoItem(
                    "PIC",
                    inspection.pic ?? "-",
                  ),

                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 6,
                    ),
                    child: Row(
                      children: [

                        const SizedBox(
                          width: 130,
                          child: Text(
                            "Status",
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),

                        Container(
                          padding:
                              const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: (
                              inspection.displayStatus ==
                                      "CLOSED" ||
                                  inspection.displayStatus ==
                                      "APPROVED"
                            )
                                ? Colors.green.withOpacity(0.15)
                                : Colors.orange.withOpacity(0.15),
                            borderRadius:
                                BorderRadius.circular(20),
                          ),
                          child: Text(
                            inspection.displayStatus ?? "-",
                            style: TextStyle(
                              color: (
                                inspection.displayStatus ==
                                        "CLOSED" ||
                                    inspection.displayStatus ==
                                        "APPROVED"
                              )
                                  ? Colors.green
                                  : Colors.orange,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            /// OPEN
            if (inspection.status == "OPEN")
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: startTask,
                  style:
                      ElevatedButton.styleFrom(
                    backgroundColor:
                        Colors.green,
                    shape:
                        RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(
                              16),
                    ),
                  ),
                  child: const Text(
                    "MULAI PEKERJAAN",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),
                ),
              ),

            /// IN PROGRESS
            if (inspection.status ==
                "IN_PROGRESS")
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.all(20),

                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius:
                      BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color:
                          Colors.black.withOpacity(
                              0.05),
                      blurRadius: 10,
                    ),
                  ],
                ),

                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [

                    const SizedBox(height: 12),

                    const Text(
                      "Penjelasan Perbaikan",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    TextField(
                      controller: keteranganController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        hintText: "Masukkan penjelasan perbaikan",
                        filled: true,
                        fillColor: Colors.grey.shade100,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    const Text(
                      "Tanggal Perbaikan",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 10),

                    InkWell(
                      onTap: () async {

                        final picked =
                            await showDatePicker(
                          context: context,
                          firstDate:
                              DateTime(2024),
                          lastDate:
                              DateTime(2100),
                          initialDate:
                              DateTime.now(),
                        );

                        if (picked == null) return;

                        setState(() {
                          tanggalPerbaikan =
                              picked;
                        });
                      },

                      child: Container(
                        padding:
                            const EdgeInsets.all(
                                16),
                        decoration:
                            BoxDecoration(
                          color:
                              Colors.grey.shade100,
                          borderRadius:
                              BorderRadius
                                  .circular(16),
                        ),

                        child: Row(
                          children: [

                            const Icon(
                              Icons.calendar_month,
                              color: Colors.green,
                            ),

                            const SizedBox(
                                width: 10),

                            Text(
                              tanggalPerbaikan ==
                                      null
                                  ? "Pilih tanggal"
                                  : tanggalPerbaikan!
                                      .toString()
                                      .split(
                                          " ")[0],
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    const Text(
                      "Foto Tindakan",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 10),

                    ImagePickerWidget(
                      onImageSelected: (file) {
                        setState(() {
                          tindakanImage = file;
                        });
                      },
                    ),

                    const SizedBox(height: 25),

                    SizedBox(
                      width: double.infinity,
                      height: 55,

                      child:
                          ElevatedButton(
                        onPressed: loading
                            ? null
                            : saveAndClose,

                        style:
                            ElevatedButton
                                .styleFrom(
                          backgroundColor:
                              Colors.green,
                          shape:
                              RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius
                                    .circular(
                                        16),
                          ),
                        ),

                        child: loading
                            ? const CircularProgressIndicator(
                                color:
                                    Colors.white,
                              )
                            : const Text(
                                "SELESAIKAN",
                                style:
                                    TextStyle(
                                  color:
                                      Colors.white,
                                  fontWeight:
                                      FontWeight
                                          .bold,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),

            /// CLOSED
            if (inspection.status == "CLOSED")
              Column(
                children: [

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: approve,
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            Colors.green,
                      ),
                      child: const Text(
                        "APPROVE",
                        style: TextStyle(
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: reject,
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            Colors.red,
                      ),
                      child: const Text(
                        "REJECT",
                        style: TextStyle(
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}