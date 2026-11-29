import 'dart:io';

class ApiConstants {
  static String get baseUrl {
    if (Platform.isAndroid) {
      return 'http://10.0.2.2:8000';
    }
    return 'http://localhost:8000';
  }

  // Auth & Meta
  static const String meta = '/api/v1/meta';

  // Projects CRUD, Data Quality, Analysis & Reports
  static const String projects = '/api/v1/projects';
  static const String dataQuality = '/api/v1/data-quality';

  // Legacy Endpoints
  static const String predict = '/api/v1/predict';
  static const String readiness = '/api/v1/readiness';
  static const String insights = '/api/v1/insights';
  static const String mentors = '/api/v1/mentors';
  static const String matchMentors = '/api/v1/mentors/match';
}
