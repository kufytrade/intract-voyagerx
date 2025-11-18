import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/kelas_model.dart';
import '../models/user_model.dart';

class KelasProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<KelasModel> _kelasList = [];
  List<UserModel> _siswaList = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<KelasModel> get kelasList => _kelasList;
  List<UserModel> get siswaList => _siswaList;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadAllKelas() async {
    try {
      _isLoading = true;
      notifyListeners();

      final snapshot = await _firestore
          .collection('kelas')
          .orderBy('tingkat')
          .orderBy('namaKelas')
          .get();

      _kelasList = snapshot.docs
          .map((doc) => KelasModel.fromFirestore(doc))
          .toList();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> loadKelasByWaliKelas(String waliKelasId) async {
    try {
      _isLoading = true;
      notifyListeners();

      final snapshot = await _firestore
          .collection('kelas')
          .where('waliKelasId', isEqualTo: waliKelasId)
          .get();

      _kelasList = snapshot.docs
          .map((doc) => KelasModel.fromFirestore(doc))
          .toList();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> loadSiswaByKelas(String kelasId) async {
    try {
      _isLoading = true;
      notifyListeners();

      final kelasDoc = await _firestore.collection('kelas').doc(kelasId).get();
      if (!kelasDoc.exists) {
        _isLoading = false;
        notifyListeners();
        return;
      }

      final kelas = KelasModel.fromFirestore(kelasDoc);
      
      if (kelas.siswaIds.isEmpty) {
        _siswaList = [];
        _isLoading = false;
        notifyListeners();
        return;
      }

      final siswaSnapshots = await Future.wait(
        kelas.siswaIds.map((id) => _firestore.collection('users').doc(id).get()),
      );

      _siswaList = siswaSnapshots
          .where((doc) => doc.exists)
          .map((doc) => UserModel.fromFirestore(doc))
          .toList();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<bool> createKelas(KelasModel kelas) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _firestore.collection('kelas').add(kelas.toFirestore());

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

  Future<bool> updateKelas(String id, KelasModel kelas) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _firestore
          .collection('kelas')
          .doc(id)
          .update(kelas.toFirestore());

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

  Future<bool> deleteKelas(String id) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _firestore.collection('kelas').doc(id).delete();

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

  Future<bool> addSiswaToKelas(String kelasId, String siswaId) async {
    try {
      await _firestore.collection('kelas').doc(kelasId).update({
        'siswaIds': FieldValue.arrayUnion([siswaId]),
      });
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> removeSiswaFromKelas(String kelasId, String siswaId) async {
    try {
      await _firestore.collection('kelas').doc(kelasId).update({
        'siswaIds': FieldValue.arrayRemove([siswaId]),
      });
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }
}
