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
  final String? keterangan;
  final String? penjelasanTemuan;
  final String? rekomendasi;

  final String? tindakanImage;
  final DateTime? tanggalPerbaikan;

  final String? pic;
  final String? penjelasanPerbaikan;
  final String? status;

  final String? picId;
  final String? createdBy;

  final bool isApproved;

  final String? approvalStatus;

  String get displayStatus {

    if (status == "APPROVED") {
      return "APPROVED";
    }

    if (status == "REJECTED") {
      return "REJECTED";
    }

    if (status == "CLOSED" && !isApproved) {
      return "WAITING APPROVAL";
    }

    if (status == "OPEN") {
      return "OPEN";
    }

    if (status == "IN_PROGRESS") {
      return "IN PROGRESS";
    }

    if (status == "CLOSED") {
      return "CLOSED";
    }

    return status ?? "-";
  }

  bool get isOverdue {
    if (tanggal == null) return false;

    final deadline =
        tanggal!.add(const Duration(days: 7));

    return DateTime.now().isAfter(deadline);
  }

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
    this.keterangan,
    this.penjelasanTemuan,
    this.rekomendasi,
    this.tindakanImage,
    this.tanggalPerbaikan,
    this.pic,
    this.penjelasanPerbaikan,
    this.status,

    this.picId,
    this.createdBy,

    this.isApproved = false,

    this.approvalStatus,

    this.targetHari,
    this.targetSelesai,
  });

  factory Inspection.fromJson(Map<String, dynamic> json) {
    return Inspection(
      id: json['id'],
      area: json['area_id']?.toString() ?? '',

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
      keterangan: json['keterangan'],
      penjelasanTemuan: json['penjelasan_temuan'],
      rekomendasi: json['rekomendasi'],

      tindakanImage: json['tindakan_image'],

      tanggalPerbaikan: json['tanggal_perbaikan'] != null
          ? DateTime.parse(json['tanggal_perbaikan'])
          : null,

      pic: json['pic'],
      penjelasanPerbaikan:
        json['penjelasan_perbaikan'],
      status: json['status'],

      picId: json['pic_id'],
      createdBy: json['created_by'],

      isApproved: json['is_approved'] ?? false,

      approvalStatus: json['approval_status'],

      targetHari: json['target_hari'],
      targetSelesai: json['target_selesai'] != null
          ? DateTime.parse(json['target_selesai'])
          : null,
    );
  }
}