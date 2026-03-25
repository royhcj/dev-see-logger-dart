import 'dart:convert';

import 'package:http/http.dart' as http;

import 'dev_see_logger_configuration.dart';
import 'log_event.dart';

abstract interface class LogTransporting {
  Future<void> send({required LogEvent event});
}

class LogTransportRequest {
  const LogTransportRequest({
    required this.uri,
    required this.method,
    required this.headers,
    required this.bodyBytes,
  });

  final Uri uri;
  final String method;
  final Map<String, String> headers;
  final List<int> bodyBytes;
}

class LogTransport implements LogTransporting {
  LogTransport({
    required this.configuration,
    http.Client? client,
    JsonEncoder? encoder,
  })  : _client = client ?? http.Client(),
        _encoder = encoder ?? const JsonEncoder();

  final DevSeeLoggerConfiguration configuration;
  final http.Client _client;
  final JsonEncoder _encoder;

  @override
  Future<void> send({required LogEvent event}) async {
    final request = makeRequest(event: event);
    final response = await _client.post(
      request.uri,
      headers: request.headers,
      body: request.bodyBytes,
    );
    assert(() {
      print('DevSee logs status=${response.statusCode} body=${response.body}');
      return true;
    }());
  }

  LogTransportRequest makeRequest({required LogEvent event}) {
    final payload = _encoder.convert(event.toJson());
    return LogTransportRequest(
      uri: configuration.resolvedLogsUri,
      method: 'POST',
      headers: const {'Content-Type': 'application/json'},
      bodyBytes: utf8.encode(payload),
    );
  }
}
