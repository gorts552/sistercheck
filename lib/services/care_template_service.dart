import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sistercheck/plugins/network_constant.dart' as NetworkConstant;
import '../plugins/network_constant.dart';

class CareTemplate {
  final String id;
  final String userId;
  final String? symptomId;
  final String? riskAssessmentId;
  final Map<String, dynamic> patientData;
  final Map<String, dynamic> prediction;
  final Map<String, dynamic> carePlan;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;

  CareTemplate({
    required this.id,
    required this.userId,
    this.symptomId,
    this.riskAssessmentId,
    required this.patientData,
    required this.prediction,
    required this.carePlan,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  factory CareTemplate.fromJson(Map<String, dynamic> json) {
    return CareTemplate(
      id: json['_id'],
      userId: json['userId'],
      symptomId: json['symptomId'],
      riskAssessmentId: json['riskAssessmentId'],
      patientData: json['patientData'] ?? {},
      prediction: json['prediction'] ?? {},
      carePlan: json['carePlan'] ?? {},
      status: json['status'] ?? 'pending',
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }
}

class CareTemplateService {
  final String baseUrl = NetworkConstant.baseUrl;

  Future<Map<String, dynamic>> createCareTemplate({
    required String token,
    String? symptomId,
    String? riskAssessmentId,
    required Map<String, dynamic> patientData,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/care-template'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'symptomId': symptomId,
          'riskAssessmentId': riskAssessmentId,
          'patientData': patientData,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 201) {
        return {
          'success': true,
          'careTemplate': CareTemplate.fromJson(data['data']['careTemplate']),
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to create care template',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Error: $e',
      };
    }
  }

  Future<Map<String, dynamic>> getCareTemplateById({
    required String token,
    required String templateId,
  }) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/care-template/$templateId'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'careTemplate': CareTemplate.fromJson(data['data']['careTemplate']),
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to get care template',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Error: $e',
      };
    }
  }

  Future<Map<String, dynamic>> getUserLatestCareTemplate({
    required String token,
  }) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/care-template/latest'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'careTemplate': CareTemplate.fromJson(data['data']['careTemplate']),
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'No care template found',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Error: $e',
      };
    }
  }

  Future<Map<String, dynamic>> getUserCareTemplates({
    required String token,
    Map<String, dynamic>? query,
  }) async {
    try {
      String url = '$baseUrl/care-template';
      if (query != null && query.isNotEmpty) {
        final queryString = query.entries
            .map((e) => '${e.key}=${Uri.encodeComponent(e.value.toString())}')
            .join('&');
        url += '?$queryString';
      }

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final careTemplates = (data['data']['data'] as List)
            .map((json) => CareTemplate.fromJson(json))
            .toList();

        return {
          'success': true,
          'careTemplates': careTemplates,
          'pagination': data['data']['pagination'],
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to get care templates',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Error: $e',
      };
    }
  }

  Future<Map<String, dynamic>> getCareTemplatesByStatus({
    required String token,
    required String status,
  }) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/care-template/status/$status'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final careTemplates = (data['data']['careTemplates'] as List)
            .map((json) => CareTemplate.fromJson(json))
            .toList();

        return {
          'success': true,
          'careTemplates': careTemplates,
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to get care templates',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Error: $e',
      };
    }
  }

  Future<Map<String, dynamic>> getCareTemplateStats({
    required String token,
  }) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/care-template/stats'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'stats': data['data']['stats'],
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to get care template stats',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Error: $e',
      };
    }
  }

  Future<Map<String, dynamic>> updateCareTemplate({
    required String token,
    required String templateId,
    required Map<String, dynamic> updateData,
  }) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/care-template/$templateId'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(updateData),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'careTemplate': CareTemplate.fromJson(data['data']['careTemplate']),
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to update care template',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Error: $e',
      };
    }
  }

  Future<Map<String, dynamic>> deleteCareTemplate({
    required String token,
    required String templateId,
  }) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/care-template/$templateId'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': data['message'] ?? 'Care template deleted successfully',
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to delete care template',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Error: $e',
      };
    }
  }
}

// Riverpod provider
final careTemplateServiceProvider = Provider<CareTemplateService>((ref) {
  return CareTemplateService();
}); 