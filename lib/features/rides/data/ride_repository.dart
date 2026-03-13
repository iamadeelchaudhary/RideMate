import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import '../../../../shared/models/ride_model.dart';
import '../../../../shared/models/request_model.dart';
import '../../../../shared/models/rating_model.dart';
import '../../../../shared/models/passenger_request_model.dart';
import '../../../shared/models/user_model.dart';
import '../../auth/data/auth_repository.dart';

final rideRepositoryProvider = Provider<RideRepository>((ref) {
  return RideRepository(FirebaseFirestore.instance);
});

final specificRideProvider = StreamProvider.family.autoDispose<RideModel?, String>((ref, rideId) {
  return FirebaseFirestore.instance.collection('rides').doc(rideId).snapshots().map((doc) {
    if (!doc.exists) return null;
    return RideModel.fromJson(doc.data() as Map<String, dynamic>);
  });
});

final availableRidesProvider = StreamProvider.autoDispose<List<RideModel>>((ref) {
  return ref.watch(rideRepositoryProvider).getAvailableRidesStream();
});

final driverActiveRideProvider = StreamProvider.autoDispose<RideModel?>((ref) {
  final user = ref.watch(authRepositoryProvider).currentUser;
  if (user == null) return Stream.value(null);
  return ref.watch(rideRepositoryProvider).getDriverActiveRideStream(user.uid);
});

final passengerActiveRideProvider = StreamProvider.autoDispose<RideModel?>((ref) {
  final user = ref.watch(authRepositoryProvider).currentUser;
  if (user == null) return Stream.value(null);
  return ref.watch(rideRepositoryProvider).getPassengerActiveRideStream(user.uid);
});

final incomingRequestsProvider = StreamProvider.family.autoDispose<List<RequestModel>, String>((ref, rideId) {
  return ref.watch(rideRepositoryProvider).getIncomingRequestsStream(rideId);
});

final rideHistoryProvider = StreamProvider.family.autoDispose<List<RideModel>, String>((ref, userId) {
  return ref.watch(rideRepositoryProvider).getRideHistoryStream(userId);
});

final openPassengerRequestsProvider = StreamProvider.autoDispose<List<PassengerRequestModel>>((ref) {
  return ref.watch(rideRepositoryProvider).getOpenPassengerRequestsStream();
});

// LOGIC FIX: New Provider to find the Rider's personal open request
final myOpenPassengerPostProvider = StreamProvider.autoDispose<PassengerRequestModel?>((ref) {
  final user = ref.watch(authRepositoryProvider).currentUser;
  if (user == null) return Stream.value(null);
  return ref.watch(rideRepositoryProvider).getMyOpenPassengerPostStream(user.uid);
});

class RideRepository {
  final FirebaseFirestore _firestore;

  RideRepository(this._firestore);

  CollectionReference get _rides => _firestore.collection('rides');
  CollectionReference get _requests => _firestore.collection('rideRequests');
  CollectionReference get _passengerPosts => _firestore.collection('passenger_posts');

  Future<void> createPassengerPost(PassengerRequestModel post) async {
    await _passengerPosts.doc(post.requestId).set(post.toJson());
  }

  // LOGIC FIX: Deletes the rider's broadcast post from the map
  Future<void> cancelPassengerPost(String passengerId) async {
    final snapshot = await _passengerPosts.where('passengerId', isEqualTo: passengerId).where('status', isEqualTo: 'open').get();
    for (var doc in snapshot.docs) {
      await doc.reference.delete();
    }
  }

  // LOGIC FIX: Stream to fetch the rider's personal open broadcast post
  Stream<PassengerRequestModel?> getMyOpenPassengerPostStream(String passengerId) {
    return _passengerPosts
        .where('passengerId', isEqualTo: passengerId)
        .where('status', isEqualTo: 'open')
        .snapshots()
        .map((snapshot) => snapshot.docs.isEmpty ? null : PassengerRequestModel.fromJson(snapshot.docs.first.data() as Map<String, dynamic>));
  }

  Stream<List<PassengerRequestModel>> getOpenPassengerRequestsStream() {
    return _passengerPosts
        .where('status', isEqualTo: 'open')
        .snapshots()
        .asyncMap((snapshot) async {
      final requests = snapshot.docs.map((doc) => PassengerRequestModel.fromJson(doc.data() as Map<String, dynamic>)).toList();
      try {
        final pos = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
        requests.sort((a, b) {
          if (a.pickupLat == null || b.pickupLat == null) return 0;
          final distA = Geolocator.distanceBetween(pos.latitude, pos.longitude, a.pickupLat!, a.pickupLng!);
          final distB = Geolocator.distanceBetween(pos.latitude, pos.longitude, b.pickupLat!, b.pickupLng!);
          if ((distA - distB).abs() < 500) {
            return a.departureTime.compareTo(b.departureTime);
          }
          return distA.compareTo(distB);
        });
      } catch (e) {
        requests.sort((a, b) => a.departureTime.compareTo(b.departureTime));
      }
      return requests;
    });
  }

  Future<void> createRide(RideModel ride) async => await _rides.doc(ride.rideId).set(ride.toJson());

