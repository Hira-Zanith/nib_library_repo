import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // ចុះឈ្មោះគណនីថ្មី
  Future<UserModel> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    try {
      UserCredential cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      UserModel newUser = UserModel(
        uid: cred.user!.uid,
        fullName: fullName.trim(),
        email: email.trim(),
        role: 'student', // លំនាំដើមជានិស្សិត (អាចប្តូរជា 'admin' ក្នុង Firestore Console)
        createdAt: DateTime.now(),
      );

      await _db.collection('users').doc(newUser.uid).set(newUser.toMap());
      return newUser;
    } on FirebaseAuthException catch (e) {
      throw Exception(_handleAuthError(e));
    }
  }

  // ចូលប្រើប្រាស់គណនី
  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    try {
      UserCredential cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return await getUserData(cred.user!.uid);
    } on FirebaseAuthException catch (e) {
      throw Exception(_handleAuthError(e));
    }
  }

  // ទាញយកព័ត៌មាន User និង Role
  Future<UserModel> getUserData(String uid) async {
    DocumentSnapshot doc = await _db.collection('users').doc(uid).get();
    if (!doc.exists) {
      throw Exception('រកមិនឃើញទិន្នន័យអ្នកប្រើប្រាស់ឡើយ។');
    }
    return UserModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
  }

  // ចាកចេញពីគណនី
  Future<void> signOut() async {
    await _auth.signOut();
  }

  String _handleAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'អ៊ីមែលនេះមិនទាន់បានចុះឈ្មោះទេ។';
      case 'wrong-password':
      case 'invalid-credential':
        return 'អ៊ីមែល ឬពាក្យសម្ងាត់មិនត្រឹមត្រូវ។';
      case 'email-already-in-use':
        return 'អ៊ីមែលនេះត្រូវបានប្រើប្រាស់រួចហើយ។';
      case 'weak-password':
        return 'ពាក្យសម្ងាត់ត្រូវមានយ៉ាងតិច ៦ តួអក្សរ។';
      default:
        return e.message ?? 'មានបញ្ហាក្នុងការតភ្ជាប់គណនី។';
    }
  }
}