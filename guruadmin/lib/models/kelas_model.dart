import 'package:cloud_firestore/cloud_firestore.dart';

class KelasModel {
  final String id;
  final String namaKelas;
  final String tingkat; // e.g., "10", "11", "12" or "VII", "VIII", "IX"
  final String jurusan; // e.g., "IPA", "IPS", "Umum"
  final String waliKelasId;
  final String? waliKelasNama;
  final List<String> siswaIds;
  final int tahunAjaran;
  final String semester; // "Ganjil" or "Genap"
  final DateTime createdAt;
  final DateTime? updatedAt;

  KelasModel({
    required this.id,
    required this.namaKelas,
    required this.tingkat,
    required this.jurusan,
    required this.waliKelasId,
    this.waliKelasNama,
    required this.siswaIds,
    required this.tahunAjaran,
    required this.semester,
    required this.createdAt,
    this.updatedAt,
  });

  factory KelasModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return KelasModel(
      id: doc.id,
      namaKelas: data['namaKelas'] ?? '',
      tingkat: data['tingkat'] ?? '',
      jurusan: data['jurusan'] ?? '',
      waliKelasId: data['waliKelasId'] ?? '',
      waliKelasNama: data['waliKelasNama'],
      siswaIds: List<String>.from(data['siswaIds'] ?? []),
      tahunAjaran: data['tahunAjaran'] ?? DateTime.now().year,
      semester: data['semester'] ?? 'Ganjil',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: data['updatedAt'] != null
          ? (data['updatedAt'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'namaKelas': namaKelas,
      'tingkat': tingkat,
      'jurusan': jurusan,
      'waliKelasId': waliKelasId,
      'waliKelasNama': waliKelasNama,
      'siswaIds': siswaIds,
      'tahunAjaran': tahunAjaran,
      'semester': semester,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
    };
  }
}
