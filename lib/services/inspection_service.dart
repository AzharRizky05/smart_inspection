import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/inspection_model.dart';

class InspectionService {
  final supabase = Supabase.instance.client;

  User? get currentUser => supabase.auth.currentUser;

  bool isMyInspection(Inspection inspection) {
    return inspection.createdBy == currentUser?.id &&
        !inspection.isApproved;
  }

  /// PIC boleh edit hanya jika dia pembuat inspeksi
  bool canEditInspection(Inspection inspection) {
    return inspection.createdBy == currentUser?.id;
  }

  /// PIC boleh approve jika:
  /// - dia PIC yang ditugaskan
  /// - status sudah Close
  /// - belum approve
  bool canApproveInspection(Inspection inspection) {
    return inspection.picId == currentUser?.id &&
        inspection.displayStatus == "CLOSED" &&
        !inspection.isApproved;
  }

  /// =====================================
  /// AREA -> AREA_ID
  /// =====================================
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

  /// =====================================
  /// GET INSPECTION BERDASARKAN AREA
  /// =====================================
  Future<List<Inspection>> getInspections(String area) async {
    final areaId = getAreaId(area);

    final response = await supabase
        .from('inspections')
        .select()
        .eq('area_id', areaId)
        .order('created_at', ascending: false);

    return (response as List)
        .map((e) => Inspection.fromJson(e))
        .toList();
  }

  /// =====================================
  /// GET INSPECTION BERDASARKAN AREA + LOKASI
  /// =====================================
  Future<List<Inspection>> getInspectionsByLocation(
    String area,
    String lokasi,
  ) async {
    final areaId = getAreaId(area);

    final response = await supabase
        .from('inspections')
        .select()
        .eq('area_id', areaId)
        .eq('lokasi', lokasi)
        .order('created_at', ascending: false);

    return (response as List)
        .map((e) => Inspection.fromJson(e))
        .toList();
  }

  /// =====================================
  /// INSERT
  /// =====================================
  Future<void> addInspection(Map<String, dynamic> data) async {
    try {
      await supabase
          .from('inspections')
          .insert(data);
    } catch (e) {
      throw Exception("Gagal menyimpan inspeksi : $e");
    }
  }

  /// =====================================
  /// UPDATE
  /// =====================================
  Future<void> updateInspection(
    String id,
    Map<String, dynamic> data,
  ) async {
    try {
      await supabase
          .from('inspections')
          .update(data)
          .eq('id', id);
    } catch (e) {
      throw Exception("Gagal update inspeksi : $e");
    }
  }

  /// =====================================
  /// DELETE
  /// =====================================
  Future<void> deleteInspection(String id) async {
    try {
      await supabase
          .from('inspections')
          .delete()
          .eq('id', id);
    } catch (e) {
      throw Exception("Gagal hapus inspeksi : $e");
    }
  }

  /// =====================================
  /// GET ALL
  /// =====================================
  Future<List<Inspection>> getAllInspections() async {
    try {
      final response = await supabase
          .from('inspections')
          .select()
          .order('created_at', ascending: false);

      return (response as List)
          .map((e) => Inspection.fromJson(e))
          .toList();
    } catch (e) {
      throw Exception("Gagal mengambil data : $e");
    }
  }

  /// =====================================
  /// UPLOAD FOTO
  /// =====================================
  Future<String> uploadImage(File file) async {
    try {
      final fileName =
          "${DateTime.now().millisecondsSinceEpoch}.jpg";

      final path = "temuan/$fileName";

      await supabase.storage
          .from('inspection-images')
          .upload(path, file);

      return supabase.storage
          .from('inspection-images')
          .getPublicUrl(path);
    } catch (e) {
      throw Exception("Upload gagal : $e");
    }
  }

  /// =====================================
  /// SAVE PHOTO LOG
  /// =====================================
  Future<void> savePhoto(
    String inspectionId,
    String imageUrl,
    String type,
  ) async {
    try {
      await supabase
          .from('inspection_photos')
          .insert({
        "inspection_id": inspectionId,
        "image_url": imageUrl,
        "type": type,
      });
    } catch (e) {
      throw Exception("Gagal simpan foto : $e");
    }
  }

