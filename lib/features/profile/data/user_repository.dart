import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/models/user_model.dart';
import '../../auth/data/auth_repository.dart';

final userRepositoryProvider = Provider<UserRepository>((ref) {
  return UserRepository(FirebaseFirestore.instance, FirebaseStorage.instance);
});

// LOGIC FIX: Upgraded from FutureProvider to StreamProvider so the Drawer updates LIVE!
final userProfileProvider = StreamProvider<UserModel?>((ref) {
  final user = ref.watch(authRepositoryProvider).currentUser;
  if (user == null) return Stream.value(null);
  return ref.read(userRepositoryProvider).getUserProfileStream(user.uid);
});

final allUsersProvider = StreamProvider.autoDispose<List<UserModel>>((ref) {
  return ref.read(userRepositoryProvider).getAllUsersStream();
});

class UserRepository {
  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;

  UserRepository(this._firestore, this._storage);

  CollectionReference get _users => _firestore.collection('users');

  Future<String?> uploadProfileImage(String uid, File imageFile) async {
    try {
      final ref = _storage.ref().child('users/$uid/profile.jpg');
      final uploadTask = await ref.putFile(imageFile);
      return await uploadTask.ref.getDownloadURL();
    } catch (e) {
      throw Exception('Failed to upload image: $e');
    }
  }

  Future<String> uploadIdCardImage(String uid, File imageFile) async {
    try {
      final ref = _storage.ref().child('users/$uid/id_card.jpg');
      final uploadTask = await ref.putFile(imageFile);
      return await uploadTask.ref.getDownloadURL();
    } catch (e) {
      throw Exception('Failed to upload ID card: $e');
    }
  }

  Future<void> createUserProfile(UserModel user) async {
    await _users.doc(user.uid).set(user.toJson(), SetOptions(merge: true));
  }

  Future<UserModel?> getUserProfile(String uid) async {
    final doc = await _users.doc(uid).get();
    if (doc.exists && doc.data() != null) {
      return UserModel.fromJson(doc.data() as Map<String, dynamic>);
    }
    return null;
  }

  // LOGIC FIX: A stream version of getUserProfile for real-time UI updates
  Stream<UserModel?> getUserProfileStream(String uid) {
    return _users.doc(uid).snapshots().map((doc) {
      if (doc.exists && doc.data() != null) {
        return UserModel.fromJson(doc.data() as Map<String, dynamic>);
      }
      return null;
    });
  }

  Stream<List<UserModel>> getAllUsersStream() {
    return _users.orderBy('createdAt', descending: true).snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => UserModel.fromJson(doc.data() as Map<String, dynamic>)).toList();
    });
  }

  Future<void> verifyUser(String uid, bool isVerified) async {
    await _users.doc(uid).update({'isVerified': isVerified});
  }

  Future<void> updateUserProfile(String uid, {
    String? name,
    File? profileImage,
    VehicleModel? vehicle,
    String? fcmToken,
    String? userType,
  }) async {
    String? photoUrl;
    if (profileImage != null) {
      photoUrl = await uploadProfileImage(uid, profileImage);
    }

    final Map<String, dynamic> updates = {};
    if (name != null && name.isNotEmpty) updates['name'] = name;
    if (photoUrl != null) updates['profilePhotoUrl'] = photoUrl;
    if (vehicle != null) updates['vehicle'] = vehicle.toJson();
    if (fcmToken != null) updates['fcmToken'] = fcmToken;
    if (userType != null) updates['userType'] = userType;

    if (updates.isNotEmpty) await _users.doc(uid).update(updates);
  }

  // LOGIC FIX: Mathematical calculation for new rating average & total rides
  Future<void> updateUserStats(String uid, double newRating) async {
    final doc = await _users.doc(uid).get();
    if (doc.exists && doc.data() != null) {
      final data = doc.data() as Map<String, dynamic>;
      final int currentRides = data['totalRides'] ?? 0;
      final double currentAvg = (data['rating'] ?? 5.0).toDouble();

      final int newTotalRides = currentRides + 1;
      final double newAvg = ((currentAvg * currentRides) + newRating) / newTotalRides;

      await _users.doc(uid).update({
        'totalRides': newTotalRides,
        'rating': double.parse(newAvg.toStringAsFixed(1)), // Keep it to 1 decimal place
      });
    }
  }
}