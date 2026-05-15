import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

class AuthService {
  FirebaseAuth get _auth => FirebaseAuth.instance;

  // Stream to listen to auth state changes
  Stream<User?> get user {
    if (Firebase.apps.isEmpty) return Stream.value(null);
    return _auth.authStateChanges();
  }

  // Sign in with email & password
  Future<User?> signInWithEmail(String email, String password) async {
    if (Firebase.apps.isEmpty) return null;
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return result.user;
    } catch (e) {
      print("Error signing in: \$e");
      rethrow;
    }
  }

  // Register with email, password, and name
  Future<User?> registerWithEmail(String name, String email, String password) async {
    if (Firebase.apps.isEmpty) return null;
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      if (result.user != null) {
        await result.user!.updateDisplayName(name);
        await result.user!.reload();
      }
      return result.user;
    } catch (e) {
      print("Error registering: \$e");
      rethrow;
    }
  }

  // Sign out
  Future<void> signOut() async {
    if (Firebase.apps.isEmpty) return;
    try {
      return await _auth.signOut();
    } catch (e) {
      print("Error signing out: \$e");
      rethrow;
    }
  }
}
