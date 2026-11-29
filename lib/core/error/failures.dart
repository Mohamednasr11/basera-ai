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
