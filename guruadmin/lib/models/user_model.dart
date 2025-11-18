import 'package:cloud_firestore/cloud_firestore.dart';

enum UserRole {
  superadmin,
  kepalaSekolah,
  guru,
  waliMurid,
  siswa,
}

class UserModel {
  final String id;
  final String email;
  final String nama;
  final UserRole role;
  final String? photoUrl;
  final String? nip; // For guru
  final String? nis; // For siswa
  final String? nisn; // For siswa
  final String? noTelepon;
  final DateTime createdAt;
  final DateTime? updatedAt;

  UserModel({
    required this.id,
    required this.email,
    required this.nama,
    required this.role,
    this.photoUrl,
    this.nip,
    this.nis,
    this.nisn,
    this.noTelepon,
    required this.createdAt,
    this.updatedAt,
  });

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserModel(
      id: doc.id,
      email: data['email'] ?? '',
      nama: data['nama'] ?? '',
      role: UserRole.values.firstWhere(
        (e) => e.toString() == 'UserRole.${data['role']}',
        orElse: () => UserRole.siswa,
      ),
      photoUrl: data['photoUrl'],
      nip: data['nip'],
      nis: data['nis'],
      nisn: data['nisn'],
      noTelepon: data['noTelepon'],
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: data['updatedAt'] != null
          ? (data['updatedAt'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'email': email,
      'nama': nama,
      'role': role.toString().split('.').last,
      'photoUrl': photoUrl,
      'nip': nip,
      'nis': nis,
      'nisn': nisn,
      'noTelepon': noTelepon,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
    };
  }

  UserModel copyWith({
    String? email,
    String? nama,
    UserRole? role,
    String? photoUrl,
    String? nip,
    String? nis,
    String? nisn,
    String? noTelepon,
    DateTime? updatedAt,
  }) {
    return UserModel(
      id: id,
      email: email ?? this.email,
      nama: nama ?? this.nama,
      role: role ?? this.role,
      photoUrl: photoUrl ?? this.photoUrl,
      nip: nip ?? this.nip,
      nis: nis ?? this.nis,
      nisn: nisn ?? this.nisn,
      noTelepon: noTelepon ?? this.noTelepon,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
