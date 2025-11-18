import 'package:cloud_firestore/cloud_firestore.dart';

enum JenisMateri {
  dokumen,
  video,
  link,
  presentasi,
}

class MateriModel {
  final String id;
  final String kelasId;
  final String mataPelajaran;
  final String guruId;
  final String guruNama;
  final String judul;
  final String deskripsi;
  final JenisMateri jenisMateri;
  final String? fileUrl;
  final String? linkUrl;
  final String? thumbnailUrl;
  final DateTime tanggalUpload;
  final List<String> tags;
  final DateTime createdAt;
  final DateTime? updatedAt;

  MateriModel({
    required this.id,
    required this.kelasId,
    required this.mataPelajaran,
    required this.guruId,
    required this.guruNama,
    required this.judul,
    required this.deskripsi,
    required this.jenisMateri,
    this.fileUrl,
    this.linkUrl,
    this.thumbnailUrl,
    required this.tanggalUpload,
    required this.tags,
    required this.createdAt,
    this.updatedAt,
  });

  factory MateriModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return MateriModel(
      id: doc.id,
      kelasId: data['kelasId'] ?? '',
      mataPelajaran: data['mataPelajaran'] ?? '',
      guruId: data['guruId'] ?? '',
      guruNama: data['guruNama'] ?? '',
      judul: data['judul'] ?? '',
      deskripsi: data['deskripsi'] ?? '',
      jenisMateri: JenisMateri.values.firstWhere(
        (e) => e.toString() == 'JenisMateri.${data['jenisMateri']}',
        orElse: () => JenisMateri.dokumen,
      ),
      fileUrl: data['fileUrl'],
      linkUrl: data['linkUrl'],
      thumbnailUrl: data['thumbnailUrl'],
      tanggalUpload: (data['tanggalUpload'] as Timestamp).toDate(),
      tags: List<String>.from(data['tags'] ?? []),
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
      'jenisMateri': jenisMateri.toString().split('.').last,
      'fileUrl': fileUrl,
      'linkUrl': linkUrl,
      'thumbnailUrl': thumbnailUrl,
      'tanggalUpload': Timestamp.fromDate(tanggalUpload),
      'tags': tags,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
    };
  }
}
