import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreService {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  FirestoreService({FirebaseFirestore? firestore, FirebaseAuth? auth})
    : _firestore = firestore ?? FirebaseFirestore.instance,
      _auth = auth ?? FirebaseAuth.instance;

  Future<String> createReservation({
    required String guestName,
    required String email,
    required String phone,
    required DateTime checkInDate,
    required String roomType,
    required int pricePerNight,
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('You must be signed in to make a reservation.');
    }

    final document = await _firestore.collection('reservations').add({
      'userId': user.uid,
      'hotelId': 'hotel_001',
      'guestName': guestName,
      'email': email,
      'phone': phone,
      'checkInDate': Timestamp.fromDate(checkInDate),
      'roomType': roomType,
      'pricePerNight': pricePerNight,
      'createdAt': FieldValue.serverTimestamp(),
      'status': 'pending',
    });

    return document.id;
  }
}
