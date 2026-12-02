import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  final String message;

  const Failure(this.message);

  @override
  List<Object?> get props => [message];
}

class ServerFailure extends Failure {
  const ServerFailure([super.message = 'فشل الاتصال بالخادم. يرجى المحاولة لاحقاً']);
}

class CacheFailure extends Failure {
  const CacheFailure([super.message = 'فشل قراءة البيانات المحلية المحفوظة']);
}

class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'يرجى التأكد من الاتصال بالإنترنت']);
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
