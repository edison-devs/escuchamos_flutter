import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';
import 'dart:io';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:escuchamos_flutter/Constants/Constants.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

final ValueNotifier<int> notification = ValueNotifier<int>(0);
final _storage = FlutterSecureStorage();

class NotificationService {
  Future<void> fetchNotifications() async {
    String? id;
    while (true) {
      id = await _storage.read(key: 'user');
      if (id != null) {
        break;
      }
      print('ID is null, retrying...');
      await Future.delayed(Duration(seconds: 1));
    }
    var uri = Uri.parse('${ApiUrl.baseUrl}notifications/$id/');

    while (true) {
      final List<ConnectivityResult> connectivityResult =
          await (Connectivity().checkConnectivity());
      if (connectivityResult.contains(ConnectivityResult.none)) {
        print('Sin conexión');
        await Future.delayed(Duration(seconds: 1));
        continue;
      }

      try {
        var response = await http.Client().send(http.Request('GET', uri));
        if (response.statusCode == 200) {
          response.stream.transform(utf8.decoder).listen((data) {
            if (data.startsWith('data: ')) {
              data = data.substring(6);
            }
            notification.value = jsonDecode(data.replaceAll("'", '"'))['notifications'];
          }).onDone(() {
            Future.delayed(Duration(seconds: 1), fetchNotifications);
          });
          break;
        } else {
          _handleConnectionError(response.statusCode);
        }
      } on SocketException catch (e) {
        _handleSocketException(e);
      } catch (e) {
        print('Unexpected error: $e');
      }
      // Espera antes de reintentar
      await Future.delayed(Duration(seconds: 15));
    }
  }

  void _handleSocketException(SocketException e) {
    print('Error de conexión a tiempo real: $e');
  }

  void _handleConnectionError(int statusCode) {
    print('Response error: $statusCode');
  }
}
