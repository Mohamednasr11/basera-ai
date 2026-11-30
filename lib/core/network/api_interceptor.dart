import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ApiInterceptor extends Interceptor {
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
        options.headers['Authorization'] = 'Bearer ${token ?? currentUser.uid}';
        options.headers['X-Guest-ID'] = currentUser.uid;
      } catch (_) {
        options.headers['X-Guest-ID'] = currentUser.uid;
        options.headers['Authorization'] = 'Bearer ${currentUser.uid}';
      }
    }

    super.onRequest(options, handler);
  }
}
