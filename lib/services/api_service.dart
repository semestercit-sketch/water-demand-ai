import 'dart:convert';
import 'package:http/http.dart' as http;

class PredictionResult {
  final bool success;
  final double? predictedWaterDemand;
  final String? unit;
  final String? error;

  PredictionResult({
    required this.success,
    this.predictedWaterDemand,
    this.unit,
    this.error,
  });

  factory PredictionResult.fromJson(Map<String, dynamic> json) {
    return PredictionResult(
      success: json['success'] ?? false,
      predictedWaterDemand: json['predicted_water_demand']?.toDouble(),
      unit: json['unit'],
      error: json['error'],
    );
  }
}

class ApiService {
  // Backend URL - change this if running on a different host
  static const String baseUrl = 'http://127.0.0.1:5000';

  static Future<bool> checkHealth() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/health'),
      ).timeout(const Duration(seconds: 5));

      return response.statusCode == 200;
    } catch (e) {
      print('Health check error: $e');
      return false;
    }
  }

  static Future<PredictionResult> predict({
    required int population,
    required double temperature,
    required double rainfall,
    required double humidity,
    required String day,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/predict'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'population': population,
          'temperature': temperature,
          'rainfall': rainfall,
          'humidity': humidity,
          'day': day,
        }),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200 || response.statusCode == 400 || response.statusCode == 500) {
        final jsonData = jsonDecode(response.body);
        return PredictionResult.fromJson(jsonData);
      } else {
        return PredictionResult(
          success: false,
          error: 'Unexpected server response: ${response.statusCode}',
        );
      }
    } on http.ClientException {
      return PredictionResult(
        success: false,
        error: 'Unable to connect to prediction server. Is the backend running on http://127.0.0.1:5000?',
      );
    } catch (e) {
      return PredictionResult(
        success: false,
        error: 'Error: ${e.toString()}',
      );
    }
  }
}
