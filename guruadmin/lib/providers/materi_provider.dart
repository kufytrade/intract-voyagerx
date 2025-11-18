import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/materi_model.dart';

class MateriProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<MateriModel> _materiList = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<MateriModel> get materiList => _materiList;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadMateriByKelas(String kelasId) async {
    try {
      _isLoading = true;
      notifyListeners();

      final snapshot = await _firestore
          .collection('materi')
          .where('kelasId', isEqualTo: kelasId)
          .orderBy('tanggalUpload', descending: true)
          .get();

      _materiList = snapshot.docs
          .map((doc) => MateriModel.fromFirestore(doc))
          .toList();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> loadMateriByGuru(String guruId) async {
    try {
      _isLoading = true;
      notifyListeners();

      final snapshot = await _firestore
          .collection('materi')
          .where('guruId', isEqualTo: guruId)
          .orderBy('tanggalUpload', descending: true)
          .get();

      _materiList = snapshot.docs
          .map((doc) => MateriModel.fromFirestore(doc))
          .toList();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<bool> createMateri(MateriModel materi) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _firestore.collection('materi').add(materi.toFirestore());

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

  Future<bool> updateMateri(String id, MateriModel materi) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _firestore
          .collection('materi')
          .doc(id)
          .update(materi.toFirestore());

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

  Future<bool> deleteMateri(String id) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _firestore.collection('materi').doc(id).delete();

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

  List<MateriModel> searchMateri(String query) {
    return _materiList.where((materi) {
      return materi.judul.toLowerCase().contains(query.toLowerCase()) ||
          materi.deskripsi.toLowerCase().contains(query.toLowerCase()) ||
          materi.tags.any((tag) => tag.toLowerCase().contains(query.toLowerCase()));
    }).toList();
  }
}
