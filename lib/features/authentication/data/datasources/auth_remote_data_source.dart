import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/error/exceptions.dart';
import '../../domain/entities/user_entity.dart';

abstract class AuthRemoteDataSource {
  Stream<UserEntity?> get authStateChanges;
  Future<UserEntity> login(String email, String password);
  Future<UserEntity> register(String name, String email, String password);
  Future<void> logout();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final FirebaseAuth firebaseAuth;

  AuthRemoteDataSourceImpl({FirebaseAuth? firebaseAuth})
      : firebaseAuth = firebaseAuth ?? FirebaseAuth.instance;

  @override
  Stream<UserEntity?> get authStateChanges {
    return firebaseAuth.authStateChanges().map((user) {
      if (user == null) return null;
      return UserEntity(
        uid: user.uid,
        email: user.email ?? '',
        displayName: user.displayName,
      );
    });
  }

  @override
  Future<UserEntity> login(String email, String password) async {
    try {
      final credential = await firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw ServerException(message: 'فشل تسجيل الدخول');
      }
      return UserEntity(
        uid: user.uid,
        email: user.email ?? email,
        displayName: user.displayName,
      );
    } on FirebaseAuthException catch (e) {
      throw ServerException(message: _mapFirebaseAuthException(e));
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<UserEntity> register(String name, String email, String password) async {
    try {
      final credential = await firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw ServerException(message: 'فشل إنشاء الحساب');
      }
      if (name.isNotEmpty) {
        await user.updateDisplayName(name);
      }
      return UserEntity(
        uid: user.uid,
        email: user.email ?? email,
        displayName: name.isNotEmpty ? name : user.displayName,
      );
    } on FirebaseAuthException catch (e) {
      throw ServerException(message: _mapFirebaseAuthException(e));
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<void> logout() async {
    await firebaseAuth.signOut();
  }

  String _mapFirebaseAuthException(FirebaseAuthException e) {
    if (e.message != null && e.message!.contains('CONFIGURATION_NOT_FOUND')) {
      return 'يرجى تفعيل موفر البريد الإلكتروني (Email/Password) في لوحة تحكم Firebase Console';
    }
    switch (e.code) {
      case 'user-not-found':
      case 'invalid-credential':
        return 'لا يوجد حساب بهذا البريد الإلكتروني أو بيانات الدخول غير صحيحة';
      case 'wrong-password':
        return 'كلمة المرور غير صحيحة. يرجى التأكد وإعادة المحاولة';
      case 'email-already-in-use':
        return 'هذا البريد الإلكتروني مسجل بالفعل. يمكنك تسجيل الدخول بدلاً من ذلك';
      case 'weak-password':
        return 'كلمة المرور ضعيفة. يرجى إدخال 6 حروف أو أرقام على الأقل';
      case 'invalid-email':
        return 'البريد الإلكتروني المدخل غير صحيح';
      case 'network-request-failed':
        return 'تعذر الاتصال بالشبكة. يرجى التحقق من اتصال الإنترنت';
      default:
        return e.message ?? 'حدث خطأ في عملية المصادقة';
    }
  }
}
