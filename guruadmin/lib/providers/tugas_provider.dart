import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/tugas_model.dart';

class TugasProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<TugasModel> _tugasList = [];
  List<PengumpulanTugasModel> _pengumpulanList = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<TugasModel> get tugasList => _tugasList;
  List<PengumpulanTugasModel> get pengumpulanList => _pengumpulanList;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadTugasByKelas(String kelasId) async {
    try {
      _isLoading = true;
      notifyListeners();

      final snapshot = await _firestore
          .collection('tugas')
          .where('kelasId', isEqualTo: kelasId)
          .orderBy('deadline', descending: false)
          .get();

      _tugasList = snapshot.docs
          .map((doc) => TugasModel.fromFirestore(doc))
          .toList();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> loadTugasByGuru(String guruId) async {
    try {
      _isLoading = true;
      notifyListeners();

      final snapshot = await _firestore
          .collection('tugas')
          .where('guruId', isEqualTo: guruId)
          .orderBy('deadline', descending: false)
          .get();

      _tugasList = snapshot.docs
          .map((doc) => TugasModel.fromFirestore(doc))
          .toList();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> loadPengumpulanByTugas(String tugasId) async {
    try {
      _isLoading = true;
      notifyListeners();

      final snapshot = await _firestore
          .collection('pengumpulan_tugas')
          .where('tugasId', isEqualTo: tugasId)
          .orderBy('tanggalKumpul', descending: true)
          .get();

      _pengumpulanList = snapshot.docs
          .map((doc) => PengumpulanTugasModel.fromFirestore(doc))
          .toList();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<bool> createTugas(TugasModel tugas) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _firestore.collection('tugas').add(tugas.toFirestore());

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

  Future<bool> updateTugas(String id, TugasModel tugas) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _firestore
          .collection('tugas')
          .doc(id)
          .update(tugas.toFirestore());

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

  Future<bool> deleteTugas(String id) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _firestore.collection('tugas').doc(id).delete();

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

  Future<bool> submitTugas(PengumpulanTugasModel pengumpulan) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _firestore
          .collection('pengumpulan_tugas')
          .add(pengumpulan.toFirestore());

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

  Future<bool> nilaiTugas(String pengumpulanId, double nilai, String? komentar) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _firestore.collection('pengumpulan_tugas').doc(pengumpulanId).update({
        'nilai': nilai,
        'komentarGuru': komentar,
        'updatedAt': Timestamp.now(),
      });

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
}
