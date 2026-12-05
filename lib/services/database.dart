import 'package:cloud_firestore/cloud_firestore.dart';

class DatabaseService {
  final String? uid;
  DatabaseService({this.uid});

  //collection reference
  final CollectionReference<Map<String, dynamic>> profileCollection =
      FirebaseFirestore.instance.collection('profile');

  Future<void> updateUserData(int age, String name, int phoneNo) async {
    return await profileCollection.doc(uid).set({
      'age': age,
      'name': name,
      'phone_no': phoneNo,
    });
  }

  //get profile stream
  Stream<QuerySnapshot<Map<String, dynamic>>> get profile {
    return profileCollection.snapshots();
  }
}
