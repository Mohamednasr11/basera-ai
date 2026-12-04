import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  final String message;

  const Failure(this.message);

  @override
  List<Object?> get props => [message];
}

class ServerFailure extends Failure {
  const ServerFailure([super.message = 'تعذر تحميل البيانات من الخادم، يرجى المحاولة لاحقاً']);
}

class CacheFailure extends Failure {
  const CacheFailure([super.message = 'فشل قراءة البيانات المحلية المحفوظة']);
}

class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'تعذر الاتصال بالشبكة. يرجى التحقق من اتصال الإنترنت']);
}

class InvalidCredentialsFailure extends Failure {
  const InvalidCredentialsFailure([super.message = 'اسم المستخدم أو كلمة المرور غير صحيحة']);
}

class EmailAlreadyInUseFailure extends Failure {
  const EmailAlreadyInUseFailure([super.message = 'البريد الإلكتروني مستخدم بالفعل']);
}

class WeakPasswordFailure extends Failure {
  const WeakPasswordFailure([super.message = 'كلمة المرور ضعيفة للغاية. يرجى إدخال 6 أحرف على الأقل']);
}

class TimeoutFailure extends Failure {
  const TimeoutFailure([super.message = 'انتهت مهلة الاتصال بالخادم. يرجى المحاولة لاحقاً']);
}

class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure([super.message = 'انتهت الجلسة أو تعذر التحقق من الهوية. يرجى تسجيل الدخول مجدداً']);
}

Failure mapDioExceptionToFailure(dynamic exception) {
  if (exception is DioException) {
    final status = exception.response?.statusCode;
    if (status == 401) {
      return const UnauthorizedFailure();
    }
    if (exception.type == DioExceptionType.connectionTimeout ||
        exception.type == DioExceptionType.receiveTimeout ||
        exception.type == DioExceptionType.sendTimeout) {
      return const TimeoutFailure();
    }
    if (exception.type == DioExceptionType.connectionError) {
      return const NetworkFailure();
    }
    return const ServerFailure();
  }
  return ServerFailure(exception?.toString() ?? 'حدث خطأ غير متوقع');
}
