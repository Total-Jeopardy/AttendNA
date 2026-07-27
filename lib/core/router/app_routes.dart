class AppRoutes {
  static const String home = '/home';
  static const String takeAttendance = '/attendance';
  static const String sessions = '/sessions';
  static const String sessionDetail = '/sessions/:sessionId';
  static const String invigilators = '/invigilators';
  static const String invigilatorDetail = '/invigilators/:invigilatorId';
  static const String settings = '/settings';
  static const String periods = '/periods';
  static const String venues = '/venues';
  static const String export = '/export';
  static const String auditLog = '/audit';

  static String sessionDetailPath(String sessionId) => '/sessions/$sessionId';

  static String invigilatorDetailPath(String invigilatorId) {
    return '/invigilators/$invigilatorId';
  }

  AppRoutes._();
}
