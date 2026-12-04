import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ApiInterceptor extends Interceptor {
  final Dio? dio;

  ApiInterceptor({this.dio});

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    options.headers['Content-Type'] = 'application/json';
    options.headers['Accept'] = 'application/json';
    options.headers['X-Lang'] = 'ar';
    options.headers['Bypass-Tunnel-Remainder'] = 'true';

    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser != null) {
      try {
        final token = await currentUser.getIdToken();
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
      } catch (_) {}
    }

    super.onRequest(options, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final response = err.response;
    final is401 = response?.statusCode == 401;
    final isRetry = err.requestOptions.extra['is_retry'] == true;

    if (is401) {
      if (!isRetry) {
        final currentUser = FirebaseAuth.instance.currentUser;
        if (currentUser != null) {
          try {
            final newToken = await currentUser.getIdToken(true);
            if (newToken != null && newToken.isNotEmpty && dio != null) {
              final retryOptions = err.requestOptions;
              retryOptions.headers['Authorization'] = 'Bearer $newToken';
              retryOptions.extra['is_retry'] = true;

              final cloneReq = await dio!.fetch(retryOptions);
              return handler.resolve(cloneReq);
            }
          } catch (_) {
            await FirebaseAuth.instance.signOut();
          }
        }
      } else {
        final data = response?.data;
        final isAuthError = data is Map && (data['error'] == 'unauthorized' || data['detail']?['error'] == 'unauthorized');
        if (isAuthError) {
          await FirebaseAuth.instance.signOut();
        }
      }
    }

    super.onError(err, handler);
  }
}
