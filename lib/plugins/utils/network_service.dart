import 'dart:convert';
import 'dart:developer';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import '../app_provider.dart';
import '../network_constant.dart' ;
import 'network_util.dart';

final networkHandlerProvider = Provider((ref) {
  final appState = ref.watch(appNotifierProvider);
  return NetworkHandler(
    isConnected: appState.isInternetConnected,
    authToken: appState.authToken,
  );
});

class NetworkHandler {
  final bool isConnected;
  final String? authToken;

  NetworkHandler({required this.isConnected, this.authToken});

  Map<String, String> get _headers {
    final headers = {'Content-Type': 'application/json'};

    if (authToken != null) {
      headers['Authorization'] = 'Bearer $authToken';
    }

    return headers;
  }

  /// General function to handle requests (GET, POST, etc.) with internet and cache checks
  Future<Map<String, dynamic>> _handleRequest({
    required String endpoint,
    required Future<http.Response> Function() request,
  }) async {
    final url = '$baseUrl$endpoint';

    if (!isConnected) {
      log('No internet connection.');
      final cachedData = await NetworkUtils.getCachedResponse(url);
      if (cachedData != null) {
        return await NetworkUtils.handleResponse(cachedData);
      }

      return {'error': 'No internet connection and no cached response.'};
    }

    try {
      final response = await request();
      return await NetworkUtils.handleResponse(response);
    } catch (e) {
      log('$url request failed: $e');
      return {'error': 'Request failed.'};
    }
  }

  /// Perform GET request with caching
  Future<Map<String, dynamic>> getRequest({required String endpoint}) async {
    log('GET /endpoint: $endpoint');

    return await _handleRequest(
      endpoint: endpoint,
      request: () async {
        final response = await http.get(
          Uri.parse('$baseUrl$endpoint'),
          headers: _headers,
        );
        await NetworkUtils.cacheResponse('$baseUrl$endpoint', response);
        return response;
      },
    );
  }

  /// Perform POST request (no caching needed for POST requests)
  Future<Map<String, dynamic>> postRequest({
    required String endpoint,
    required Map<String, dynamic> body,
  }) async {
    log('POST /endpoint: $endpoint');
    return await _handleRequest(
      endpoint: endpoint,
      request: () async {
        final response = await http.post(
          Uri.parse('$baseUrl$endpoint'),
          headers: _headers,
          body: jsonEncode(body),
        );
        return response;
      },
    );
  }

  /// Perform PUT request (no caching needed for PUT requests)
  Future<Map<String, dynamic>> putRequest({
    required String endpoint,
    required Map<String, dynamic> body,
  }) async {
    log('PUT /endpoint: $endpoint');
    return await _handleRequest(
      endpoint: endpoint,
      request: () async {
        final response = await http.put(
          Uri.parse('$baseUrl$endpoint'),
          headers: _headers,
          body: jsonEncode(body),
        );
        return response;
      },
    );
  }

  /// Perform DELETE request (no caching needed for DELETE requests)
  Future<Map<String, dynamic>> deleteRequest({required String endpoint}) async {
    log('DELETE /endpoint: $endpoint');
    return await _handleRequest(
      endpoint: endpoint,
      request: () async {
        final response = await http.delete(
          Uri.parse('$baseUrl$endpoint'),
          headers: _headers,
        );
        return response;
      },
    );
  }

  /// Perform PATCH request (no caching needed for PATCH requests)
  Future<Map<String, dynamic>> patchRequest({
    required String endpoint,
    required Map<String, dynamic> body,
  }) async {
    log('PATCH /endpoint: $endpoint');
    return await _handleRequest(
      endpoint: endpoint,
      request: () async {
        final response = await http.patch(
          Uri.parse('$baseUrl$endpoint'),
          headers: _headers,
          body: jsonEncode(body),
        );
        return response;
      },
    );
  }
}
