import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;

  AuthRepositoryImpl({required this.remoteDataSource});

  @override
  Stream<UserEntity?> get authStateChanges => remoteDataSource.authStateChanges;

  @override
  Future<Either<Failure, UserEntity>> loginWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      final user = await remoteDataSource.login(email, password);
      return Right(user);
    } on ServerException catch (e) {
      final msg = e.message ?? 'فشل تسجيل الدخول';
      if (msg.contains('بيانات الدخول غير صحيحة') || msg.contains('غير صحيحة')) {
        return Left(InvalidCredentialsFailure(msg));
      }
      if (msg.contains('تعذر الاتصال بالشبكة')) {
        return Left(NetworkFailure(msg));
      }
      return Left(ServerFailure(msg));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> registerWithEmailAndPassword({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final user = await remoteDataSource.register(name, email, password);
      return Right(user);
    } on ServerException catch (e) {
      final msg = e.message ?? 'فشل إنشاء الحساب';
      if (msg.contains('مسجل بالفعل')) {
        return Left(EmailAlreadyInUseFailure(msg));
      }
      if (msg.contains('كلمة المرور ضعيفة')) {
        return Left(WeakPasswordFailure(msg));
      }
      if (msg.contains('تعذر الاتصال بالشبكة')) {
        return Left(NetworkFailure(msg));
      }
      return Left(ServerFailure(msg));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      await remoteDataSource.logout();
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
