import 'package:escuchamos_flutter/Api/Command/ReportCommand.dart';
import 'package:escuchamos_flutter/Api/Command/UserCommand.dart';
import 'package:escuchamos_flutter/Api/Model/UserModels.dart' as user_model;
import 'package:escuchamos_flutter/Api/Service/ReportService.dart';
import 'package:escuchamos_flutter/Api/Service/UserService.dart';
import 'package:escuchamos_flutter/App/Widget/Dialog/CustomDialog.dart';
import 'package:escuchamos_flutter/App/Widget/Ui/Select.dart';
import 'package:flutter/material.dart';
import 'package:escuchamos_flutter/Constants/Constants.dart';
import 'package:escuchamos_flutter/App/Widget/VisualMedia/Comment/CommentListView.dart';
import 'package:escuchamos_flutter/Api/Model/CommentModels.dart';
import 'package:escuchamos_flutter/Api/Command/CommentCommand.dart';
import 'package:escuchamos_flutter/Api/Service/CommentService.dart';
import 'package:escuchamos_flutter/App/Widget/Dialog/PopupWindow.dart';
import 'package:escuchamos_flutter/Api/Response/SuccessResponse.dart';
import 'package:escuchamos_flutter/Api/Command/ReactionCommand.dart';
import 'package:escuchamos_flutter/Api/Service/ReactionService.dart';
import 'package:escuchamos_flutter/App/Widget/VisualMedia/Loading/LoadingScreen.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:escuchamos_flutter/App/View/Comment/Index.dart';
import 'package:escuchamos_flutter/Api/Response/ErrorResponse.dart';
import 'package:escuchamos_flutter/App/Widget/Dialog/SuccessAnimation.dart';
import 'package:escuchamos_flutter/App/Widget/VisualMedia/Comment/CommentPopupUpdate.dart';

FlutterSecureStorage _storage = FlutterSecureStorage();

class NestedComments extends StatefulWidget {
  final int commentId;
  final int? highlightId;
  final String? message;

  NestedComments({
    required this.commentId, 
    this.highlightId,
    this.message,
  });

  @override
  _NestedCommentsState createState() => _NestedCommentsState();
}

class _NestedCommentsState extends State<NestedComments> {
  CommentModel? _comment;
  user_model.UserModel? _user;
  String? _username;
  String? _profilePhotoUrl;
  String? _body;
  String? _mediaUrl;
  String? _reactionsCount;
  String? _repliesCount;
  String? _usernameUser;
  int? postId;
  int _id = 0;
  bool _submitting = false;
  String? _profilePhotoUser;
  List<bool> reactionStates = [false];
  int? groupId;
  bool isVerified = false;

  final Map<String, String?> _errorMessages = {
    'body': null,
  };

  Future<void> _getData() async {
    final id = await _storage.read(key: 'user') ?? '';
    setState(() {
      _id = int.parse(id);
    });
  }

  String? _getFileUrlByType(String type) {
    try {
      final file = _user?.data.relationships.files.firstWhere(
        (file) => file.attributes.type == type,
      );
      return file!.attributes.url;
    } catch (e) {
      return null;
    }
  }
  
  @override
  void initState() {
    super.initState();
    commentId_ = widget.commentId;

    _getData().then((_) {
      _callComment();
      _callUser();
    });
  }

  void _clearErrorMessages() {
    setState(() {
      _errorMessages['body'] = null;
    });
  }

