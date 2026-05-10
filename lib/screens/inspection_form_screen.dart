import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../services/inspection_service.dart';
import '../widgets/image_picker_widget.dart';
import '../widgets/number_stepper.dart';

class InspectionFormScreen extends StatefulWidget {
  final String area;
  final String? inspectionId;

  const InspectionFormScreen({
    super.key,
    required this.area,
    this.inspectionId,
  });

  @override
  State<InspectionFormScreen> createState() => _InspectionFormScreenState();
}

class _InspectionFormScreenState extends State<InspectionFormScreen> {
  final service = InspectionService();

  final TextEditingController penjelasanController = TextEditingController();
  final TextEditingController tindakanController = TextEditingController();
  final TextEditingController keteranganController = TextEditingController();
  final TextEditingController rekomendasiController = TextEditingController();

  DateTime? tanggal;
  DateTime? tanggalPerbaikan;

  String lokasi = "Produksi LOB";
  String kategori = "APD";
  String klasifikasi = "APD";
  String kategoriLevel = "Aktif";
  String kategoriTemuan = "Baru";
  String status = "In progress";
  String pic = "Produksi LOB";

  int frekuensi = 1;

  File? temuanImage;
  File? tindakanImage;

  /// 🔥 TAMBAHAN VARIABEL URL LAMA
  String? temuanImageUrlLama;
  String? tindakanImageUrlLama;

