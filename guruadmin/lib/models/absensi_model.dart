import 'package:cloud_firestore/cloud_firestore.dart';

enum StatusAbsensi {
  hadir,
  izin,
  sakit,
  alpha,
}

class AbsensiModel {
  final String id;
  final String kelasId;
  final String mataPelajaran;
  final String guruId;
  final String guruNama;
  final DateTime tanggal;
  final int pertemuan;
  final Map<String, StatusAbsensi> daftarAbsensi; // siswaId: status
  final String? catatan;
  final DateTime createdAt;
  final DateTime? updatedAt;

  AbsensiModel({
    required this.id,
    required this.kelasId,
    required this.mataPelajaran,
    required this.guruId,
    required this.guruNama,
    required this.tanggal,
    required this.pertemuan,
    required this.daftarAbsensi,
    this.catatan,
    required this.createdAt,
    this.updatedAt,
  });

  factory AbsensiModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final absensiData = data['daftarAbsensi'] as Map<String, dynamic>;
    final daftarAbsensi = absensiData.map(
      (key, value) => MapEntry(
        key,
        StatusAbsensi.values.firstWhere(
          (e) => e.toString() == 'StatusAbsensi.$value',
          orElse: () => StatusAbsensi.alpha,
        ),
      ),
    );

    return AbsensiModel(
      id: doc.id,
      kelasId: data['kelasId'] ?? '',
      mataPelajaran: data['mataPelajaran'] ?? '',
      guruId: data['guruId'] ?? '',
      guruNama: data['guruNama'] ?? '',
      tanggal: (data['tanggal'] as Timestamp).toDate(),
      pertemuan: data['pertemuan'] ?? 1,
      daftarAbsensi: daftarAbsensi,
      catatan: data['catatan'],
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: data['updatedAt'] != null
          ? (data['updatedAt'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toFirestore() {
    final absensiData = daftarAbsensi.map(
      (key, value) => MapEntry(key, value.toString().split('.').last),
    );

    return {
      'kelasId': kelasId,
      'mataPelajaran': mataPelajaran,
      'guruId': guruId,
      'guruNama': guruNama,
      'tanggal': Timestamp.fromDate(tanggal),
      'pertemuan': pertemuan,
      'daftarAbsensi': absensiData,
      'catatan': catatan,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
    };
  }

  int get jumlahHadir =>
      daftarAbsensi.values.where((s) => s == StatusAbsensi.hadir).length;
  int get jumlahIzin =>
      daftarAbsensi.values.where((s) => s == StatusAbsensi.izin).length;
  int get jumlahSakit =>
      daftarAbsensi.values.where((s) => s == StatusAbsensi.sakit).length;
  int get jumlahAlpha =>
      daftarAbsensi.values.where((s) => s == StatusAbsensi.alpha).length;
}