  Stream<List<RideModel>> getAvailableRidesStream() {
    return _rides
        .where('status', isEqualTo: 'available')
        .snapshots()
        .asyncMap((snapshot) async {
      final rides = snapshot.docs.map((doc) => RideModel.fromJson(doc.data() as Map<String, dynamic>)).toList();
      try {
        final pos = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
        rides.sort((a, b) {
          if (a.pickupLat == null || b.pickupLat == null) return 0;
          final distA = Geolocator.distanceBetween(pos.latitude, pos.longitude, a.pickupLat!, a.pickupLng!);
          final distB = Geolocator.distanceBetween(pos.latitude, pos.longitude, b.pickupLat!, b.pickupLng!);
          if ((distA - distB).abs() < 500) {
            return a.departureTime.compareTo(b.departureTime);
          }
          return distA.compareTo(distB);
        });
      } catch (e) {
        rides.sort((a, b) => a.departureTime.compareTo(b.departureTime));
      }
      return rides;
    });
  }

  Future<void> requestRide(RequestModel request) async => await _requests.doc(request.requestId).set(request.toJson());

  // LOGIC FIX: Delete the direct request sent to a driver
  Future<void> cancelDirectRequest(String rideId, String passengerId) async {
    final snapshot = await _requests.where('rideId', isEqualTo: rideId).where('passengerId', isEqualTo: passengerId).where('status', isEqualTo: 'pending').get();
    for (var doc in snapshot.docs) {
      await doc.reference.delete();
    }
  }

  Stream<bool> hasRequestedRide(String rideId, String passengerId) {
    return _requests.where('rideId', isEqualTo: rideId).where('passengerId', isEqualTo: passengerId).snapshots().map((snapshot) => snapshot.docs.isNotEmpty);
  }

  Stream<RideModel?> getDriverActiveRideStream(String driverId) {
    return _rides.where('driverId', isEqualTo: driverId).where('status', whereIn: ['available', 'pending_otp', 'active']).snapshots().map((snapshot) => snapshot.docs.isEmpty ? null : RideModel.fromJson(snapshot.docs.first.data() as Map<String, dynamic>));
  }

  Stream<RideModel?> getPassengerActiveRideStream(String passengerId) {
    return _rides.where('passengerId', isEqualTo: passengerId).where('status', whereIn: ['pending_otp', 'active']).snapshots().map((snapshot) => snapshot.docs.isEmpty ? null : RideModel.fromJson(snapshot.docs.first.data() as Map<String, dynamic>));
  }

  Stream<List<RequestModel>> getIncomingRequestsStream(String rideId) {
    return _requests.where('rideId', isEqualTo: rideId).where('status', isEqualTo: 'pending').snapshots().map((snapshot) => snapshot.docs.map((doc) => RequestModel.fromJson(doc.data() as Map<String, dynamic>)).toList());
  }

  Future<void> acceptRequest({required String rideId, required RequestModel request}) async {
    final String otp = (100000 + Random().nextInt(900000)).toString();
    WriteBatch batch = _firestore.batch();
    batch.update(_requests.doc(request.requestId), {'status': 'accepted'});
    batch.update(_rides.doc(rideId), {'status': 'pending_otp', 'passengerId': request.passengerId, 'passengerName': request.passengerName, 'otp': otp});
    await batch.commit();
  }

  Future<void> declineRequest(String requestId) async => await _requests.doc(requestId).update({'status': 'declined'});
  Future<void> startRide(String rideId) async => await _rides.doc(rideId).update({'status': 'active'});
  Future<void> completeRide(String rideId) async => await _rides.doc(rideId).update({'status': 'completed'});
  Future<void> deleteRide(String rideId) async => await _rides.doc(rideId).delete();

  Future<void> submitRating(RatingModel rating) async => await _firestore.collection('ratings').doc(rating.ratingId).set(rating.toJson());

  Stream<List<RideModel>> getRideHistoryStream(String userId) {
    return _rides
        .where('status', isEqualTo: 'completed')
        .snapshots()
        .map((snapshot) {
      final rides = snapshot.docs.map((doc) => RideModel.fromJson(doc.data() as Map<String, dynamic>)).toList();
      final userRides = rides.where((r) => r.driverId == userId || r.passengerId == userId).toList();
      userRides.sort((a, b) => b.departureTime.compareTo(a.departureTime));
      return userRides;
    });
  }

  Future<void> acceptPassengerPost(PassengerRequestModel post, UserModel driver) async {
    final String otp = (100000 + Random().nextInt(900000)).toString();
    final rideId = _firestore.collection('rides').doc().id;

    WriteBatch batch = _firestore.batch();
    batch.update(_passengerPosts.doc(post.requestId), {'status': 'fulfilled'});

    final newRide = RideModel(
      rideId: rideId,
      driverId: driver.uid,
      driverName: driver.name ?? 'Campus Driver',
      driverPhotoUrl: driver.profilePhotoUrl,
      pickupAddress: post.pickupAddress,
      destinationAddress: post.destinationAddress,
      pickupLat: post.pickupLat,
      pickupLng: post.pickupLng,
      destinationLat: post.destinationLat,
      destinationLng: post.destinationLng,
      departureTime: post.departureTime,
      fare: 20,
      status: 'pending_otp',
      vehicleType: driver.vehicle?.type ?? 'Bike',
      passengerId: post.passengerId,
      passengerName: post.passengerName,
      otp: otp,
      createdAt: DateTime.now(),
    );

    batch.set(_rides.doc(rideId), newRide.toJson());
    await batch.commit();
  }

  Future<void> updateDriverLocation(String rideId, double lat, double lng) async {
    await _rides.doc(rideId).update({
      'driverCurrentLat': lat,
      'driverCurrentLng': lng,
    });
  }
}