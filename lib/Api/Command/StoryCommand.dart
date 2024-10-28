//Flutter native support
import 'package:escuchamos_flutter/Api/Model/StoryViewModels.dart';
import 'package:flutter/material.dart';
//Api support
import 'dart:io';
import 'package:escuchamos_flutter/Api/Service/StoryService.dart';
import 'package:escuchamos_flutter/Api/Model/StoryModels.dart';
import 'package:escuchamos_flutter/Api/Response/InternalServerError.dart';
import 'package:escuchamos_flutter/Api/Response/ErrorResponse.dart';
import 'package:escuchamos_flutter/Api/Response/SuccessResponse.dart';

class StoryCommandIndex {
  final StoryIndex _storyData;
  final Map<String, String?>? filters;

  StoryCommandIndex(this._storyData, [this.filters]);

  Future<dynamic> execute() async {
    try {
      var response =
          await _storyData.fetchData(filters ?? {}); 

      if (response.statusCode == 200) {
        return StoriesModel.fromJson(response.body);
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

class StoryCommandCreate {
  final StoryCreate _storyCreateService;

  StoryCommandCreate(this._storyCreateService);

  Future<dynamic> execute({
    File? file}) async {
    try {
      var response = await _storyCreateService.createStory(
        file: file,
      );

      if (response.statusCode == 201) {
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

class StoryGroupedCommandShow {
  final StoryGroupedShow _storyGroupedShowService;
  final int id;

  StoryGroupedCommandShow(this._storyGroupedShowService, this.id);

  Future<dynamic> execute() async {
    try {
      var response = await _storyGroupedShowService.showStoryGrouped(id);

      if (response.statusCode == 200) {
        return StoryGroupedModel.fromJson(response.body);
      } else if (response.statusCode == 404) {
        return SimpleErrorResponse.fromServiceResponse(response);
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

class CountStoryCommand {
  final CountStoryService _countStoryService;

  CountStoryCommand(this._countStoryService);

  Future<dynamic> execute(int id) async {
    try {
      var response = await _countStoryService.countStoryService(id);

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


class StoryViewCommandIndex {
  final StoryViewIndex _storyViewData;
  final Map<String, String?>? filters;

  StoryViewCommandIndex(this._storyViewData, [this.filters]);

  Future<dynamic> execute() async {
    try {
      var response =
          await _storyViewData.fetchData(filters ?? {}); 

      if (response.statusCode == 200) {
        return StoryViewsModel.fromJson(response.body);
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

class StoryViewCommandPost {
  final StoryViewPost _storyViewService;

  StoryViewCommandPost(this._storyViewService);

  Future<dynamic> execute(
    List<int> storyIds
  ) async {
    try {
      var response = await _storyViewService.postStoryView(storyIds);

      if (response.statusCode == 201) {
        return SuccessResponse.fromServiceResponse(response);
      } else if (response.statusCode == 204) {
        return 1;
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

// class PostCommandUpdate {
//   final PostUpdate _postUpdateService;

//   PostCommandUpdate(this._postUpdateService);

//   Future<dynamic> execute(
//       String bodyPost, int id) async {
//     try {
//       var response = await _postUpdateService.updatePost(
//           bodyPost, id);

//       if (response.statusCode == 200) {
//         return SuccessResponse.fromServiceResponse(response);
//       } else if (response.statusCode == 500) {
//         return InternalServerError.fromServiceResponse(response);
//       } else {
//         var content =
//             response.body['validation'] ?? response.body['error'];
//         if (content is String) {
//           return SimpleErrorResponse.fromServiceResponse(response);
//         }
//         return ValidationResponse.fromServiceResponse(response);
//       }
//     } on SocketException catch (e) {
//       return ApiError();
//     } on FlutterError catch (flutterError) {
//       throw Exception(
//           'Error en la aplicación Flutter: ${flutterError.message}');
//     }
//   }
// }

class DeleteCommandStory {
  final StoryDelete _storyDeleteService;

  DeleteCommandStory(this._storyDeleteService);

  Future<dynamic> execute({required int id}) async {
    try {
      // Llamar a la función StoryUpload con los parámetros file y type
      var response = await _storyDeleteService.deleteStory(id);

      // Manejar la respuesta según el código de estado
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
