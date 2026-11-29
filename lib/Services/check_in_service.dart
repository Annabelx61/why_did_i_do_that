
import 'package:cloud_firestore/cloud_firestore.dart';
import 'check_in.dart';

class CheckInService {
  final CollectionReference<Map<String, dynamic>> _checkIns =
      FirebaseFirestore.instance.collection('checkIns');

  // Save a check-in to Firestore.
  Future<void> saveCheckIn(CheckIn checkIn) async {
    await _checkIns.add(checkIn.toMap());
  }

  // Get all check-ins and listen for changes.
  Stream<List<CheckIn>> getCheckIns() {
    return _checkIns.snapshots().map((snapshot) {
      final checkIns = snapshot.docs.map((doc) {
        return CheckIn.fromMap(doc.data());
      }).toList();

      checkIns.sort(
        (a, b) => b.dateTime.compareTo(a.dateTime),
      );

      return checkIns;
    });
  }
}
