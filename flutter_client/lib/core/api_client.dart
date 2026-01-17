import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import 'package:ats_integration_demo/core/backend.dart';
import 'package:ats_integration_demo/models/application.dart';
import 'package:ats_integration_demo/models/ats_provider.dart';
import 'package:ats_integration_demo/models/candidate.dart';
import 'package:ats_integration_demo/models/event.dart';
import 'package:ats_integration_demo/models/job.dart';
import 'package:ats_integration_demo/providers/connection_provider.dart';

class ApiClient {
  ApiClient(this.ref);

  final Ref ref;

  String? get _cid => ref.read(connectionProvider).connectionId;

  Map<String, String> _headers() {
    final cid = _cid;
    return {
      'content-type': 'application/json',
      if (cid != null) 'x-connection-id': cid,
    };
  }

  Future<List<AtsProviderModel>> listProviders() async {
    final r = await http.get(Uri.parse('$backendBaseUrl/api/providers'));
    final data = jsonDecode(r.body) as Map<String, dynamic>;
    final list = (data['providers'] as List?) ?? [];
    return list
        .map((e) => AtsProviderModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<({String authUrl, String state})> startConnection({
    required String providerId,
  }) async {
    final r = await http.post(
      Uri.parse('$backendBaseUrl/api/connections/start'),
      headers: {'content-type': 'application/json'},
      body: jsonEncode({
        'provider': providerId,
        'redirectUri': 'demo://callback',
      }),
    );
    final data = jsonDecode(r.body) as Map<String, dynamic>;
    return (
      authUrl: data['authUrl'] as String,
      state: data['state'] as String,
    );
  }

  Future<String> completeCallback({
    required String providerId,
    required String code,
  }) async {
    final r = await http.post(
      Uri.parse('$backendBaseUrl/api/connections/callback'),
      headers: {'content-type': 'application/json'},
      body: jsonEncode({
        'provider': providerId,
        'code': code,
      }),
    );
    if (r.statusCode != 200) throw Exception('Callback failed: ${r.body}');
    final data = jsonDecode(r.body) as Map<String, dynamic>;
    return (data['connectionId'] ?? '').toString();
  }

  Future<String> connectWithApiKey({
    required String providerId,
    required String apiKey,
  }) async {
    final r = await http.post(
      Uri.parse('$backendBaseUrl/api/connections/api-token'),
      headers: {'content-type': 'application/json'},
      body: jsonEncode({'provider': providerId, 'apiToken': apiKey}),
    );
    if (r.statusCode != 200) {
      throw Exception('API token connect failed: ${r.body}');
    }
    final data = jsonDecode(r.body) as Map<String, dynamic>;
    return (data['connectionId'] ?? '').toString();
  }

  Future<List<JobModel>> syncJobs() async {
    final r = await http.get(
      Uri.parse('$backendBaseUrl/api/sync/jobs'),
      headers: _headers(),
    );
    if (r.statusCode != 200) throw Exception('Sync jobs failed: ${r.body}');
    final data = jsonDecode(r.body) as Map<String, dynamic>;
    final list = (data['jobs'] as List?) ?? [];
    return list
        .map((e) => JobModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<CandidateModel>> syncCandidates() async {
    final r = await http.get(
      Uri.parse('$backendBaseUrl/api/sync/candidates'),
      headers: _headers(),
    );
    if (r.statusCode != 200) {
      throw Exception('Sync candidates failed: ${r.body}');
    }
    final data = jsonDecode(r.body) as Map<String, dynamic>;
    final list = (data['candidates'] as List?) ?? [];
    return list
        .map((e) => CandidateModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> updateCandidateStage({
    required String candidateId,
    required String stage,
  }) async {
    final r = await http.post(
      Uri.parse('$backendBaseUrl/api/push/candidate-stage'),
      headers: _headers(),
      body: jsonEncode({'candidateId': candidateId, 'stage': stage}),
    );
    if (r.statusCode != 200) throw Exception('Update stage failed: ${r.body}');
  }

  Future<List<EventModel>> fetchEvents() async {
    final r = await http.get(
      Uri.parse('$backendBaseUrl/api/events'),
      headers: _headers(),
    );
    if (r.statusCode != 200) throw Exception('Fetch events failed: ${r.body}');
    final data = jsonDecode(r.body) as Map<String, dynamic>;
    final list = (data['events'] as List?) ?? [];
    return list
        .map((e) => EventModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<ApplicationModel>> fetchApplicationsForJob(String jobId) async {
    final r = await http.get(
      Uri.parse('$backendBaseUrl/api/sync/applications?jobId=$jobId'),
      headers: _headers(),
    );
    if (r.statusCode != 200) {
      throw Exception('Fetch applications failed: ${r.body}');
    }
    final data = jsonDecode(r.body) as Map<String, dynamic>;
    final list = (data['applications'] as List?) ?? [];
    return list
        .map((e) => ApplicationModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<ApplicationModel>> fetchApplicationsForCandidate(
    String candidateId,
  ) async {
    final r = await http.get(
      Uri.parse(
        '$backendBaseUrl/api/sync/candidate-applications?candidateId=$candidateId',
      ),
      headers: _headers(),
    );
    if (r.statusCode != 200) {
      throw Exception('Fetch candidate apps failed: ${r.body}');
    }
    final data = jsonDecode(r.body) as Map<String, dynamic>;
    final list = (data['applications'] as List?) ?? [];
    return list
        .map((e) => ApplicationModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> createJob({
    required String title,
    required String department,
    required String location,
  }) async {
    final r = await http.post(
      Uri.parse('$backendBaseUrl/api/push/job'),
      headers: _headers(),
      body: jsonEncode({
        'title': title,
        'department': department,
        'location': location,
      }),
    );
    if (r.statusCode != 200) throw Exception('Create job failed: ${r.body}');
  }

  Future<void> applyForJob({
    required String jobId,
    required String name,
    required String email,
  }) async {
    final r = await http.post(
      Uri.parse('$backendBaseUrl/api/push/apply'),
      headers: _headers(),
      body: jsonEncode({
        'jobId': jobId,
        'candidate': {'name': name, 'email': email}
      }),
    );
    if (r.statusCode != 200) throw Exception('Apply failed: ${r.body}');
  }
}

final apiClientProvider = Provider<ApiClient>((ref) => ApiClient(ref));
