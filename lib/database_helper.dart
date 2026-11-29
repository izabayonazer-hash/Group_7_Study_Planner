
import 'package:cloud_firestore/cloud_firestore.dart';

// LOGIC: Handles all database operations for study goals.
class DatabaseHelper {
  // CONNECTION: Connects Flutter to the Firestore goals collection.
  final CollectionReference<Map<String, dynamic>> _goals =
      FirebaseFirestore.instance.collection('goals');

  // LOGIC: Reads all saved study goals from Firebase.
  Future<List<Map<String, dynamic>>> getGoals() async {
    final snapshot = await _goals.get();

    return snapshot.docs.map((doc) {
      return {
        'id': doc.id,
        ...doc.data(),
      };
    }).toList();
  }

  // LOGIC: Adds a new study goal to Firebase.
  Future<String> addGoal(String subject, int hours) async {
    final document = await _goals.add({
      'subject': subject,
      'hours': hours,
      'done': false,
    });

    return document.id;
  }

  // LOGIC: Updates a goal's completion status.
  Future<void> updateGoal(String id, bool done) async {
    await _goals.doc(id).update({
      'done': done,
    });
  }

  // LOGIC: Deletes a study goal from Firebase.
  Future<void> deleteGoal(String id) async {
    await _goals.doc(id).delete();
  }
}
