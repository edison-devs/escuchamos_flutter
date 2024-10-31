import 'package:escuchamos_flutter/Api/Response/ErrorResponse.dart';
import 'package:escuchamos_flutter/App/Widget/Dialog/SuccessAnimation.dart';
import 'package:escuchamos_flutter/App/Widget/VisualMedia/Icons.dart';
import 'package:escuchamos_flutter/App/Widget/VisualMedia/Report/ReportListView.dart';
import 'package:flutter/material.dart';
import 'package:escuchamos_flutter/Constants/Constants.dart';
import 'package:escuchamos_flutter/Api/Model/PostModels.dart';
import 'package:escuchamos_flutter/Api/Command/PostCommand.dart';
import 'package:escuchamos_flutter/Api/Service/PostService.dart';
import 'package:escuchamos_flutter/App/Widget/Dialog/PopupWindow.dart';
import 'package:escuchamos_flutter/Api/Response/InternalServerError.dart';

class ShowSimplePost extends StatefulWidget {
  final int postId;

  ShowSimplePost({required this. postId});

  @override
  _ShowSimplePostState createState() => _ShowSimplePostState();
}

class _ShowSimplePostState extends State<ShowSimplePost> {
  PostModel? _post;
  String? _username;
  String? _profilePhotoUrl;
  String? _body;
  DateTime? _createdAt;
  List<String>? _mediaUrls;
  List<String>? _mediaUrlsRepost;
  bool _isVerified = false;

  @override
  void initState() {
    super.initState();
    _callPost(); 
  }


  Future<void> _callPost() async {
    final postCommand = PostCommandShow(PostShow(), widget.postId);
    try {
      final response = await postCommand.execute();
      if (mounted) {
        if (response is PostModel) {
          setState(() {
            _post = response; // Establecer _post aquí
            _username = _post?.data.relationships.user.username;
            _profilePhotoUrl = _post?.data.relationships.user.profilePhotoUrl;
            _body = _post?.data.attributes.body;
            _createdAt = _post?.data.attributes.createdAt;
            _mediaUrls = _post?.data.relationships.files.map((file) => file.attributes.url).toList();
            _mediaUrlsRepost =  _post?.data.relationships.post?.relationships.files.map((file) => file.attributes.url).toList() ?? [];
            _isVerified = _post?.data.relationships.user.groupId?.contains(1) == true ||
              _post?.data.relationships.user.groupId?.contains(2) == true;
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
        print(e.toString());
        showDialog(
          context: context,
          builder: (context) => PopupWindow(
            title: 'Error de Flutter',
            message: e.toString(),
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
                'Publicación de ${_username ?? '...'}', // Usar un valor por defecto si _username es null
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
            // Muestra el PostWidgetInternal o RepostSimpleWidget según la condición
            _post?.data.attributes.postId == null
              ? PostWidgetInternal(
                usernameUser: _username ?? '...',
                profilePhotoUser: _profilePhotoUrl,
                createdAt: _createdAt ?? DateTime.now(), // Usar un valor por defecto
                body: _body,
                mediaUrls: _mediaUrls,
                color: AppColors.greyLigth,
                margin: const EdgeInsets.only(
                  left: 16.0,
                  right: 16.0,
                  top: 8.0,
                  bottom: 8.0,
                ),
                avatarSize: 40.0,
                iconSize: 26.0,
                onProfileTap: () {},
                onTap:  () {},
              isVerified: _post?.data.relationships.user.groupId?.contains(1) == true ||
              _post?.data.relationships.user.groupId?.contains(2) == true,
            )
            : RepostSimpleWidget(
                body: _post?.data.attributes.body,
                usernameUser: _username ?? '...',
                profilePhotoUser: _profilePhotoUrl,
                createdAt: _createdAt ?? DateTime.now(),
                usernameUserRepost: _post?.data.relationships.post?.relationships.user.username ?? '...',
                profilePhotoUserRepost: _post?.data.relationships.post?.relationships.user.profilePhotoUrl,
                createdAtRepost: _post?.data.relationships.post?.attributes.createdAt ?? DateTime.now(),
                bodyRepost: _post?.data.relationships.post?.attributes.body,
                mediaUrlsRepost: _mediaUrlsRepost,
                onProfileTap: () {},
                onRepostTap: () {},
                isVerified: _post?.data.relationships.user.groupId?.contains(1) == true ||
              _post?.data.relationships.user.groupId?.contains(2) == true,
                isVerifiedRepost: _post?.data.relationships.post?.relationships.user.groupId?.contains(1) == true ||
              _post?.data.relationships.post?.relationships.user.groupId?.contains(2) == true,
              ),
          ],
        ),
      ),
    );
  }
}