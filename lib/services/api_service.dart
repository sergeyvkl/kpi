import 'dart:convert';
import 'dart:developer';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'https://api.dev.kpi-drive.ru/_api';
  static const String token = '5c3964b8e3ee4755f2cc0febb851e2f8';
  static const int userId = 40;

  Future<List<Map<String, dynamic>>> fetchTasks() async {
    try {
      final uri = Uri.parse('$baseUrl/indicators/get_mo_indicators');
      
      final request = http.MultipartRequest('POST', uri);
      request.headers['Authorization'] = 'Bearer $token';
      
      request.fields['period_start'] = '2026-04-01';
      request.fields['period_end'] = '2026-04-30';
      request.fields['period_key'] = 'month';
      request.fields['requested_mo_id'] = '42';
      request.fields['behaviour_key'] = 'task,kpi_task';
      request.fields['with_result'] = 'false';
      request.fields['response_fields'] = 'name,indicator_to_mo_id,parent_id,order';
      request.fields['auth_user_id'] = userId.toString();

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        
        if (decoded['STATUS'] == 'OK' && decoded['DATA'] != null) {
          // Данные в DATA['rows']
          final rows = decoded['DATA']['rows'] as List? ?? [];
          return List<Map<String, dynamic>>.from(rows);
        }
        
        return [];
      } else {
        throw Exception('Ошибка HTTP: ${response.statusCode}');
      }
    } catch (e) {
      log('Ошибка в fetchTasks: $e');
      rethrow;
    }
  }

  Future<void> saveTaskField({
    required int taskId,
    required int parentId,
    required int order,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl/indicators/save_indicator_instance_field');
      
      final request = http.MultipartRequest('POST', uri);
      request.headers['Authorization'] = 'Bearer $token';
      
      request.fields['period_start'] = '2026-04-01';
      request.fields['period_end'] = '2026-04-30';
      request.fields['period_key'] = 'month';
      request.fields['indicator_to_mo_id'] = taskId.toString();
      request.fields['auth_user_id'] = userId.toString();
      
      // Повторяющиеся ключи через files
      request.files.add(http.MultipartFile.fromString('field_name', 'parent_id'));
      request.files.add(http.MultipartFile.fromString('field_value', parentId.toString()));
      request.files.add(http.MultipartFile.fromString('field_name', 'order'));
      request.files.add(http.MultipartFile.fromString('field_value', order.toString()));

      log('Сохранение задачи $taskId: parent=$parentId, order=$order');

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      log('Статус сохранения: ${response.statusCode}');
      log('Ответ: ${response.body}');

      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        if (decoded['STATUS'] != 'OK') {
          log('Предупреждение: ${decoded['MESSAGES']}');
        }
      } else {
        throw Exception('Ошибка HTTP: ${response.statusCode}');
      }
    } catch (e) {
      log('Ошибка в saveTaskField: $e');
      rethrow;
    }
  }
}