import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/transaction_model.dart';
import '../../../core/services/encryption_service.dart';

class FirestoreService {
  FirebaseFirestore get _db => FirebaseFirestore.instance;
  FirebaseAuth get _auth => FirebaseAuth.instance;

  String? get userId {
    if (Firebase.apps.isEmpty) return null;
    return _auth.currentUser?.uid;
  }

  // Get stream of transactions
  Stream<List<TransactionModel>> getTransactions() {
    if (Firebase.apps.isEmpty || userId == null) return Stream.value([]);
    
    return _db
        .collection('users')
        .doc(userId)
        .collection('transactions')
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) {
              final data = doc.data();
              // Decrypt title 
              if (data['title'] != null) {
                data['title'] = EncryptionService.decrypt(data['title']);
              }
              return TransactionModel.fromMap(data, doc.id);
            })
            .toList());
  }

  // Add transaction
  Future<void> addTransaction(TransactionModel transaction) async {
    if (userId == null) return;
    
    final data = transaction.toMap();
    // Removed encryption for title to ensure readability
    // data['title'] = EncryptionService.encrypt(data['title']);

    await _db
        .collection('users')
        .doc(userId)
        .collection('transactions')
        .add(data);
  }

  // Update transaction
  Future<void> updateTransaction(TransactionModel transaction) async {
    if (userId == null) return;

    final data = transaction.toMap();
    // Removed encryption for title to ensure readability
    // data['title'] = EncryptionService.encrypt(data['title']);

    await _db
        .collection('users')
        .doc(userId)
        .collection('transactions')
        .doc(transaction.id)
        .update(data);
  }

  // Delete transaction
  Future<void> deleteTransaction(String id) async {
    if (userId == null) return;
    await _db
        .collection('users')
        .doc(userId)
        .collection('transactions')
        .doc(id)
        .delete();
  }
}
