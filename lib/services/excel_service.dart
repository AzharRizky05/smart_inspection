import 'dart:io';
import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/inspection_model.dart';

class ExcelService {

  /// DIRECTORY DOWNLOAD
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

    /// ================= HEADER =================
    sheet.appendRow([
      'No',
      'Penjelasan Temuan',
      'Lokasi',
      'PIC',
      'Bulan',
      'Tanggal Inspeksi',
      'Target Selesai',
      'Status',
      'Klasifikasi',
      'Kategori',
    ]);

    /// STYLE HEADER
    for (int col = 0; col < 10; col++) {

      final cell = sheet
          .cell(CellIndex.indexByColumnRow(columnIndex: col, rowIndex: 0));

      cell.cellStyle = CellStyle(
        bold: true,
        fontColorHex: "#FFFFFF",
        backgroundColorHex: "#1F4E78",
        horizontalAlign: HorizontalAlign.Center,
        verticalAlign: VerticalAlign.Center,
      );
    }

    /// ================= DATA =================
    for (int i = 0; i < data.length; i++) {

      final item = data[i];

      String bulan = "-";

      if (item.tanggal != null) {

        const namaBulan = [
          '',
          'January',
          'February',
          'March',
          'April',
          'May',
          'June',
          'July',
          'August',
          'September',
          'October',
          'November',
          'December'
        ];

        bulan = namaBulan[item.tanggal!.month];
      }

      sheet.appendRow([

        /// NO
        i + 1,

        /// PENJELASAN TEMUAN
        item.penjelasanTemuan ?? "-",

        /// LOKASI
        item.lokasi ?? "-",

        /// PIC
        item.pic ?? "-",

        /// BULAN
        bulan,

        /// TANGGAL INSPEKSI
        item.tanggal != null
            ? "${item.tanggal!.day}-${item.tanggal!.month}-${item.tanggal!.year}"
            : "-",

        /// TARGET SELESAI (7 HARI SETELAH INSPEKSI)
        item.tanggal != null
            ? "${item.tanggal!.add(const Duration(days: 7)).day}"
              "-${item.tanggal!.add(const Duration(days: 7)).month}"
              "-${item.tanggal!.add(const Duration(days: 7)).year}"
            : "-",

        /// STATUS
        item.status ?? "-",

        /// KLASIFIKASI
        item.klasifikasi ?? "-",

        /// KATEGORI
        item.kategori ?? "-",
      ]);
    }

    /// ================= AUTO WIDTH =================
    sheet.setColWidth(0, 8);
    sheet.setColWidth(1, 45);
    sheet.setColWidth(2, 20);
    sheet.setColWidth(3, 18);
    sheet.setColWidth(4, 15);
    sheet.setColWidth(5, 20);
    sheet.setColWidth(6, 20);
    sheet.setColWidth(7, 18);
    sheet.setColWidth(8, 18);
    sheet.setColWidth(9, 18);

    /// ================= SIMPAN FILE =================
    final dir = await _getDownloadDirectory();

    final filePath =
        "${dir.path}/inspection_${DateTime.now().millisecondsSinceEpoch}.xlsx";

    final file = File(filePath)
      ..createSync(recursive: true)
      ..writeAsBytesSync(excel.encode()!);

    return filePath;
  }
}