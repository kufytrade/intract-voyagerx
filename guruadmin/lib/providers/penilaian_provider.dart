import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/penilaian_model.dart';

class PenilaianProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<PenilaianModel> _penilaianList = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<PenilaianModel> get penilaianList => _penilaianList;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadPenilaianByKelas(String kelasId) async {
    try {
      _isLoading = true;
      notifyListeners();

      final snapshot = await _firestore
          .collection('penilaian')
          .where('kelasId', isEqualTo: kelasId)
          .orderBy('tanggal', descending: true)
          .get();

      _penilaianList = snapshot.docs
          .map((doc) => PenilaianModel.fromFirestore(doc))
          .toList();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> loadPenilaianByGuru(String guruId) async {
    try {
      _isLoading = true;
      notifyListeners();

      final snapshot = await _firestore
          .collection('penilaian')
          .where('guruId', isEqualTo: guruId)
          .orderBy('tanggal', descending: true)
          .get();

      _penilaianList = snapshot.docs
          .map((doc) => PenilaianModel.fromFirestore(doc))
          .toList();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<bool> createPenilaian(PenilaianModel penilaian) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _firestore.collection('penilaian').add(penilaian.toFirestore());

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updatePenilaian(String id, PenilaianModel penilaian) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _firestore
          .collection('penilaian')
          .doc(id)
          .update(penilaian.toFirestore());

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deletePenilaian(String id) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _firestore.collection('penilaian').doc(id).delete();

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Map<String, double> calculateNilaiAkhir(String siswaId, String mataPelajaran) {
    final nilaiMapel = _penilaianList
        .where((p) => p.mataPelajaran == mataPelajaran)
        .toList();

    if (nilaiMapel.isEmpty) return {};

    double totalNilai = 0;
    double totalBobot = 0;

    for (var penilaian in nilaiMapel) {
      final nilai = penilaian.getNilaiSiswa(siswaId);
      if (nilai != null) {
        totalNilai += nilai * (penilaian.bobotPersen / 100);
        totalBobot += penilaian.bobotPersen;
      }
    }

    if (totalBobot == 0) return {};

    return {
      'nilaiAkhir': totalNilai,
      'totalBobot': totalBobot,
    };
  }
}
