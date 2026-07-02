import 'dart:convert';
import 'dart:developer';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  // Set to true for Android emulator, false for physical device.
  static const bool useEmulator = false;

  static const String _deviceBaseUrl = 'http://192.168.100.182:8000';
  static const String _emulatorBaseUrl = 'http://10.0.2.2:8000';

  static String get baseUrl => useEmulator ? _emulatorBaseUrl : _deviceBaseUrl;

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  static Future<int?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('user_id');
  }

  static Future<String?> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_name');
  }

  static Future<bool> login(String email, String password) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/login'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'email': email, 'password': password}),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', data['access_token']);
        await prefs.setInt('user_id', data['user_id']);
        await prefs.setString('user_name', data['name'] ?? 'User');
        return true;
      }
    } catch (e) {
      log('Login error: $e');
    }
    return false;
  }

  static Future<bool> signup(String name, String email, String password) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/signup'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'name': name,
              'email': email,
              'password': password,
            }),
          )
          .timeout(const Duration(seconds: 10));
      return response.statusCode == 200;
    } catch (e) {
      log('Signup error: $e');
    }
    return false;
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('user_id');
    await prefs.remove('user_name');
  }

  static Future<Map<String, dynamic>?> getDashboardSummary() async {
    try {
      final userId = await getUserId();
      final token = await getToken();

      if (userId == null || token == null) return null;

      final response = await http
          .get(
            Uri.parse('$baseUrl/dashboard/$userId'),
            headers: {'Authorization': 'Bearer $token'},
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
    } catch (e) {
      log('Dashboard error: $e');
    }
    return null;
  }

  static Future<List<dynamic>?> getActivities() async {
    try {
      final userId = await getUserId();
      final token = await getToken();
      if (userId == null || token == null) return null;

      final response = await http
          .get(
            Uri.parse('$baseUrl/activities/get/$userId'),
            headers: {'Authorization': 'Bearer $token'},
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
    } catch (e) {
      log('Get activities error: $e');
    }
    return null;
  }

  static Future<bool> addActivity(
    String type,
    int duration,
    double calories,
    int steps,
  ) async {
    try {
      final userId = await getUserId();
      final token = await getToken();
      if (userId == null || token == null) return false;

      final response = await http
          .post(
            Uri.parse('$baseUrl/activities/add?user_id=$userId'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode({
              "activity_type": type,
              "duration_minutes": duration,
              "calories_burned": calories,
              "steps": steps,
            }),
          )
          .timeout(const Duration(seconds: 10));
      return response.statusCode == 200;
    } catch (e) {
      log('Add activity error: $e');
    }
    return false;
  }

  static Future<bool> addActivitiesBatch(List<Map<String, dynamic>> activities) async {
    try {
      if (activities.isEmpty) return true;
      final userId = await getUserId();
      final token = await getToken();
      if (userId == null || token == null) return false;

      for (final activity in activities) {
        final response = await http
            .post(
              Uri.parse('$baseUrl/activities/add?user_id=$userId'),
              headers: {
                'Content-Type': 'application/json',
                'Authorization': 'Bearer $token',
              },
              body: jsonEncode(activity),
            )
            .timeout(const Duration(seconds: 10));

        if (response.statusCode != 200) {
          return false;
        }
      }
      return true;
    } catch (e) {
      log('Batch add activity error: $e');
    }
    return false;
  }

  static Future<bool> deleteActivity(int activityId) async {
    try {
      final userId = await getUserId();
      final token = await getToken();
      if (userId == null || token == null) return false;

      final response = await http
          .delete(
            Uri.parse('$baseUrl/activities/delete/$activityId?user_id=$userId'),
            headers: {
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 10));

      return response.statusCode == 200;
    } catch (e) {
      log('Delete activity error: $e');
    }
    return false;
  }
}
