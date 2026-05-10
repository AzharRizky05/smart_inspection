import 'dart:io';
import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/inspection_model.dart';

class ExcelService {

  /// 🔥 GET DIRECTORY DOWNLOAD (FIX)
  static Future<Directory> _getDownloadDirectory() async {
    if (Platform.isAndroid) {
      await Permission.storage.request();
      return Directory('/storage/emulated/0/Download');
    } else {
      return await getApplicationDocumentsDirectory();
    }
  }

  static Future<String> exportToExcel(List<Inspection> data) async {
    final excel = Excel.createExcel();
    final sheet = excel['Sheet1'];

    /// HEADER
    sheet.appendRow([
      'Tanggal',
      'Area',
      'Lokasi',
      'Kategori',
      'Klasifikasi',
      'Level',
      'Temuan',
      'PIC',
      'Status',
      'Tanggal Perbaikan'
    ]);

    /// DATA
    for (var item in data) {
      sheet.appendRow([
        item.tanggal != null
            ? "${item.tanggal!.day}/${item.tanggal!.month}/${item.tanggal!.year}"
            : "-",
        item.area,
        item.lokasi ?? "-",
        item.kategori ?? "-",
        item.klasifikasi ?? "-",
        item.kategoriLevel ?? "-",
        item.penjelasanTemuan ?? "-",
        item.pic ?? "-",
        item.status ?? "-",
        item.tanggalPerbaikan != null
            ? "${item.tanggalPerbaikan!.day}/${item.tanggalPerbaikan!.month}/${item.tanggalPerbaikan!.year}"
            : "-",
      ]);
    }

    /// AUTO WIDTH
    for (int col = 0; col < 10; col++) {
      sheet.setColWidth(col, 25);
    }

    /// 🔥 SIMPAN KE DOWNLOAD (FIX UTAMA)
    final dir = await _getDownloadDirectory();
    final filePath =
        "${dir.path}/inspection_${DateTime.now().millisecondsSinceEpoch}.xlsx";

    final file = File(filePath)
      ..createSync(recursive: true)
      ..writeAsBytesSync(excel.encode()!);

    return filePath;
  }
}