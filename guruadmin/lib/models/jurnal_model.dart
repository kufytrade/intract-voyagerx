import 'package:cloud_firestore/cloud_firestore.dart';

class JurnalModel {
  final String id;
  final String kelasId;
  final String mataPelajaran;
  final String guruId;
  final String guruNama;
  final DateTime tanggal;
  final int pertemuan;
  final String kompetensiDasar;
  final String materi;
  final String kegiatanPembelajaran;
  final String metode;
  final String? evaluasi;
  final String? catatan;
  final List<String>? lampiran; // URLs to files
  final DateTime createdAt;
  final DateTime? updatedAt;

  JurnalModel({
    required this.id,
    required this.kelasId,
    required this.mataPelajaran,
    required this.guruId,
    required this.guruNama,
    required this.tanggal,
    required this.pertemuan,
    required this.kompetensiDasar,
    required this.materi,
    required this.kegiatanPembelajaran,
    required this.metode,
    this.evaluasi,
    this.catatan,
    this.lampiran,
    required this.createdAt,
    this.updatedAt,
  });

  factory JurnalModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return JurnalModel(
      id: doc.id,
      kelasId: data['kelasId'] ?? '',
      mataPelajaran: data['mataPelajaran'] ?? '',
      guruId: data['guruId'] ?? '',
      guruNama: data['guruNama'] ?? '',
      tanggal: (data['tanggal'] as Timestamp).toDate(),
      pertemuan: data['pertemuan'] ?? 1,
      kompetensiDasar: data['kompetensiDasar'] ?? '',
      materi: data['materi'] ?? '',
      kegiatanPembelajaran: data['kegiatanPembelajaran'] ?? '',
      metode: data['metode'] ?? '',
      evaluasi: data['evaluasi'],
      catatan: data['catatan'],
      lampiran: data['lampiran'] != null
          ? List<String>.from(data['lampiran'])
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
      'tanggal': Timestamp.fromDate(tanggal),
      'pertemuan': pertemuan,
      'kompetensiDasar': kompetensiDasar,
      'materi': materi,
      'kegiatanPembelajaran': kegiatanPembelajaran,
      'metode': metode,
      'evaluasi': evaluasi,
      'catatan': catatan,
      'lampiran': lampiran,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
    };
  }
}
