//Api support
import 'dart:convert';
//Api support
import 'package:escuchamos_flutter/Api/Response/ServiceResponse.dart';

class SuccessResponse {
  final Map<String, dynamic> body;
  final int statusCode;

  SuccessResponse({
    required this.body,
    required this.statusCode,
  });

  factory SuccessResponse.fromServiceResponse(ServiceResponse serviceResponse) {
    return SuccessResponse(
      body: serviceResponse.body,
      statusCode: serviceResponse.statusCode,
    );
  }

  dynamic get message {
    // Verificar si el mensaje es un int o un String y retornarlo
    return body['message'];
  }

  @override
  String toString() {
    return 'StatusCode: $statusCode, Message: $message';
  }
}