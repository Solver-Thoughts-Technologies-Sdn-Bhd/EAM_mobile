import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/utils/preference_manager.dart';
import 'package:intl/intl.dart';

import '../../2_workorder/domain/entities/workorder.dart';

class WorkOrderStatusUpdateApi {

  static const String baseURL = "https://demoapi.orienseam.com/api";

  // Update Status Method
  static Future<String> updateWorkOrderStatus(String id, String status) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? bearerToken = prefs.getString('bearer_token');
    if (bearerToken == null) {
      throw Exception('Bearer token not found.');
    }
    print(id);
    print("statusdsdsds${status}");
    final response = await http.put(
      Uri.parse('https://demoapi.orienseam.com/api/workorder/updatestatus'),
      headers: <String, String>{
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $bearerToken',
      },
      body: jsonEncode(<String, dynamic>{
        'id': id,
        "status": status,
        "notes": "Test",
        "reasontoCancel": "string",
        "currentReading": 0
      }),
    );

    if (response.statusCode == 200) {
      dynamic body = jsonDecode(response.body);
      return body["message"];
    } else {
      throw Exception('Failed to update WorkOrder.');
    }
  }

  /// Enhanced method - Update task status with additional data support
  static Future<String> updateWorkOrderTaskStatus({
    required String taskId,
    required String status,
    required String workOrderId,
    required int currentReading,
    required String meterId,
    Map<String, dynamic>? additionalData,
  }) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? bearerToken = prefs.getString('bearer_token');

    if (bearerToken == null) {
      throw Exception('Bearer token not found.');
    }

    // Build the base request body
    Map<String, dynamic> taskData = {
      'id': taskId,
      'taskStatus': status,
    };

    // Add additional data if provided (for different task types)
    // This includes: textValue, numberValue, selectedChoices, multipleChoice, currentReading
    if (additionalData != null && additionalData.isNotEmpty) {
      taskData.addAll(additionalData);
    }

    List<Map<String, dynamic>> body = [taskData];

    DateTime currentDateTime = DateTime.now();
    String formattedDateTime =
    DateFormat('yyyy-MM-dd – kk:mm').format(currentDateTime);

    print("Updating task: ${jsonEncode(body)}");

    try {
      final response = await http.post(
        Uri.parse('$baseURL/workordertask/bulkstatusupdate'),
        headers: <String, String>{
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $bearerToken',
        },
        body: jsonEncode(body),
      );

      print("Response status: ${response.statusCode}");
      print("Response body: ${response.body}");

      if (response.statusCode == 200) {
        dynamic responseBody = jsonDecode(response.body);
        return responseBody["message"] ?? "Task updated successfully";
      } else if (response.statusCode == 204) {
        // No content response - still successful
        return "Task updated successfully";
      } else {
        print("Error response: ${response.body}");
        throw Exception('Failed to update task. Status: ${response.statusCode}');
      }
    } catch (e) {
      print("Exception during API call: $e");
      rethrow;
    }
  }

  /// Update multiple tasks at once
  static Future<String> updateMultipleTasksBulk(
      List<Map<String, dynamic>> tasks,
      ) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? bearerToken = prefs.getString('bearer_token');

    if (bearerToken == null) {
      throw Exception('Bearer token not found.');
    }

    print("Updating multiple tasks: ${jsonEncode(tasks)}");

    try {
      final response = await http.post(
        Uri.parse('$baseURL/workordertask/bulkstatusupdate'),
        headers: <String, String>{
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $bearerToken',
        },
        body: jsonEncode(tasks),
      );

      print("Response status: ${response.statusCode}");
      print("Response body: ${response.body}");

      if (response.statusCode == 200) {
        dynamic responseBody = jsonDecode(response.body);
        return responseBody["message"] ?? "Tasks updated successfully";
      } else if (response.statusCode == 204) {
        return "Tasks updated successfully";
      } else {
        print("Error response: ${response.body}");
        throw Exception(
            'Failed to update tasks. Status: ${response.statusCode}');
      }
    } catch (e) {
      print("Exception during API call: $e");
      rethrow;
    }
  }
  static Future<String> updateWorkOrder(
      String id, String status, String assetId) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? bearerToken = prefs.getString('bearer_token');


    if (bearerToken == null) {
      throw Exception('Bearer token not found.');
    }

    Map<String, dynamic> body = {
      'id': id,
      'workedHours': status,
      'assetId': assetId
    };

    final response = await http.put(
      Uri.parse('$baseURL/workorder/update'),
      headers: <String, String>{
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $bearerToken',
      },
      body: jsonEncode(body),
    );

    if (response.statusCode == 200) {
      dynamic body = jsonDecode(response.body);
      return body["message"];
    } else {
      print(response.body);
      throw Exception('Failed to update WorkOrder.');
    }
  }

  static Future<List<Map<String, dynamic>>> getFavorite() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? bearerToken = prefs.getString('bearer_token');


    if (bearerToken == null) {
      throw Exception('Bearer token not found.');
    }

    final response = await http.get(
      Uri.parse('$baseURL/workorder/getwolistbyisfavourite'),
      headers: <String, String>{
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $bearerToken',
      },
    );

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      if (body["result"] != null && body["result"] is List) {
        return List<Map<String, dynamic>>.from(body["result"]);
      } else {
        throw Exception('No work orders found');
      }
    } else {
      print('Error response: ${response.body}');
      throw Exception('Failed to fetch favorite work orders.');
    }
  }

  static Future<String> saveWorkOrder(
      String id, bool status, String assetId) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? bearerToken = prefs.getString('bearer_token');

    if (bearerToken == null) {
      throw Exception('Bearer token not found.');
    }

    Map<String, dynamic> body = {
      'id': id,
      'isFavouriteWO': status,
      'assetId': assetId
    };

    final response = await http.put(
      Uri.parse('$baseURL/workorder/update'),
      headers: <String, String>{
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $bearerToken',
      },
      body: jsonEncode(body),
    );
    print("isSelectedData${response.statusCode}");

    if (response.statusCode == 200) {
      dynamic body = jsonDecode(response.body);
      return body["message"];
    } else {
      print(response.body);
      throw Exception('Failed to update WorkOrder.');
    }
  }

  // static Future<String> createworkorderdoc(String id, File file) async {
  //   final SharedPreferences prefs = await SharedPreferences.getInstance();
  //   final String? bearerToken = prefs.getString('bearer_token');
  //   String baseURL = "https://demoapi.orienseam.com/api";
  //
  //   if (bearerToken == null) {
  //     throw Exception('Bearer token not found.');
  //   }
  //
  //   // Convert file to Base64
  //   List<int> fileBytes = await file.readAsBytes();
  //   String base64File = base64Encode(fileBytes);
  //
  //   final response = await http.put(
  //     Uri.parse('$baseURL/workorder/uploaddocument'),
  //     headers: <String, String>{
  //       'Content-Type': 'application/json',
  //       'Authorization': 'Bearer $bearerToken',
  //     },
  //     body: jsonEncode(<String, dynamic>{
  //       'id': id,
  //       "documentName": file.path.split('/').last, // Extracting filename
  //       "documentData": base64File, // Sending Base64 data
  //       "documentcategory": "TechnicalSpecification",
  //       "documenttype": "Image"
  //     }),
  //   );
  //
  //   if (response.statusCode == 200) {
  //     dynamic body = jsonDecode(response.body);
  //     return body["message"];
  //   } else {
  //     throw Exception('Failed to update document.');
  //   }
  // }

  static Future<String> createworkorderdoc(String id, File file) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? bearerToken = prefs.getString('bearer_token');

    if (bearerToken == null) {
      throw Exception('Bearer token not found.');
    }

    // Convert file to Base64
    List<int> fileBytes = await file.readAsBytes();
    String base64File = base64Encode(fileBytes);

    // Determine file type based on extension
    String fileName = file.path.split('/').last;
    String fileExtension = fileName.split('.').last.toLowerCase();
    String documentType = (fileExtension == "pdf") ? "PDF" : "Image";

    final response = await http.post(
      Uri.parse('$baseURL/workorder/uploaddocument'),
      headers: <String, String>{
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $bearerToken',
      },
      body: jsonEncode(<String, dynamic>{
        "workOrderId": id,
        "documentName": fileName, // Extracting filename
        "documentData": base64File, // Sending Base64 data
        "documentcategory": "TechnicalSpecification",
        "documenttype": documentType // Dynamic document type
      }),
    );

    if (response.statusCode == 200) {
      dynamic body = jsonDecode(response.body);
      return body["message"];
    } else {
      throw Exception('Failed to update document: ${response.body}');
    }
  }



}