  Future<void> _callUser() async {
    final userCommand = UserCommandShow(UserShow(), _id);

    try {
      final response = await userCommand.execute();

      if (mounted) {
        if (response is  user_model.UserModel) {
          setState(() {
            _user = response;
          _username = _user!.data.attributes.username;
          _profilePhotoUser = _getFileUrlByType('profile');
          groupId = _user!.data.relationships.groups[0].id;
          isVerified = groupId == 1 || groupId == 2;
          });
        } else if (response is ApiError){
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) => AutoClosePopup(
              child: const ApiErrorAnimationWidget(),
              message: response.message,
            ),
          );
        }  else {
          showDialog(
            context: context,
            builder: (context) => PopupWindow(
              title: 'Error', 
              message: response.message,
            ),
          );
        }
      }
    } catch (e) {
      print(e);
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

  Future<void> _callComment() async {
    final commentCommand = CommentCommandShow(CommentShow(), widget.commentId);
    try {
      final response = await commentCommand.execute();

      if (mounted) {
        if (response is CommentModel) {
          setState(() {
            _comment = response;

            if (_comment?.data.attributes.statusId == 4) {
              showDialog(
                context: context,
                builder: (context) => PopupWindow(
                    title: 'Este comentario está bloqueado',
                    message: 'No puedes interactuar con el.'),
              ).then((_) {
                Navigator.of(context).pop();
              });
            }

            _usernameUser = _comment!.data.relationships.user.username;
            _profilePhotoUrl = _comment?.data.relationships.user.profilePhotoUrl;
            _body = _comment?.data.attributes.body;
            _mediaUrl = _comment?.data.relationships.file.firstOrNull?.attributes.url;
            _reactionsCount = _comment!.data.relationships.reactionsCount.toString();
            _repliesCount = _comment!.data.relationships.repliesCount.toString();
            postId = _comment!.data.attributes.postId;
            reactionStates[0] = _comment!.data.relationships.reactions.any(
            (reaction) => reaction.attributes.userId == _id);
          });
        } else if (response is ApiError){
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) => AutoClosePopup(
              child: const ApiErrorAnimationWidget(),
              message: response.message,
            ),
          );
        }  else {
          showDialog(
            context: context,
            builder: (context) => PopupWindow(
              title: 'Error', 
              message: response.message,
            ),
          );
          if (widget.message != null) {
            Navigator.pop(context);
          }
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

  void updateCommentPopup(
    BuildContext context, {
    String? body,
    String? mediaUrl,
    required int comentarioId,
  }) {
    _clearErrorMessages();
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setStateLocal) {
            return Dialog(
              backgroundColor: Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(25.0),
              ),
              child: CommentPopupUpdateWidget(
                onCancel: () {
                  _clearErrorMessages();
                  Navigator.of(context).pop();
                },
                isButtonDisabled: _submitting,
                username: _username ?? '...',
                profilePhotoUser: _profilePhotoUser,
                body: body,
                mediaUrl: mediaUrl,
                onCommentUpdate: (String body, String? mediaUrl) async {
                  await _updateComment(
                      body, comentarioId, setStateLocal, context);;
                },
                error: _errorMessages['body'],
                isVerified: isVerified,
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _commentReaction(int index, int id) async {
    if (index < 0 || index >= reactionStates.length) return;

    try {
      var response = await ReactionCommandPost(ReactionPost()).execute('comment', id);

      if (response is SuccessResponse) {
          await _callComment();
      } else if (response == 204) {
        await showDialog(
          context: context,
          builder: (context) => PopupWindow(
            title: 'Este comentario se encuentra bloqueado',
            message: 'No es posible reaccionar.',
          ),
        );
      } else if (response is ApiError){
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => AutoClosePopup(
            child: const ApiErrorAnimationWidget(),
            message: response.message,
          ),
        );
      }  else {
        await showDialog(
          context: context,
          builder: (context) => PopupWindow(
            title: 'Error', 
            message: response.message,
          ),
        );
      }
    } catch (e) {
      showDialog(
        context: context,
        builder: (context) => PopupWindow(
          title: 'Error',
          message: e.toString(),
        ),
      );
    }
  }

  Future<void> _updateComment(String body, int commentId,
      Function setStateLocal, BuildContext context) async {
    try {
      var response = await CommentCommandUpdate(CommentUpdate()).execute(body, commentId);

      if (response is ValidationResponse) {
        if (response.key['body'] != null) {
          if (mounted) {
            setStateLocal(() {
              _errorMessages['body'] = response.message('body');
            });
          }
          Future.delayed(const Duration(seconds: 2), () {
            if (mounted) {
              setStateLocal(() {
                _errorMessages['body'] = null;
              });
            }
          });
        }
      } else if (response is SuccessResponse) {
        await _callComment();
        if (mounted) {
          Navigator.of(context).pop();
        }
        showDialog(
          context: context,
          builder: (context) => AutoClosePopup(
            child: const SuccessAnimationWidget(),
            message: response.message,
          ),
        );
      } else if (response is ApiError){
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => AutoClosePopup(
            child: const ApiErrorAnimationWidget(),
            message: response.message,
          ),
        );
      } else {
        if (mounted) {
          await showDialog(
            context: context,
            builder: (context) => AutoClosePopupFail(
              child: const FailAnimationWidget(),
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
            title: 'Error',
            message: e.toString(),
          ),
        );
      }
    }
  }

  Future<void> _deleteComment(int id, BuildContext context) async {
    try {
      var response = await CommentCommandDelete(CommentDeleteService()).execute(id);

      if (response is SuccessResponse) {
        await showDialog(
          context: context,
          builder: (context) => AutoClosePopup(
            child: const SuccessAnimationWidget(),
            message: response.message,
          ),      
        );

        Navigator.pop(context);
      } else if (response is ApiError){
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => AutoClosePopup(
            child: const ApiErrorAnimationWidget(),
            message: response.message,
          ),
        );
      } else {
        await showDialog(
          context: context,
          builder: (context) => AutoClosePopupFail(
            child: const FailAnimationWidget(),
            message: response.message,
          ),
        );
      }
    } catch (e) {
      showDialog(
        context: context,
        builder: (context) => PopupWindow(
          title: 'Error',
          message: e.toString(),
        ),
      );
    }
  }

  void _showReportDialog(commentId, BuildContext context) {
    List<Map<String, dynamic>> observationData = [
      {
        'id': 1,
        'name': 'Contenido inapropiado',
      },
      {
        'id': 2,
        'name': 'Spam o auto-promoción',
      },
      {
        'id': 3,
        'name': 'Desinformación',
      },
      {
        'id': 4,
        'name': 'Acoso o intimidación',
      },
      {
        'id': 5,
        'name': 'Otro',
      },
    ];

    // Inicializa con el primer valor
    String? selectedObservation = observationData[0]['name']; // "Contenido inapropiado"

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return CustomDialog(
              title: 'Reportar Comentario',
              content: 'Por favor, selecciona la razón para reportar esta comentario:',
              selectWidget: SelectBasic(
                hintText: 'Observación',
                // Mostrar el valor predeterminado seleccionado
                selectedValue: observationData.firstWhere((item) => item['name'] == selectedObservation)['id'],
                items: observationData,
                onChanged: (value) {
                  setState(() {
                    // Actualiza el selectedObservation al cambiar
                    selectedObservation = observationData.firstWhere((item) => item['id'] == value)['name'];
                  });
                },
              ),
              onAccept: () async {
                if (selectedObservation != null && !_submitting) { // Asegúrate de que no esté en envío
                  setState(() {
                    _submitting = true; // Bloquear el botón
                  });
                  await _postReport(commentId, selectedObservation!, context); // Enviar el name seleccionado
                  setState(() {
                    _submitting = false; // Desbloquear el botón después de la función
                  });
                  Navigator.of(context).pop(); // Cierra el diálogo
                }
              },
              acceptButtonEnabled: !_submitting, // Habilitar/deshabilitar el botóns
            );
          },
        );
      },
    );
  }

  Future<void> _postReport(int commentId, String observation, BuildContext context) async {
    try {
      var response =  await ReportCommandPost(ReportPost()).execute('comment', commentId, observation);
      if (response is SuccessResponse) {
        await showDialog(
          context: context,
          builder: (context) => AutoClosePopup(
            child: const SuccessAnimationWidget(), // Aquí se pasa la animación
            message: response.message,
          ),
        );
      } else if (response is ApiError){
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => AutoClosePopup(
            child: const ApiErrorAnimationWidget(),
            message: response.message,
          ),
        );
      } else {
        await showDialog(
          context: context,
          builder: (context) => AutoClosePopupFail(
            child: const FailAnimationWidget(), // Aquí se pasa la animación
            message: response.message,
          ),
        );
      }
    } catch (e) {
      showDialog(
        context: context,
        builder: (context) => PopupWindow(
          title: 'Error',
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isUserVerified(List<int>? groupId) {
      if (groupId != null) {
        return groupId.contains(1) || groupId.contains(2);
      }
      return false;
    }

    return Scaffold(
      backgroundColor: AppColors.whiteapp,
      appBar: AppBar(
        backgroundColor: AppColors.whiteapp,
        centerTitle: true,
        title: const Text(
          'Respuestas',
          style: TextStyle(
            fontSize: AppFond.title,
            fontWeight: FontWeight.w800,
            color: AppColors.black,
          ),
          textScaleFactor: 1.0,
        ),
      ),
      body: _comment == null
          ? const LoadingScreen(
              animationPath: 'assets/animation.json', verticalOffset: -0.3)
          : CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Visibility(
                        visible: widget.message != null && widget.message!.isNotEmpty,
                        child: GestureDetector(
                          onTap: () {
                            Navigator.pushNamed(
                              context,
                              'show-post',
                              arguments: {
                                'id': _comment!.data.attributes.postId,
                              },
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: RichText(
                              text: TextSpan(
                                children: [
                                  TextSpan(
                                    text: '${widget.message}: ', 
                                    style: const TextStyle(
                                      fontSize: AppFond.label,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.black,
                                    ),
                                  ),
                                  const TextSpan(
                                    text: 'Presiona para ir a la ',
                                    style: TextStyle(
                                      fontSize: AppFond.label,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.black,
                                    ),
                                  ),
                                  const TextSpan(
                                    text: 'publicación',
                                    style: TextStyle(
                                      fontSize: AppFond.label,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primaryBlue,
                                    ),
                                  )
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      CommentWidget(
                        reaction: reactionStates[0],
                        onLikeTap: () => _commentReaction(0, _comment!.data.id),
                        usernameUser: _usernameUser ?? '...',
                        profilePhotoUser: _profilePhotoUrl ?? '',
                        onProfileTap: () {
                          int userId = _comment!.data.relationships.user.id;
                          Navigator.pushNamed(context, 'profile',
                            arguments: {'showShares': false, 'userId': userId},);
                        },
                        onNumberLikeTap: () {
                          int objectId = _comment!.data.id;
                          Navigator.pushNamed(
                            context,
                            'index-reactions',
                            arguments: {
                              'objectId': objectId,
                              'model': 'comment',
                              'appBar': 'Reacciones'
                            },
                          );
                        },
                        body: _body,
                        mediaUrl: _mediaUrl,
                        createdAt: _comment!.data.attributes.createdAt,
                        reactionsCount: _reactionsCount.toString(),
                        repliesCount: _repliesCount.toString(),
                        authorId: _comment!.data.relationships.user.id,
                        currentUserId: _id,
                        onEditTap: () {
                          updateCommentPopup(context, body: _body, mediaUrl: _mediaUrl, comentarioId: _comment!.data.id);
                        },
                        onDeleteTap: () {
                          _deleteComment(_comment!.data.id, context);
                        },
                        onReportTap: () {
                          int commentId = _comment!.data.id;
                          _showReportDialog(commentId, context);
                        },
                        isHidden: true,
                        isVerified: isUserVerified(_comment!.data.relationships.user.groupId),
                      ),
                    ],
                  ),
                ),
                SliverFillRemaining(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 18.0),
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: FractionallySizedBox(
                        widthFactor: 0.9,
                        child: IndexComment(
                          commentId: widget.commentId,
                          postId: postId,
                          highlightId: widget.highlightId,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