  /// =====================================
  /// STATISTIK LEVEL
  /// =====================================
  Future<Map<String, int>> getLevelStats(
    String area,
  ) async {

    final areaId = getAreaId(area);

    try {
      final response = await supabase
          .from('inspections')
          .select('kategori_level')
          .eq('area_id', areaId);

      int aktif = 0;
      int efektif = 0;
      int preventif = 0;

      for (final item in response) {
        switch (item['kategori_level']) {
          case "Aktif":
            aktif++;
            break;

          case "Efektif":
            efektif++;
            break;

          case "Preventif":
            preventif++;
            break;
        }
      }

      return {
        "Aktif": aktif,
        "Efektif": efektif,
        "Preventif": preventif,
      };
    } catch (e) {
      throw Exception("Gagal statistik level : $e");
    }
  }

  /// =====================================
  /// STATISTIK STATUS
  /// =====================================
  Future<Map<String, int>> getStatusStats(
    String area,
  ) async {

    final areaId = getAreaId(area);

    try {

      final response = await supabase
          .from('inspections')
          .select('status, tanggal')
          .eq('area_id', areaId);

      int open = 0;
      int progress = 0;
      int closed = 0;
      int waiting = 0;
      int approved = 0;
      int overdue = 0;

      for (final item in response) {

        final status =
            (item['status'] ?? '')
                .toString()
                .toUpperCase();

        switch (status) {

          case "OPEN":
            open++;
            break;

          case "IN_PROGRESS":
            progress++;
            break;

          case "CLOSED":
            closed++;
            break;

          case "WAITING":
            waiting++;
            break;

          case "APPROVED":
            approved++;
            break;
        }

        if (item['tanggal'] != null &&
            status != "APPROVED") {

          final tanggal =
              DateTime.parse(item['tanggal']);

          final deadline =
              tanggal.add(
            const Duration(days: 7),
          );

          if (DateTime.now().isAfter(deadline)) {
            overdue++;
          }
        }
      }

      return {
        "Open": open,
        "In Progress": progress,
        "Closed": closed,
        "Waiting": waiting,
        "Approved": approved,
        "Overdue": overdue,
      };

    } catch (e) {
      throw Exception(
        "Gagal statistik status : $e",
      );
    }
  }

  /// =====================================
  /// GET INSPEKSI PIC LOGIN
  /// =====================================
  Future<List<Inspection>> getPicInspections() async {
    try {
      final userId = currentUser!.id;

      final response = await supabase
          .from('inspections')
          .select()
          .eq('pic_id', userId)
          .order('created_at', ascending: false);

      return (response as List)
          .map((e) => Inspection.fromJson(e))
          .toList();
    } catch (e) {
      throw Exception("Gagal mengambil inspeksi PIC : $e");
    }
  }

  Future<List<Inspection>> getMyPicTasks() async {
    final userId = currentUser!.id;

    final response = await supabase
        .from('inspections')
        .select()
        .eq('pic_id', userId)
        .neq('status', 'APPROVED')
        .neq('status', 'REJECTED')
        .order('created_at', ascending: false);

    return (response as List)
        .map((e) => Inspection.fromJson(e))
        .toList();
  }

  Future<List<Inspection>> getMyPicHistory() async {
    final userId = currentUser!.id;

    final response = await supabase
        .from('inspections')
        .select()
        .eq('pic_id', userId)
        .or('status.eq.APPROVED,status.eq.REJECTED')
        .order('created_at', ascending: false);

    return (response as List)
        .map((e) => Inspection.fromJson(e))
        .toList();
  }
  
  /// =====================================
  /// LEADER - LIHAT SEMUA
  /// =====================================
  Future<List<Inspection>> getLeaderInspections() async {
    try {
      final response = await supabase
          .from('inspections')
          .select()
          .order('created_at', ascending: false);

      return (response as List)
          .map((e) => Inspection.fromJson(e))
          .toList();
    } catch (e) {
      throw Exception("Gagal mengambil data leader : $e");
    }
  }

