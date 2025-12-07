import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/package.dart';

class ApiService {
  static const String baseUrl = "http://127.0.0.1:8001";

  Future<Map<String, dynamic>> login(String username, String password) async {
    final url = Uri.parse("$baseUrl/login");

    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "username": username.trim(),
        "password": password.trim(),
      }),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      return {
        "success": false,
        "message": "Error de servidor (${response.statusCode})",
      };
    }
  }

  Future<List<Package>> getPackages(int agentId) async {
    final url = Uri.parse("$baseUrl/packages/assigned?agent_id=$agentId");
    final resp = await http.get(url);

    if (resp.statusCode == 200) {
      final data = jsonDecode(resp.body) as List<dynamic>;
      return data.map((e) => Package.fromJson(e as Map<String, dynamic>)).toList();
    } else {
      throw Exception("Error al obtener paquetes: ${resp.statusCode}");
    }
  }

  Future<bool> registerDelivery({
    required int packageId,
    required int agentId,
    required double latitude,
    required double longitude,
    required List<int> imageBytes,
    required String filename,
  }) async {
    final url = Uri.parse("$baseUrl/deliveries");

    final request = http.MultipartRequest("POST", url);
    request.fields["package_id"] = packageId.toString();
    request.fields["agent_id"] = agentId.toString();
    request.fields["latitude"] = latitude.toString();
    request.fields["longitude"] = longitude.toString();

    request.files.add(
      http.MultipartFile.fromBytes(
        "photo",
        imageBytes,
        filename: filename,
      ),
    );

    final streamed = await request.send();
    final resp = await http.Response.fromStream(streamed);

    if (resp.statusCode == 200) {
      final data = jsonDecode(resp.body) as Map<String, dynamic>;
      return data["success"] == true;
    } else {
      return false;
    }
  }
}
