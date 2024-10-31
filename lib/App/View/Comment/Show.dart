import 'package:escuchamos_flutter/Api/Command/CommentCommand.dart';
import 'package:escuchamos_flutter/Api/Response/ErrorResponse.dart';
import 'package:escuchamos_flutter/Api/Response/InternalServerError.dart';
import 'package:escuchamos_flutter/Api/Service/CommentService.dart';
import 'package:escuchamos_flutter/App/Widget/Dialog/PopupWindow.dart';
import 'package:escuchamos_flutter/App/Widget/Dialog/SuccessAnimation.dart';
import 'package:escuchamos_flutter/App/Widget/VisualMedia/Icons.dart';
import 'package:flutter/material.dart';
import 'package:escuchamos_flutter/Constants/Constants.dart';
import 'package:escuchamos_flutter/Api/Model/CommentModels.dart';
import 'package:escuchamos_flutter/App/Widget/VisualMedia/Report/ReportListView.dart';

class ShowComment extends StatefulWidget {
  final int commentId;

  ShowComment({required this.commentId});

  @override
  _ShowCommentState createState() => _ShowCommentState();
}

class _ShowCommentState extends State<ShowComment> {
  CommentModel? _comment;
  String? _username;
  String? _profilePhotoUrl;
  String? _body;
  String? _mediaUrl;
  DateTime? _createdAt;
  int? postId;
  bool _isVerified = false;

  @override
  void initState() {
    super.initState();
    _callComment(); 
  }

  Future<void> _callComment() async {
    final commentCommand = CommentCommandShow(CommentShow(), widget.commentId);
    try {
      final response = await commentCommand.execute();

      if (mounted) {
        if (response is CommentModel) {
          setState(() {
            _comment = response;
            _username = _comment!.data.relationships.user.username;
            _profilePhotoUrl = _comment?.data.relationships.user.profilePhotoUrl;
            _createdAt = _comment?.data.attributes.createdAt;
            _body = _comment?.data.attributes.body;
            _mediaUrl = _comment?.data.relationships.file.firstOrNull?.attributes.url;
            postId = _comment!.data.attributes.postId;
            _isVerified = _comment?.data.relationships.user.groupId?.contains(1) == true ||
              _comment?.data.relationships.user.groupId?.contains(2) == true;              
          });
        } else if (response is ApiError){
        showDialog(
          context: context,
          builder: (context) => AutoClosePopup(
            child: const ApiErrorAnimationWidget(),
            message: response.message,
          ),
        );
      }else {
          showDialog(
            context: context,
            builder: (context) => PopupWindow(
              title: response is InternalServerError
                  ? 'Error'
                  : 'Error de Conexión',
              message: response.message,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => PopupWindow(
            title: 'Error de Flutter',
            message: 'Espera un poco, pronto lo solucionaremos.',
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.whiteapp,
      appBar: AppBar(
        backgroundColor: AppColors.whiteapp,
        centerTitle: true,
        title: Row( // Asegura que el Row esté centrado
          children: [
            Text(
              'Comentario de ${_username ?? '...'}', // Usar un valor por defecto si _username es null
              style: const TextStyle(
                fontSize: AppFond.username,
                fontWeight: FontWeight.w800,
                color: AppColors.black,
              ),
            textScaleFactor: 1.0
            ),
            const SizedBox(width: 4), // Espaciado entre el texto y el ícono
            if (_isVerified) // Asegúrate de que isVerified esté definido
              const Icon(
                CupertinoIcons.checkmark_seal_fill, // Cambia este ícono según tus necesidades
                color: AppColors.primaryBlue, // Color del ícono
                size: AppFond.iconVerified, // Tamaño del ícono
              ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Mostrar el comentario
            CommentSimpleWidget(
              usernameUser: _username ?? '...',
              profilePhotoUser: _profilePhotoUrl,
              createdAt: _createdAt ?? DateTime.now(),
              mediaUrl: _mediaUrl,
              body: _body,
              onProfileTap: () {},
              onCommentTap: () {},
              isVerified: _comment?.data.relationships.user.groupId?.contains(1) == true ||
                _comment?.data.relationships.user.groupId?.contains(2) == true,
            ),
          ],
        ),
      ),
    );
  }
}
