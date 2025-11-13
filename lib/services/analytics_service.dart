import 'dart:convert';
import 'package:http/http.dart' as http;

class AnalyticsService {
  final String measurementId; // GA4 Measurement ID
  final String apiSecret;     // GA4 API Secret (from GA4 Data Streams)

  AnalyticsService({required this.measurementId, required this.apiSecret});

  Future<void> sendEvent(String clientId, String eventName,
      {Map<String, dynamic>? params}) async {
    final url =
        'https://www.google-analytics.com/mp/collect?measurement_id=$measurementId&api_secret=$apiSecret';

    final body = {
      'client_id': clientId,
      'events': [
        {'name': eventName, 'params': params ?? {}}
      ]
    };

    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );

      if (response.statusCode == 204) {
        print('Event sent: $eventName');
      } else {
        print(
            'Failed to send event: ${response.statusCode}, ${response.body}');
      }
    } catch (e) {
      print('Error sending event: $e');
    }
  }
}