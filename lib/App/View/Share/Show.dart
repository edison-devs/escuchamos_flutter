import 'package:escuchamos_flutter/Api/Command/ShareCommand.dart';
import 'package:escuchamos_flutter/Api/Response/ErrorResponse.dart';
import 'package:escuchamos_flutter/Api/Response/SuccessResponse.dart';
import 'package:escuchamos_flutter/Api/Service/ShareService.dart';
import 'package:escuchamos_flutter/App/Widget/Dialog/ShowConfirmationDialog.dart';
import 'package:escuchamos_flutter/App/Widget/Dialog/SuccessAnimation.dart';
import 'package:escuchamos_flutter/App/Widget/VisualMedia/Icons.dart';
import 'package:escuchamos_flutter/App/Widget/VisualMedia/Loading/LoadingBasic.dart';
import 'package:escuchamos_flutter/App/Widget/VisualMedia/Loading/LoadingScreen.dart';
import 'package:escuchamos_flutter/App/Widget/VisualMedia/Post/RepostListView.dart';
import 'package:escuchamos_flutter/App/Widget/VisualMedia/ProfileAvatar.dart';
import 'package:flutter/material.dart';
import 'package:escuchamos_flutter/Constants/Constants.dart';
import 'package:escuchamos_flutter/Api/Model/ShareModels.dart';
import 'package:escuchamos_flutter/Api/Command/ShareCommand.dart';
import 'package:escuchamos_flutter/Api/Service/ShareService.dart';
import 'package:escuchamos_flutter/App/Widget/Dialog/PopupWindow.dart';
import 'package:escuchamos_flutter/Api/Response/InternalServerError.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

FlutterSecureStorage _storage = FlutterSecureStorage();

String _formatDate(DateTime createdAt) {
  final now = DateTime.now();
  final difference = now.difference(createdAt);

  if (difference.inSeconds < 60) {
    return difference.inSeconds == 1 ? "hace 1 s" : "hace ${difference.inSeconds} s";
  } else if (difference.inMinutes < 60) {
    return difference.inMinutes == 1 ? "hace 1 min" : "hace ${difference.inMinutes} min";
  } else if (difference.inHours < 24) {
    return difference.inHours == 1 ? "hace 1 h" : "hace ${difference.inHours} h";
  } else if (difference.inDays < 7) {
    return difference.inDays == 1 ? "hace 1 d" : "hace ${difference.inDays} d";
  } else if (difference.inDays < 30) {
    return "el ${createdAt.day} ${_getAbbreviatedMonthName(createdAt.month)}";
  } else {
    return "el ${createdAt.day} ${_getAbbreviatedMonthName(createdAt.month)} de ${createdAt.year}";
  }
}

String _getAbbreviatedMonthName(int month) {
  const monthNames = [
    "ene", "feb", "mar", "abr", "may", "jun",
    "jul", "ago", "sep", "oct", "nov", "dic"
  ];
  return monthNames[month - 1];
}

class ShowShare extends StatefulWidget {
  final int id;

  ShowShare({required this.id});

  @override
  _ShowShareState createState() => _ShowShareState();
}

class _ShowShareState extends State<ShowShare> {
  ShareModel? _share;
  int? _id;
  String? _username;
  String? _usernameUser;
  String? _body;
  DateTime? _createdAt;
  DateTime? _createdAtPost;
  List<String>? _mediaUrls;
  bool _isVerified = false;
  bool _isVerifiedPost = false;
  int? _userId;
  bool showShares = true;
  String? _profilePhotoUserShare;
  String? _profilePhotoUser;
  int? _postId;

  @override
  void initState() {
    super.initState();
    _getData();
    _callShare();
  }

  Future<void> _getData() async {
    final id = await _storage.read(key: 'user') ?? '';

    setState(() {
      _id = int.parse(id);
    });
  }

