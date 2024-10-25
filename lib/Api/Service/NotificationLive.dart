import 'package:http/http.dart' as http;
import 'package:escuchamos_flutter/Constants/Constants.dart';
import 'dart:convert';
import 'dart:async';
import 'dart:io';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter/foundation.dart';

final ValueNotifier<int> notification = ValueNotifier<int>(0);
final _storage = FlutterSecureStorage();

class NotificationService {
  Future<void> fetchNotifications() async {
    var id = await _storage.read(key: 'user') ?? '0';
    var uri = Uri.parse('${ApiUrl.baseUrl}notifications/$id/');

    while (true) {
      try {
        var response = await http.Client().send(http.Request('GET', uri));
        if (response.statusCode == 200) {
          response.stream.transform(utf8.decoder).listen((data) {
            if (data.startsWith('data: ')) {
              data = data.substring(6);
            }
            _processData(jsonDecode(data.replaceAll("'", '"')));
          }).onDone(() {
            // Intentar reconectar si la transmisión se cierra
            Future.delayed(Duration(seconds: 1), fetchNotifications);
          });
          break; // Exit the loop if connection is successful
        } else {
          print('Response error: ${response.statusCode}');
        }
      } on SocketException catch (e) {
        print('Error de conexión a tiempo real: $e');
      } catch (e) {
        print('Error a tiempo real: $e');
      }

      // Wait for 15 seconds before retrying
      await Future.delayed(Duration(seconds: 15));
    }
  }

  void _processData(Map<String, dynamic> jsonData) {
    try {
      notification.value = jsonData['notifications']; // Notifica el cambio
    } catch (e) {
      print('Error al procesar los datos: $e');
    }
  }
}
