import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/absensi_model.dart';

class AbsensiProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<AbsensiModel> _absensiList = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<AbsensiModel> get absensiList => _absensiList;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadAbsensiByKelas(String kelasId) async {
    try {
      _isLoading = true;
      notifyListeners();

      final snapshot = await _firestore
          .collection('absensi')
          .where('kelasId', isEqualTo: kelasId)
          .orderBy('tanggal', descending: true)
          .get();

      _absensiList = snapshot.docs
          .map((doc) => AbsensiModel.fromFirestore(doc))
          .toList();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> loadAbsensiByGuru(String guruId) async {
    try {
      _isLoading = true;
      notifyListeners();

      final snapshot = await _firestore
          .collection('absensi')
          .where('guruId', isEqualTo: guruId)
          .orderBy('tanggal', descending: true)
          .get();

      _absensiList = snapshot.docs
          .map((doc) => AbsensiModel.fromFirestore(doc))
          .toList();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<bool> createAbsensi(AbsensiModel absensi) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _firestore.collection('absensi').add(absensi.toFirestore());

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

  Future<bool> updateAbsensi(String id, AbsensiModel absensi) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _firestore
          .collection('absensi')
          .doc(id)
          .update(absensi.toFirestore());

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

  Future<bool> deleteAbsensi(String id) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _firestore.collection('absensi').doc(id).delete();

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

  List<AbsensiModel> getAbsensiByDateRange(DateTime start, DateTime end) {
    return _absensiList.where((absensi) {
      return absensi.tanggal.isAfter(start) && absensi.tanggal.isBefore(end);
    }).toList();
  }
}
