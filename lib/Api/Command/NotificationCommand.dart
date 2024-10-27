//Flutter native support
import 'package:flutter/material.dart';
import 'dart:io';
import 'package:escuchamos_flutter/Api/Response/InternalServerError.dart';
import 'package:escuchamos_flutter/Api/Response/ErrorResponse.dart';
import 'package:escuchamos_flutter/Api/Response/SuccessResponse.dart';
import 'package:escuchamos_flutter/Api/Model/NotificationModels.dart';
import 'package:escuchamos_flutter/Api/Service/NotificationService.dart';

class IsSeenCommand {
  final IsSeenService _isSeenService;

  IsSeenCommand(this._isSeenService);

  Future<dynamic> execute() async {
    try {
      var response = await _isSeenService.isSeen();

      if (response.statusCode == 200 || response.statusCode == 202) {
        return SuccessResponse.fromServiceResponse(response);
      } else if (response.statusCode == 500) {
        return InternalServerError.fromServiceResponse(response);
      } else {
        var content = response.body['validation'] ?? response.body['error'];
        if (content is String) {
          return SimpleErrorResponse.fromServiceResponse(response);
        }
        return ValidationResponse.fromServiceResponse(response);
      }
    } on SocketException {
      return ApiError();
    } on FlutterError catch (flutterError) {
      throw Exception(
          'Error en la aplicación Flutter: ${flutterError.message}');
    }
  }
}

class IsReadCommand {
  final IsReadService _isReadService;

  IsReadCommand(this._isReadService);

  Future<dynamic> execute() async {
    try {
      var response = await _isReadService.isRead();

      if (response.statusCode == 200 || response.statusCode == 202) {
        return SuccessResponse.fromServiceResponse(response);
      } else if (response.statusCode == 500) {
        return InternalServerError.fromServiceResponse(response);
      } else {
        var content = response.body['validation'] ?? response.body['error'];
        if (content is String) {
          return SimpleErrorResponse.fromServiceResponse(response);
        }
        return ValidationResponse.fromServiceResponse(response);
      }
    } on SocketException {
      return ApiError();
    } on FlutterError catch (flutterError) {
      throw Exception(
          'Error en la aplicación Flutter: ${flutterError.message}');
    }
  }
}

class CountNotificationCommand {
  final CountNotificationService _countNotificationService;

  CountNotificationCommand(this._countNotificationService);

  Future<dynamic> execute() async {
    try {
      var response = await _countNotificationService.count();

      if (response.statusCode == 200) {
        return SuccessResponse.fromServiceResponse(response);
      } else if (response.statusCode == 500) {
        return InternalServerError.fromServiceResponse(response);
      } else {
        var content = response.body['validation'] ?? response.body['error'];
        if (content is String) {
          return SimpleErrorResponse.fromServiceResponse(response);
        }
        return ValidationResponse.fromServiceResponse(response);
      }
    } on SocketException {
      return ApiError();
    } on FlutterError catch (flutterError) {
      throw Exception(
          'Error en la aplicación Flutter: ${flutterError.message}');
    }
  }
}

class YouSawCommand {
  final YouSawService _youSawService;

  YouSawCommand(this._youSawService);

  Future<dynamic> execute(String model, int objectId, int id) async {
    try {
      var response = await _youSawService.youSaw(model, objectId, id);

      if (response.statusCode == 202) {
        return SuccessResponse.fromServiceResponse(response);
      } else if (response.statusCode == 500) {
        return InternalServerError.fromServiceResponse(response);
      } else {
        var content = response.body['validation'] ?? response.body['error'];
        if (content is String) {
          return SimpleErrorResponse.fromServiceResponse(response);
        }
        return ValidationResponse.fromServiceResponse(response);
      }
    } on SocketException {
      return ApiError();
    } on FlutterError catch (flutterError) {
      throw Exception(
          'Error en la aplicación Flutter: ${flutterError.message}');
    }
  }
}

class NotificationCommandIndex {
  final NotificationIndex _notificationData;
  final Map<String, String?>? filters;

  NotificationCommandIndex(this._notificationData, [this.filters]);

  Future<dynamic> execute() async {
    try {
      var response = await _notificationData.fetchData(filters ?? {});

      if (response.statusCode == 200) {
        return NotificationsModel.fromJson(response.body);
      } else {
        return InternalServerError.fromServiceResponse(response);
      }
    } on SocketException catch (e) {
      return ApiError();
    } on FlutterError catch (flutterError) {
      throw Exception(
          'Error en la aplicación Flutter: ${flutterError.message}');
    }
  }
}

class NotificationCommandShow {
  final NotificationShow _notificationShowService;
  final int id;

  NotificationCommandShow(this._notificationShowService, this.id);

  Future<dynamic> execute() async {
    try {
      var response = await _notificationShowService.fetchShow(id);

      if (response.statusCode == 200) {
        return  NotificationModel.fromJson(response.body);
      } else if (response.statusCode == 404) {
        return SimpleErrorResponse.fromServiceResponse(response);
      } else {
        return InternalServerError.fromServiceResponse(response);
      }
    } on SocketException {
      return ApiError();
    } on FlutterError catch (flutterError) {
      throw Exception(
          'Error en la aplicación Flutter: ${flutterError.message}');
    }
  }
}

class DeleteCommandNotification {
  final NotificationDelete _notificationDeleteService;

  DeleteCommandNotification(this._notificationDeleteService);

  Future<dynamic> execute({required int id}) async {
    try {

      var response = await _notificationDeleteService.deleteNotification(id);

      if (response.statusCode == 202) {
        return SuccessResponse.fromServiceResponse(response);
      } else if (response.statusCode == 500) {
        return InternalServerError.fromServiceResponse(response);
      } else {
        var content = response.body['validation'] ?? response.body['error'];
        if (content is String) {
          return SimpleErrorResponse.fromServiceResponse(response);
        }
        return ValidationResponse.fromServiceResponse(response);
      }
    } on SocketException catch (e) {
      return ApiError();
    } on FlutterError catch (flutterError) {
      throw Exception(
          'Error en la aplicación Flutter: ${flutterError.message}');
    }
  }
}