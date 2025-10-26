import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class AuthService {
  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;

  Future<UserModel?> login(String email, String password) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    final userDoc =
    await _firestore.collection('users').doc(credential.user!.uid).get();
    if (!userDoc.exists) return null;
    return UserModel.fromMap(userDoc.data()!);
  }

  Future<UserModel?> register(
      String email, String password, String role) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = UserModel(
      uid: credential.user!.uid,
      email: email,
      role: role,
      approved: role == "Member" ? false : true, // Needs approval if Member
    );
    await _firestore.collection('users').doc(user.uid).set(user.toMap());
    return user;
  }

  Future<void> logout() async {
    await _auth.signOut();
  }
}
