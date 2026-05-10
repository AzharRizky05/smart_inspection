class Inspection {
  final String id;
  final String area;
  final DateTime? tanggal;

  final String? lokasi;
  final String? kategori;
  final String? klasifikasi;

  final String? temuanImage;

  final String? kategoriLevel;
  final String? kategoriTemuan;

  final int? frekuensiTemuan;
  final String? penjelasanTemuan;

  final String? tindakanImage;
  final DateTime? tanggalPerbaikan;

  final String? pic;
  final String? status;

  /// ✅ TAMBAHAN (TARGET)
  final int? targetHari;
  final DateTime? targetSelesai;

  Inspection({
    required this.id,
    required this.area,
    this.tanggal,
    this.lokasi,
    this.kategori,
    this.klasifikasi,
    this.temuanImage,
    this.kategoriLevel,
    this.kategoriTemuan,
    this.frekuensiTemuan,
    this.penjelasanTemuan,
    this.tindakanImage,
    this.tanggalPerbaikan,
    this.pic,
    this.status,

    /// ✅ TAMBAHAN
    this.targetHari,
    this.targetSelesai,
  });

  factory Inspection.fromJson(Map<String, dynamic> json) {
    return Inspection(
      id: json['id'],
      area: json['area'],

      tanggal: json['tanggal'] != null
          ? DateTime.parse(json['tanggal'])
          : null,

      lokasi: json['lokasi'],
      kategori: json['kategori'],
      klasifikasi: json['klasifikasi'],

      temuanImage: json['temuan_image'],

      kategoriLevel: json['kategori_level'],
      kategoriTemuan: json['kategori_temuan'],

      frekuensiTemuan: json['frekuensi_temuan'],
      penjelasanTemuan: json['penjelasan_temuan'],

      tindakanImage: json['tindakan_image'],

      tanggalPerbaikan: json['tanggal_perbaikan'] != null
          ? DateTime.parse(json['tanggal_perbaikan'])
          : null,

      pic: json['pic'],
      status: json['status'],

      /// ✅ AMBIL DARI DATABASE (JIKA ADA)
      targetHari: json['target_hari'],
      targetSelesai: json['target_selesai'] != null
          ? DateTime.parse(json['target_selesai'])
          : null,
    );
  }
}