  /// =====================================
  /// APPROVE INSPEKSI
  /// =====================================
  Future<void> approveInspection(String id) async {
    await supabase
        .from('inspections')
        .update({
          "status": "APPROVED",
          "is_approved": true,
        })
        .eq('id', id);
  }

  Future<void> rejectInspection(String id) async {
    await supabase
        .from('inspections')
        .update({
          "status": "REJECTED",
          "is_approved": false,
        })
        .eq('id', id);
  }

  Future<List<Inspection>> getWaitingApproval() async {
    try {
      final userId = currentUser!.id;

      final response = await supabase
          .from('inspections')
          .select()
          .eq('pic_id', userId)
          .eq('status', 'CLOSED')
          .eq('is_approved', false)
          .order('created_at', ascending: false);

      return (response as List)
          .map((e) => Inspection.fromJson(e))
          .toList();
    } catch (e) {
      throw Exception(
        "Gagal mengambil data approval : $e",
      );
    }
  }

  Future<List<Inspection>> getPendingInspections() async {
    try {
      final userId = currentUser!.id;

      final response = await supabase
          .from('inspections')
          .select()
          .eq('pic_id', userId)
          .neq('status', 'CLOSED')
          .order('created_at', ascending: false);

      return (response as List)
          .map((e) => Inspection.fromJson(e))
          .toList();
    } catch (e) {
      throw Exception(
        "Gagal mengambil tugas pending : $e",
      );
    }
  }

  Future<List<Inspection>> getMyCreatedInspections() async {
    try {
      final userId = currentUser!.id;

      final response = await supabase
          .from('inspections')
          .select()
          .eq('created_by', userId)
          .order('created_at', ascending: false);

      return (response as List)
          .map((e) => Inspection.fromJson(e))
          .toList();
    } catch (e) {
      throw Exception(
        "Gagal mengambil inspeksi saya : $e",
      );
    }
  }

  Future<void> closeInspection(String id) async {
    await supabase
        .from('inspections')
        .update({
          "status": "CLOSED",
        })
        .eq('id', id);
  }

  Future<void> startInspection(String id) async {
    try {
      await supabase
          .from('inspections')
          .update({
            "status": "IN_PROGRESS",
          })
          .eq('id', id);
    } catch (e) {
      throw Exception(
        "Gagal mengubah status IN_PROGRESS : $e",
      );
    }
  }
  
  Future<void> updatePicAction(
    String id, {
    String? tindakanImage,
    DateTime? tanggalPerbaikan,
    String? penjelasanPerbaikan,
  }) async {
    await supabase
        .from('inspections')
        .update({
          "tindakan_image": tindakanImage,
          "tanggal_perbaikan":
              tanggalPerbaikan?.toIso8601String(),
          "penjelasan_perbaikan":
              penjelasanPerbaikan,
        })
        .eq('id', id);
  }

  Future<List<Map<String, dynamic>>> getPicUsers() async {
    final response = await supabase
        .from('profiles')
        .select()
        .eq('role', 'PIC')
        .order('full_name');

    return List<Map<String, dynamic>>.from(response);
  }

  /// =====================================
  /// DASHBOARD PROCESS
  /// =====================================
  Future<List<Inspection>> getProcessArea() async {
    return getInspections("process");
  }

  /// =====================================
  /// DASHBOARD LAB
  /// =====================================
  Future<List<Inspection>> getLaboratorium() async {
    return getInspections("laboratorium");
  }

  /// =====================================
  /// DASHBOARD K3
  /// =====================================
  Future<List<Inspection>> getK3() async {
    return getInspections("k3");
  }

  Future<List<Inspection>> getPicAreaInspections(
    String area,
  ) async {

    final userId = currentUser!.id;

    final areaId = getAreaId(area);

    final response = await supabase
        .from('inspections')
        .select()
        .eq('pic_id', userId)
        .eq('area_id', areaId)
        .order('created_at',
            ascending: false);

    return (response as List)
        .map((e) => Inspection.fromJson(e))
        .toList();
  }
}