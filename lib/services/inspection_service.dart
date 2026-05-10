import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/inspection_model.dart';

class InspectionService {
  final supabase = Supabase.instance.client;

  // 1. Get data berdasarkan area
  Future<List<Inspection>> getInspections(String area) async {
    final response = await supabase
        .from('inspections')
        .select()
        .eq('area', area)
        .order('created_at', ascending: false);

    return (response as List)
        .map((e) => Inspection.fromJson(e))
        .toList();
  }

  // 2. Insert data
  Future<void> addInspection(Map<String, dynamic> data) async {
    try {
      await supabase
          .from('inspections')
          .insert(data);
    } catch (e) {
      throw Exception('Gagal menyimpan data inspeksi: $e');
    }
  }

  // 3. Update data
  Future<void> updateInspection(String id, Map<String, dynamic> data) async {
    try {
      await supabase
          .from('inspections')
          .update(data)
          .eq('id', id);
    } catch (e) {
      throw Exception('Gagal update inspeksi: $e');
    }
  }

  // 4. DELETE data
  Future<void> deleteInspection(String id) async {
    try {
      await supabase
          .from('inspections')
          .delete()
          .eq('id', id);
    } catch (e) {
      throw Exception('Gagal menghapus data inspeksi: $e');
    }
  }

  // 5. Upload image ke Supabase Storage
  Future<String> uploadImage(File file) async {
    try {
      final fileName = "${DateTime.now().millisecondsSinceEpoch}.jpg";
      final path = "temuan/$fileName";

      await supabase.storage
          .from('inspection-images')
          .upload(path, file);

      final imageUrl = supabase.storage
          .from('inspection-images')
          .getPublicUrl(path);

      return imageUrl;
    } catch (e) {
      throw Exception('Upload gambar gagal: $e');
    }
  }

  // 6. Simpan log foto (opsional)
  Future<void> savePhoto(
    String inspectionId,
    String imageUrl,
    String type,
  ) async {
    try {
      await supabase.from('inspection_photos').insert({
        "inspection_id": inspectionId,
        "image_url": imageUrl,
        "type": type
      });
    } catch (e) {
      throw Exception('Gagal simpan log foto: $e');
    }
  }

  // 7. Statistik level (TIDAK DIUBAH)
  Future<Map<String, int>> getLevelStats(String area) async {
    try {
      final response = await supabase
          .from('inspections')
          .select('kategori_level')
          .eq('area', area);

      int aktif = 0;
      int efektif = 0;
      int preventif = 0;

      for (var item in response) {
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
        "Preventif": preventif
      };
    } catch (e) {
      throw Exception('Gagal ambil statistik: $e');
    }
  }

  // 8. Statistik berdasarkan STATUS
  Future<Map<String, int>> getStatusStats(String area) async {
    try {
      final response = await supabase
          .from('inspections')
          .select('status')
          .eq('area', area);

      int inProgress = 0;
      int close = 0;

      for (var item in response) {
        switch ((item['status'] ?? "").toString().toLowerCase()) {
          case "in progress":
            inProgress++;
            break;
          case "close":
            close++;
            break;
        }
      }

      return {
        "In Progress": inProgress,
        "Close": close,
      };
    } catch (e) {
      throw Exception('Gagal ambil statistik status: $e');
    }
  }

  // ✅ 9. GET SEMUA DATA (TAMBAHAN UNTUK DASHBOARD)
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
      throw Exception('Gagal mengambil semua data inspeksi: $e');
    }
  }
}