  Future<void> _callShare() async {
    final shareCommand = ShareCommandShow(ShareShow(), widget.id);
    try {
      final response = await shareCommand.execute();
      if (mounted) {
        if (response is ShareModel) {
          setState(() {
            _share = response; // Establecer _post aquí
            _username = _share?.data.relationships.user.username;
            _userId = _share?.data.relationships.user.id;
            _profilePhotoUserShare = _share?.data.relationships.user.profilePhotoUrl;
            _isVerified = _share?.data.relationships.user.groupId?.contains(1) == true || _share?.data.relationships.user.groupId?.contains(2) == true;
            _usernameUser = _share?.data.relationships.post.relationships.user.username;
            _profilePhotoUser = _share?.data.relationships.post.relationships.user.profilePhotoUrl;
            _createdAt = _share?.data.attributes.createdAt;
            _createdAtPost = _share?.data.relationships.post.attributes.createdAt;
            _body = _share?.data.relationships.post.attributes.body;
            _postId = _share?.data.attributes.postId;
            _isVerifiedPost = _share?.data.relationships.post.relationships.user.groupId?.contains(1) == true ||
              _share?.data.relationships.post.relationships.user.groupId?.contains(2) == true;
            _mediaUrls = _share?.data.relationships.post.relationships.files
                                .map((file) => file.attributes.url)
                                .toList();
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
            Flexible(
              child: Text(
                'Compartido de ${_username ?? '...'}', 
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: AppFond.username,
                ),
                textScaleFactor: 1.0,
                overflow: TextOverflow.ellipsis, // Recortar con puntos suspensivos si es demasiado largo
                maxLines: 1, // Limitar a una sola línea
              ),
            ),
            const SizedBox(width: 4), // Espaciado entre el texto y el ícono
            if (_isVerified) // Asegúrate de que isVerified esté definido
              const Icon(
                CupertinoIcons.checkmark_seal_fill, // Cambia este ícono según tus necesidades
                color: AppColors.primaryBlue, // Color del ícono
                size: 16, // Tamaño del ícono
              ),
          ],
        ),
      ),
      body: _share == null
          ? CustomLoadingIndicator(color: AppColors.primaryBlue) // Muestra el indicador de carga
          : CustomScrollView(
            slivers: [
            SliverToBoxAdapter(
              child: Container(
              margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16), // Margen arriba y abajo
              padding: const EdgeInsets.only(
                left: 16,
                right: 16,
                top: 0,
                bottom: 0,),
              decoration: BoxDecoration(
                color: AppColors.greyLigth, // Color de fondo
                borderRadius: BorderRadius.circular(24), // Borde redondeado
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Visibility(
                    visible: _userId != _id, // Mostrar solo si el _userId es diferente al _id
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () {
                            Navigator.pushNamed(
                              context,
                              'profile',
                              arguments: {
                                'showShares': showShares, // Coloca las claves entre comillas
                                'userId': _userId,
                              },
                            );
                          },
                          child: Row(
                            children: [
                              ProfileAvatar(
                                imageProvider: _profilePhotoUserShare != null
                                    ? NetworkImage(_profilePhotoUserShare!)
                                    : null,
                                avatarSize: AppFond.avatarSizeShare,
                                iconSize: AppFond.iconSizeShare,
                                showBorder: false,
                                onPressed: () {
                                  Navigator.pushNamed(
                                    context,
                                    'profile',
                                    arguments: {
                                      'showShares': showShares,
                                      'userId': _userId,
                                    },
                                  );
                                },
                              ),
                              Container(
                                constraints: const BoxConstraints(maxWidth: 230),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Flexible(
                                      child: Text(
                                        _username ?? '',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: AppFond.username,
                                        ),
                                        textScaleFactor: 1.0,
                                        overflow: TextOverflow.ellipsis, // Recortar con puntos suspensivos si es demasiado largo
                                        maxLines: 1, // Limitar a una sola línea
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    if (_isVerified)
                                      const Icon(
                                        CupertinoIcons.checkmark_seal_fill,
                                        size: AppFond.iconVerified,
                                        color: AppColors.primaryBlue,
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Visibility(
                    visible: _userId != _id,
                    child: RichText(
                      textScaleFactor: 1.0, // Ajuste de textScaleFactor
                      text: TextSpan(
                        style: const TextStyle(
                          fontSize: AppFond.subtitle,
                          fontStyle: FontStyle.italic,
                          color: AppColors.grey,
                        ),
                        children: [
                          const TextSpan(
                            text: 'Ha compartido esta publicación ',
                          ),
                          TextSpan(
                            text: _formatDate(_createdAt ?? DateTime.now()),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10,),
                  PostWidgetInternal(
                    usernameUser: _usernameUser ?? '...',
                    profilePhotoUser: _profilePhotoUser,
                    createdAt: _createdAtPost ?? DateTime.now(),
                    mediaUrls: _mediaUrls,
                    body: _body,
                    onTap: (){ 
                    int postId = _postId!;
                    Navigator.pushNamed(
                      context,
                      'show-post',
                      arguments: {
                        'id': postId,
                      }
                    );
                    },
                    color: AppColors.whiteapp, // Transparente ya que el container tiene fondo
                    margin: const EdgeInsets.only(
                      left: 0,
                      right: 0,
                      top: 0,
                      bottom: 20.0,
                    ),
                    isVerified: _isVerifiedPost, 
                  ),
                ],
              ),
            )
          )
        ]
      )
    );
  }
}