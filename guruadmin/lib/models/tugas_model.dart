import 'package:cloud_firestore/cloud_firestore.dart';

class TugasModel {
  final String id;
  final String kelasId;
  final String mataPelajaran;
  final String guruId;
  final String guruNama;
  final String judul;
  final String deskripsi;
  final DateTime tanggalDibuat;
  final DateTime deadline;
  final List<String>? lampiran; // URLs to files
  final double? nilaiMaksimal;
  final DateTime createdAt;
  final DateTime? updatedAt;

  TugasModel({
    required this.id,
    required this.kelasId,
    required this.mataPelajaran,
    required this.guruId,
    required this.guruNama,
    required this.judul,
    required this.deskripsi,
    required this.tanggalDibuat,
    required this.deadline,
    this.lampiran,
    this.nilaiMaksimal,
    required this.createdAt,
    this.updatedAt,
  });

  factory TugasModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return TugasModel(
      id: doc.id,
      kelasId: data['kelasId'] ?? '',
      mataPelajaran: data['mataPelajaran'] ?? '',
      guruId: data['guruId'] ?? '',
      guruNama: data['guruNama'] ?? '',
      judul: data['judul'] ?? '',
      deskripsi: data['deskripsi'] ?? '',
      tanggalDibuat: (data['tanggalDibuat'] as Timestamp).toDate(),
      deadline: (data['deadline'] as Timestamp).toDate(),
      lampiran: data['lampiran'] != null
          ? List<String>.from(data['lampiran'])
          : null,
      nilaiMaksimal: data['nilaiMaksimal'] != null
          ? (data['nilaiMaksimal'] as num).toDouble()
          : null,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: data['updatedAt'] != null
          ? (data['updatedAt'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'kelasId': kelasId,
      'mataPelajaran': mataPelajaran,
      'guruId': guruId,
      'guruNama': guruNama,
      'judul': judul,
      'deskripsi': deskripsi,
      'tanggalDibuat': Timestamp.fromDate(tanggalDibuat),
      'deadline': Timestamp.fromDate(deadline),
      'lampiran': lampiran,
      'nilaiMaksimal': nilaiMaksimal,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
    };
  }

  bool get isOverdue => DateTime.now().isAfter(deadline);
}

class PengumpulanTugasModel {
  final String id;
  final String tugasId;
  final String siswaId;
  final String siswaNama;
  final DateTime tanggalKumpul;
  final List<String>? fileUrls;
  final String? linkUrl;
  final String? catatan;
  final double? nilai;
  final String? komentarGuru;
  final DateTime createdAt;
  final DateTime? updatedAt;

  PengumpulanTugasModel({
    required this.id,
    required this.tugasId,
    required this.siswaId,
    required this.siswaNama,
    required this.tanggalKumpul,
    this.fileUrls,
    this.linkUrl,
    this.catatan,
    this.nilai,
    this.komentarGuru,
    required this.createdAt,
    this.updatedAt,
  });

  factory PengumpulanTugasModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return PengumpulanTugasModel(
      id: doc.id,
      tugasId: data['tugasId'] ?? '',
      siswaId: data['siswaId'] ?? '',
      siswaNama: data['siswaNama'] ?? '',
      tanggalKumpul: (data['tanggalKumpul'] as Timestamp).toDate(),
      fileUrls: data['fileUrls'] != null
          ? List<String>.from(data['fileUrls'])
          : null,
      linkUrl: data['linkUrl'],
      catatan: data['catatan'],
      nilai: data['nilai'] != null ? (data['nilai'] as num).toDouble() : null,
      komentarGuru: data['komentarGuru'],
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: data['updatedAt'] != null
          ? (data['updatedAt'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'tugasId': tugasId,
      'siswaId': siswaId,
      'siswaNama': siswaNama,
      'tanggalKumpul': Timestamp.fromDate(tanggalKumpul),
      'fileUrls': fileUrls,
      'linkUrl': linkUrl,
      'catatan': catatan,
      'nilai': nilai,
      'komentarGuru': komentarGuru,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
    };
  }

  bool get sudahDinilai => nilai != null;
}
