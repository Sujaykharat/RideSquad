import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:ridesquad/features/auth/models/user_model.dart';
import 'dart:developer' as dev;

class AuthService {
  final FirebaseAuth _auth;
  final GoogleSignIn _googleSignIn;
  final FirebaseFirestore _firestore;

  AuthService(this._auth, this._googleSignIn, this._firestore);

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Future<UserModel?> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return null;

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final UserCredential userCredential = await _auth.signInWithCredential(credential);
      final User? user = userCredential.user;

      if (user != null) {
        return await _syncUserToFirestore(user);
      }
      return null;
    } catch (e) {
      dev.log('Google Sign In Error', error: e);
      rethrow;
    }
  }

  Future<UserModel?> _syncUserToFirestore(User user) async {
    final doc = await _firestore.collection('users').doc(user.uid).get();
    
    if (!doc.exists) {
      final newUser = UserModel(
        uid: user.uid,
        name: user.displayName ?? 'Rider',
        email: user.email ?? '',
        photoUrl: user.photoURL ?? '',
      );
      await _firestore.collection('users').doc(user.uid).set(newUser.toMap());
      return newUser;
    } else {
      return UserModel.fromMap(doc.data()!);
    }
  }

  Future<UserModel?> getUserModel(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    if (doc.exists) {
      return UserModel.fromMap(doc.data()!);
    }
    return null;
  }

  Future<void> updateUserActiveSession(String uid, String? sessionId) async {
    await _firestore.collection('users').doc(uid).update({
      'activeSessionId': sessionId,
    });
  }

  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
  }

  Future<void> deleteAccount() async {
    final user = _auth.currentUser;
    if (user == null) return;

    // Delete Firestore data
    await _firestore.collection('users').doc(user.uid).delete();
    
    // Delete Auth account
    await user.delete();
    await _googleSignIn.signOut();
  }
}
