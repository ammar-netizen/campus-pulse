/// Campus Pulse In-House Web Service (Node.js + Express on Render)
///
/// Replace [baseUrl] with your team's deployed Render URL once ready, and
/// add the `http` package (`flutter pub add http`) to perform live network calls.
class CampusPulseApiConfig {
  static const String baseUrl = 'https://campus-pulse-api.onrender.com/api';

  // REST Endpoints handled by the Campus Pulse in-house web service:
  static String get eventsEndpoint => '$baseUrl/events';
  static String get topEventsEndpoint => '$baseUrl/events/top';
  static String meritPlanEndpoint(String studentUid) =>
      '$baseUrl/merit-plan/$studentUid';
  static String get calculateMeritEndpoint => '$baseUrl/merit/calculate';

  /// Local fallback matching the server merit points table.
  static int calculateMeritByLevel(String level) {
    switch (level.toLowerCase()) {
      case 'national':
        return 15;
      case 'university':
        return 10;
      case 'faculty':
      default:
        return 5;
    }
  }
}
