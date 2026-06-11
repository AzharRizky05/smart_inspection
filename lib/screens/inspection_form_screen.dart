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
  String status = "OPEN";

  String? selectedPicName;
  String? selectedPicId;

  List<Map<String, dynamic>> picUsers = [];

  int frekuensi = 1;

  File? temuanImage;
  File? tindakanImage;

  int getAreaId(String area) {
    switch (area.toLowerCase()) {
      case "process":
        return 1;

      case "laboratorium":
        return 3;

      case "k3":
        return 8;

      default:
        return 1;
    }
  }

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

      selectedPicId = data['pic_id'];

      selectedPicName = data['pic'];

      status = data['status'] ?? status;

      penjelasanController.text =
          data['penjelasan_temuan'] ?? "";

      frekuensi = data['frekuensi_temuan'] ?? 1;

      tanggalPerbaikan = data['tanggal_perbaikan'] != null
          ? DateTime.parse(data['tanggal_perbaikan'])
          : null;

      temuanImageUrlLama = data['temuan_image'];
      tindakanImageUrlLama = data['tindakan_image'];
    });
  }

  /// LOAD SEMUA PIC DARI DATABASE
  Future<void> loadPics() async {
    final data = await service.supabase
        .from('profiles')
        .select()
        .eq('role', 'PIC');

    print("PIC USERS = ${data.length}");
    print(data);

    setState(() {
      picUsers = List<Map<String, dynamic>>.from(data);
    });
  }

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    await loadPics();

    if (widget.inspectionId != null) {
      await loadData();
    }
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
        "area_id": getAreaId(widget.area), //bagian getAreaId error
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

        "pic": selectedPicName,
        "pic_id": selectedPicId,

        "created_by":
            service.supabase.auth.currentUser?.id,

        "status": status,
        "keterangan": keteranganController.text,
        "rekomendasi": rekomendasiController.text,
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
              child: InkWell(
                onTap: pickTanggal,
                borderRadius: BorderRadius.circular(12), // Efek klik melengkung
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.05), // Background hijau sangat muda
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.green.withOpacity(0.4), // Border hijau soft
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        tanggal == null
                            ? "Pilih tanggal"
                            : DateFormat("dd MMMM yyyy", "id_ID").format(tanggal!), // Format lebih humanis
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: tanggal == null ? FontWeight.normal : FontWeight.w600,
                          color: tanggal == null ? Colors.grey[600] : Colors.green[800],
                        ),
                      ),
                      Icon(
                        Icons.calendar_today_rounded,
                        color: Colors.green[700],
                        size: 20,
                      ),
                    ],
                  ),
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
                  const Text(
                    "Tanggal Perbaikan",
                    style: TextStyle(
                      fontWeight: FontWeight.w600, // Sedikit lebih lembut dari bold biasa
                      fontSize: 14,
                      color: Colors.blueGrey, // Warna label diselaraskan dengan tema
                    ),
                  ),
                  const SizedBox(height: 8),
                  InkWell(
                    onTap: pickTanggalPerbaikan,
                    borderRadius: BorderRadius.circular(12), // Efek riak air saat diklik tetap rapi
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        color: Colors.blueGrey.withOpacity(0.06), // Background soft blueGrey
                        borderRadius: BorderRadius.circular(12),  // Sudut melengkung modern
                        border: Border.all(
                          color: Colors.blueGrey.withOpacity(0.3), // Border tipis transparan
                          width: 1.5,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            tanggalPerbaikan == null
                                ? "Pilih tanggal perbaikan"
                                : DateFormat("dd/MM/yyyy").format(tanggalPerbaikan!),
                            style: TextStyle(
                              fontSize: 15,
                              // Jika belum pilih tanggal, teks agak pudar (hint). Jika sudah, teks lebih tegas.
                              color: tanggalPerbaikan == null ? Colors.black54 : Colors.blueGrey[900],
                              fontWeight: tanggalPerbaikan == null ? FontWeight.normal : FontWeight.w500,
                            ),
                          ),
                          Icon(
                            Icons.calendar_today_rounded, // Ikon kalender modern dengan sudut membulat
                            color: Colors.blueGrey[700],
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            _section(
              title: "PIC",
              child: DropdownButtonFormField<String>(
                isExpanded: true,

                value: picUsers.any(
                  (e) => e['id'] == selectedPicId,
                )
                    ? selectedPicId
                    : null,

                decoration: _inputStyle(),

                hint: const Text("Pilih PIC"),

                items: picUsers.map((item) {
                  return DropdownMenuItem<String>(
                    value: item['id'].toString(),
                    child: Text(
                      item['full_name'] ?? '-',
                    ),
                  );
                }).toList(),

                onChanged: (value) {
                  if (value == null) return;

                  final selectedUser = picUsers.firstWhere(
                    (e) => e['id'].toString() == value,
                  );

                  setState(() {
                    selectedPicId = value;
                    selectedPicName = selectedUser['full_name'];
                  });
                },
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