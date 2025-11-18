import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/jurnal_model.dart';

class JurnalProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<JurnalModel> _jurnalList = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<JurnalModel> get jurnalList => _jurnalList;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadJurnalByKelas(String kelasId) async {
    try {
      _isLoading = true;
      notifyListeners();

      final snapshot = await _firestore
          .collection('jurnal')
          .where('kelasId', isEqualTo: kelasId)
          .orderBy('tanggal', descending: true)
          .get();

      _jurnalList = snapshot.docs
          .map((doc) => JurnalModel.fromFirestore(doc))
          .toList();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> loadJurnalByGuru(String guruId) async {
    try {
      _isLoading = true;
      notifyListeners();

      final snapshot = await _firestore
          .collection('jurnal')
          .where('guruId', isEqualTo: guruId)
          .orderBy('tanggal', descending: true)
          .get();

      _jurnalList = snapshot.docs
          .map((doc) => JurnalModel.fromFirestore(doc))
          .toList();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<bool> createJurnal(JurnalModel jurnal) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _firestore.collection('jurnal').add(jurnal.toFirestore());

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

  Future<bool> updateJurnal(String id, JurnalModel jurnal) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _firestore
          .collection('jurnal')
          .doc(id)
          .update(jurnal.toFirestore());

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

  Future<bool> deleteJurnal(String id) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _firestore.collection('jurnal').doc(id).delete();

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
