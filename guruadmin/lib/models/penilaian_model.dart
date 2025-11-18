import 'package:cloud_firestore/cloud_firestore.dart';

enum JenisNilai {
  harian,
  tugas,
  uts,
  uas,
  praktik,
  proyek,
}

class PenilaianModel {
  final String id;
  final String kelasId;
  final String mataPelajaran;
  final String guruId;
  final JenisNilai jenisNilai;
  final String deskripsi;
  final DateTime tanggal;
  final double bobotPersen;
  final double kkm;
  final Map<String, double> daftarNilai; // siswaId: nilai
  final DateTime createdAt;
  final DateTime? updatedAt;

  PenilaianModel({
    required this.id,
    required this.kelasId,
    required this.mataPelajaran,
    required this.guruId,
    required this.jenisNilai,
    required this.deskripsi,
    required this.tanggal,
    required this.bobotPersen,
    required this.kkm,
    required this.daftarNilai,
    required this.createdAt,
    this.updatedAt,
  });

  factory PenilaianModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final nilaiData = data['daftarNilai'] as Map<String, dynamic>;
    final daftarNilai = nilaiData.map(
      (key, value) => MapEntry(key, (value as num).toDouble()),
    );

    return PenilaianModel(
      id: doc.id,
      kelasId: data['kelasId'] ?? '',
      mataPelajaran: data['mataPelajaran'] ?? '',
      guruId: data['guruId'] ?? '',
      jenisNilai: JenisNilai.values.firstWhere(
        (e) => e.toString() == 'JenisNilai.${data['jenisNilai']}',
        orElse: () => JenisNilai.harian,
      ),
      deskripsi: data['deskripsi'] ?? '',
      tanggal: (data['tanggal'] as Timestamp).toDate(),
      bobotPersen: (data['bobotPersen'] as num).toDouble(),
      kkm: (data['kkm'] as num).toDouble(),
      daftarNilai: daftarNilai,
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
      'jenisNilai': jenisNilai.toString().split('.').last,
      'deskripsi': deskripsi,
      'tanggal': Timestamp.fromDate(tanggal),
      'bobotPersen': bobotPersen,
      'kkm': kkm,
      'daftarNilai': daftarNilai,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
    };
  }

  double? getNilaiSiswa(String siswaId) => daftarNilai[siswaId];

  bool isLulusKKM(String siswaId) {
    final nilai = getNilaiSiswa(siswaId);
    return nilai != null && nilai >= kkm;
  }

  double get rataRata {
    if (daftarNilai.isEmpty) return 0;
    final total = daftarNilai.values.reduce((a, b) => a + b);
    return total / daftarNilai.length;
  }
}