  Future<void> loadData() async {
    if (widget.inspectionId == null) return;

    final data = await service.supabase
        .from('inspections')
        .select()
        .eq('id', widget.inspectionId!)
        .single();

    setState(() {
      tanggal = data['tanggal'] != null
          ? DateTime.parse(data['tanggal'])
          : null;

      lokasi = data['lokasi'] ?? lokasi;
      kategori = data['kategori'] ?? kategori;
      klasifikasi = data['klasifikasi'] ?? klasifikasi;
      pic = data['pic'] ?? pic;
      status = data['status'] ?? status;

      penjelasanController.text = data['penjelasan_temuan'] ?? "";

      frekuensi = data['frekuensi_temuan'] ?? 1;

      tanggalPerbaikan = data['tanggal_perbaikan'] != null
          ? DateTime.parse(data['tanggal_perbaikan'])
          : null;

      /// 🔥 TAMBAHAN: Simpan URL lama jika sedang mode edit
      temuanImageUrlLama = data['temuan_image'];
      tindakanImageUrlLama = data['tindakan_image'];
    });
  }

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> _saveInspection() async {
    try {
      String? temuanUrl;
      String? tindakanUrl;

      /// 🔥 PERBAIKAN LOGIKA SAVE: Gunakan URL lama jika file baru kosong
      if (temuanImage != null) {
        temuanUrl = await service.uploadImage(temuanImage!);
      } else {
        temuanUrl = temuanImageUrlLama;
      }

      if (tindakanImage != null) {
        tindakanUrl = await service.uploadImage(tindakanImage!);
      } else {
        tindakanUrl = tindakanImageUrlLama;
      }

      final data = {
        "area": widget.area,
        "tanggal": tanggal?.toIso8601String(),
        "lokasi": lokasi,
        "kategori": kategori,
        "klasifikasi": klasifikasi,
        "temuan_image": temuanUrl,
        "kategori_level": kategoriLevel,
        "kategori_temuan": kategoriTemuan,
        "frekuensi_temuan": frekuensi,
        "penjelasan_temuan": penjelasanController.text,
        "tindakan_image": tindakanUrl,
        "tanggal_perbaikan": tanggalPerbaikan?.toIso8601String(),
        "pic": pic,
        "status": status,
        "keterangan": keteranganController.text,
        "rekomendasi": rekomendasiController.text
      };

      if (widget.inspectionId == null) {
        await service.addInspection(data);
      } else {
        await service.updateInspection(widget.inspectionId!, data);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Inspection berhasil disimpan")),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  Future pickTanggal() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: tanggal ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        tanggal = picked;
      });
    }
  }

  /// 🔥 TAMBAHAN PICKER TANGGAL PERBAIKAN
  Future pickTanggalPerbaikan() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: tanggalPerbaikan ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        tanggalPerbaikan = picked;
      });
    }
  }

  Future<void> save() async {
    await _saveInspection();
  }

  InputDecoration _inputStyle() {
    return InputDecoration(
      filled: true,
      fillColor: Colors.grey.shade100,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    );
  }

  Widget _section({required String title, required Widget child}) {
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.inspectionId == null
            ? "Tambah Inspeksi"
            : "Edit Inspeksi"),
      ),
      backgroundColor: Colors.grey.shade100,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _section(
              title: "Tanggal",
              child: ElevatedButton(
                onPressed: pickTanggal,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
                child: Text(
                  tanggal == null
                      ? "Pilih tanggal"
                      : DateFormat("dd/MM/yyyy").format(tanggal!),
                ),
              ),
            ),

            _section(
              title: "Lokasi",
              child: DropdownButtonFormField<String>(
                value: lokasi,
                decoration: _inputStyle(),
                items: const [
                  DropdownMenuItem(value: "Produksi LOB", child: Text("Produksi LOB")),
                  DropdownMenuItem(value: "PRODUKSI BIOPES", child: Text("PRODUKSI BIOPES")),
                  DropdownMenuItem(value: "LAB QC LOB", child: Text("LAB QC LOB")),
                  DropdownMenuItem(value: "LAB QC BIOPES", child: Text("LAB QC BIOPES")),
                  DropdownMenuItem(value: "LAB R&D", child: Text("LAB R&D")),
                  DropdownMenuItem(value: "WAREHOUSE", child: Text("WAREHOUSE")),
                  DropdownMenuItem(value: "WORKSHOP", child: Text("WORKSHOP")),
                  DropdownMenuItem(value: "OFFICE", child: Text("OFFICE")),
                ],
                onChanged: (value) => setState(() => lokasi = value!),
              ),
            ),

            _section(
              title: "Kategori",
              child: DropdownButtonFormField<String>(
                value: kategori,
                decoration: _inputStyle(),
                items: const [
                  DropdownMenuItem(value: "APD", child: Text("APD")),
                  DropdownMenuItem(value: "Bahan Kimia", child: Text("Bahan Kimia")),
                  DropdownMenuItem(value: "Barang", child: Text("Barang")),
                  DropdownMenuItem(value: "Identitas", child: Text("Identitas")),
                  DropdownMenuItem(value: "Kabel", child: Text("Kabel")),
                  DropdownMenuItem(value: "Kotor", child: Text("Kotor")),
                  DropdownMenuItem(value: "Peralatan", child: Text("Peralatan")),
                  DropdownMenuItem(value: "Pest Control", child: Text("Pest Control")),
                  DropdownMenuItem(value: "Sampah", child: Text("Sampah")),
                ],
                onChanged: (value) => setState(() => kategori = value!),
              ),
            ),

            _section(
              title: "Klasifikasi",
              child: DropdownButtonFormField<String>(
                value: klasifikasi,
                decoration: _inputStyle(),
                items: const [
                  DropdownMenuItem(value: "APD", child: Text("APD")),
                  DropdownMenuItem(value: "Selokan Kotor", child: Text("Selokan Kotor")),
                  DropdownMenuItem(value: "Mesin Peralatan", child: Text("Mesin Peralatan")),
                  DropdownMenuItem(value: "Safety Sign", child: Text("Safety Sign")),
                  DropdownMenuItem(value: "Rawat", child: Text("Rawat")),
                  DropdownMenuItem(value: "Kelistrikan", child: Text("Kelistrikan")),
                  DropdownMenuItem(value: "Mesin dan Alat", child: Text("Mesin dan Alat")),
                  DropdownMenuItem(value: "Ringkas", child: Text("Ringkas")),
                  DropdownMenuItem(value: "Rapi", child: Text("Rapi")),
                  DropdownMenuItem(value: "Sarang Laba-Laba", child: Text("Sarang Laba-Laba")),
                  DropdownMenuItem(value: "Resik", child: Text("Resik")),
                ],
                onChanged: (value) => setState(() => klasifikasi = value!),
              ),
            ),

            _section(
              title: "Foto Temuan",
              child: ImagePickerWidget(
                onImageSelected: (file) => setState(() => temuanImage = file),
              ),
            ),

            _section(
              title: "Frekuensi Temuan",
              child: NumberStepper(
                value: frekuensi,
                onChanged: (val) => setState(() => frekuensi = val),
              ),
            ),

            _section(
              title: "Penjelasan Temuan",
              child: TextFormField(
                controller: penjelasanController,
                maxLines: 3,
                decoration: _inputStyle(),
              ),
            ),

            _section(
              title: "Tindakan Perbaikan",
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ImagePickerWidget(
                    onImageSelected: (file) => setState(() => tindakanImage = file),
                  ),
                  
                  /// 🔥 TAMBAHAN UI TANGGAL PERBAIKAN
                  const SizedBox(height: 20),
                  const Text("Tanggal Perbaikan", 
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: pickTanggalPerbaikan,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blueGrey,
                        foregroundColor: Colors.white,
                      ),
                      child: Text(
                        tanggalPerbaikan == null
                            ? "Pilih tanggal perbaikan"
                            : DateFormat("dd/MM/yyyy").format(tanggalPerbaikan!),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            _section(
              title: "PIC",
              child: DropdownButtonFormField<String>(
                value: pic,
                decoration: _inputStyle(),
                items: const [
                  DropdownMenuItem(value: "Produksi LOB", child: Text("Produksi LOB")),
                  DropdownMenuItem(value: "Produksi Biopes", child: Text("Produksi Biopes")),
                  DropdownMenuItem(value: "Maintenance", child: Text("Maintenance")),
                  DropdownMenuItem(value: "RnD", child: Text("RnD")),
                  DropdownMenuItem(value: "QC", child: Text("QC")),
                  DropdownMenuItem(value: "Warehouse", child: Text("Warehouse")),
                ],
                onChanged: (value) => setState(() => pic = value!),
              ),
            ),

            _section(
              title: "Status",
              child: DropdownButtonFormField<String>(
                value: status,
                decoration: _inputStyle(),
                items: const [
                  DropdownMenuItem(value: "In progress", child: Text("In progress")),
                  DropdownMenuItem(value: "Close", child: Text("Close")),
                ],
                onChanged: (value) => setState(() => status = value!),
              ),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: save,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 55),
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text(
                "SIMPAN",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}