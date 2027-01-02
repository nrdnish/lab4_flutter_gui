import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class BookingService {
  static CollectionReference<Map<String, dynamic>> get _bookings =>
      FirebaseFirestore.instance
          .collection('users')
          .doc(FirebaseAuth.instance.currentUser!.uid)
          .collection('bookings');

  static Future<void> add(Map<String, dynamic> ticket) => _bookings.add({
    'passenger': 'Flutter DB',
    'from': ticket['from']['code'],
    'to': ticket['to']['code'],
    'date': ticket['date'],
    'departure_time': ticket['departure_time'],
    'createdAt': FieldValue.serverTimestamp(),
  });

  static Stream<QuerySnapshot<Map<String, dynamic>>> watch() =>
      _bookings.orderBy('createdAt', descending: true).snapshots();

  static Future<void> update(String id, String passenger) =>
      _bookings.doc(id).update({'passenger': passenger});

  static Future<void> delete(String id) => _bookings.doc(id).delete();
}