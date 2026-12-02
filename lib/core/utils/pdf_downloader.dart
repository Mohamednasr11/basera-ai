import 'dart:io';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import '../constants/api_constants.dart';

class PdfDownloader {
  static Future<bool> downloadAndOpenPdf({
    required String projectId,
    String lang = 'ar',
  }) async {
    try {
      final dio = Dio();
      final currentUser = FirebaseAuth.instance.currentUser;

      final headers = <String, dynamic>{
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'X-Lang': lang,
      };

      if (currentUser != null) {
        try {
          final token = await currentUser.getIdToken();
          headers['Authorization'] = 'Bearer ${token ?? currentUser.uid}';
          headers['X-Guest-ID'] = currentUser.uid;
        } catch (_) {
          headers['X-Guest-ID'] = currentUser.uid;
          headers['Authorization'] = 'Bearer ${currentUser.uid}';
        }
      }

      final url = '${ApiConstants.baseUrl}/api/v1/projects/$projectId/report.pdf?lang=$lang';

      final directory = Platform.isAndroid
          ? (await getExternalStorageDirectory()) ?? (await getApplicationDocumentsDirectory())
          : await getApplicationDocumentsDirectory();

      final filePath = '${directory.path}/bassera_report_$projectId.pdf';

      if (kDebugMode) {
        print('Downloading PDF from: $url to $filePath');
      }

      await dio.download(
        url,
        filePath,
        options: Options(headers: headers),
      );

      final openResult = await OpenFilex.open(filePath);
      return openResult.type == ResultType.done;
    } on DioException catch (e) {
      if (kDebugMode) {
        print('DioException downloading PDF: ${e.response?.statusCode} -> ${e.response?.data}');
      }
      return false;
    } catch (e, stack) {
      if (kDebugMode) {
        print('Error downloading PDF: $e\n$stack');
      }
      return false;
    }
  }
}
