import 'package:dio/dio.dart';
import 'exceptions.dart';
import 'failures.dart';

class ErrorHandler {
  static Failure handleException(Exception exception) {
    if (exception is ServerException) {
      return ServerFailure(exception.message ?? 'خطأ في الخادم');
    } else if (exception is NetworkException) {
      return const NetworkFailure();
    } else if (exception is CacheException) {
      return const CacheFailure();
    } else if (exception is DioException) {
      switch (exception.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return const NetworkFailure('انتهت مهلة الاتصال بالخادم');
        case DioExceptionType.badResponse:
          return ServerFailure('خطأ في الاستجابة (${exception.response?.statusCode})');
        case DioExceptionType.connectionError:
          return const NetworkFailure('تعذر الاتصال بالخادم');
        default:
          return const ServerFailure('حدث خطأ غير متوقع');
      }
    }
    return const ServerFailure('حدث خطأ غير معروف');
  }
}
