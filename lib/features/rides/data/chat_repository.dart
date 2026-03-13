import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/models/message_model.dart';

final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  return ChatRepository(FirebaseFirestore.instance);
});

// Stream to listen to live messages for a specific ride
final chatMessagesProvider = StreamProvider.family.autoDispose<List<MessageModel>, String>((ref, rideId) {
  return ref.watch(chatRepositoryProvider).getMessagesStream(rideId);
});

class ChatRepository {
  final FirebaseFirestore _firestore;

  ChatRepository(this._firestore);

  // Send a message
  Future<void> sendMessage(String rideId, MessageModel message) async {
    await _firestore
        .collection('chats')
        .doc(rideId)
        .collection('messages')
        .doc(message.messageId)
        .set(message.toJson());
  }

  // Stream messages ordered by time
  Stream<List<MessageModel>> getMessagesStream(String rideId) {
    return _firestore
        .collection('chats')
        .doc(rideId)
        .collection('messages')
        .orderBy('timestamp', descending: true) // Order newest first
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => MessageModel.fromJson(doc.data())).toList();
    });
  }
}