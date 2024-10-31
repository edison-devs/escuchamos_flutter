import 'package:escuchamos_flutter/Api/Response/ErrorResponse.dart';
import 'package:flutter/material.dart';
import 'package:escuchamos_flutter/App/Widget/Dialog/SuccessAnimation.dart';
import 'package:escuchamos_flutter/App/Widget/Dialog/PopupWindow.dart';
import 'package:escuchamos_flutter/Api/Response/SuccessResponse.dart';
import 'package:escuchamos_flutter/Api/Service/NotificationService.dart';
import 'package:escuchamos_flutter/Api/Command/NotificationCommand.dart';
import 'package:escuchamos_flutter/Api/Model/NotificationModels.dart';
import 'package:escuchamos_flutter/Api/Service/NotificationLive.dart';
import 'package:escuchamos_flutter/App/Widget/VisualMedia/Notification/NotificationPopup.dart';
import 'package:escuchamos_flutter/Constants/Constants.dart';
import 'package:escuchamos_flutter/App/Widget/VisualMedia/Loading/LoadingBasic.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:escuchamos_flutter/App/Widget/VisualMedia/Notification/NotificationListView.dart';
import 'package:escuchamos_flutter/App/Widget/VisualMedia/Icons.dart';
import 'package:escuchamos_flutter/Api/Command/UserCommand.dart';
import 'package:escuchamos_flutter/Api/Service/UserService.dart';
import 'package:escuchamos_flutter/Api/Model/UserModels.dart' as user_model;
import 'package:escuchamos_flutter/App/Widget/VisualMedia/Loading/CustomRefreshIndicator.dart';

final FlutterSecureStorage _storage = FlutterSecureStorage();

class IndexNotifications extends StatefulWidget {
  int page = 1;
  String? type;
  bool? reports;

  IndexNotifications({
    this.type,
    this.reports,
  });

  @override
  _IndexNotificationsState createState() => _IndexNotificationsState();
}

class _IndexNotificationsState extends State<IndexNotifications> {
  final filters = {
    'pag': '10',
    'page': null,
    'type': null,
    'receiver_user_id': null,
  };

  List<Datum> notifications = [];
  int localNotificationValue = 0;
  late ScrollController _scrollController;
  bool showPopup = false;
  bool _isLoading = false;
  bool _hasMorePages = true;
  bool _isInitialLoading = true;
  NotificationModel? _notification;
  user_model.UserModel? _user;
  String? imageProvider;
  bool _submitting = false;
  int _id = 0;
  int count = 0;
  bool _isAddButtonVisible = false;

  @override
  void initState() {
    super.initState();
    _getData();
    _callUser();
    setState(() {
      widget.page = 1;
    });
    if (widget.type == null){
      _isSeen();
    }
    if (widget.reports == true) {
      _countNotification();
    }
    
    notification.addListener(_onNotificationChange);

    _scrollController = ScrollController()
      ..addListener(() {
        if (_scrollController.position.pixels ==
            _scrollController.position.maxScrollExtent) {
          if (!_isLoading && _hasMorePages) {
            setState(() {
              widget.page++;
              fetchNotifications();
            });
          }
        }
      });
    fetchNotifications();
  }

  Future<void> _reload() async {
    if (widget.type == null) {
      _isSeen();
    }
    if (widget.reports == true) {
      _countNotification();
    }
    setState(() {
      showPopup = false;
      widget.page = 1;
      notifications.clear();
      _hasMorePages = true;
      _isInitialLoading = true;
      _isAddButtonVisible = false;
    });
    await fetchNotifications();
  }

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

  void _onNotificationChange() {
    if (!mounted) return;
    if (notification.value > localNotificationValue) {
      if (mounted) {
        setState(() {
          showPopup = true;
        });
      }
    } else {
      if (mounted) {
        setState(() {
          showPopup = false;
        });
      }
    }
  }

  Future<void> _callUser() async {
    final user = await _storage.read(key: 'user') ?? '0';
    final id = int.parse(user);
    final userCommand = UserCommandShow(UserShow(), id);

    try {
      final response = await userCommand.execute();

      if (mounted) {
        if (response is user_model.UserModel) {
          setState(() {
            _user = response;
            imageProvider = _getFileUrlByType('profile');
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

  Future<void> _youSaw(String model, int objectId, int id) async {
    final youSawCommand = YouSawCommand(YouSawService());
    try {
      final response = await youSawCommand.execute(model, objectId, id);
      if (mounted) {
        if (response is SuccessResponse) {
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
          notifications.removeWhere((notification) => notification.id == id);
          // await showDialog(
          //   context: context,
          //   builder: (context) => AutoClosePopupFail(
          //     child: const FailAnimationWidget(),
          //     message: response.message,
          //   ),
          // );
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
    } finally {
      setState(() {
        _submitting = false;
      });
    }
  }

  Future<void> _isSeen() async {
    final isSeenCommand = IsSeenCommand(IsSeenService());
    try {
      final response = await isSeenCommand.execute();
      if (mounted) {
        if (response is SuccessResponse) {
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

  Future<void> _countNotification() async {
    final countNotificationCommand = CountNotificationCommand(CountNotificationService());
    try {
      final response = await countNotificationCommand.execute();
      if (mounted) {
        if (response is SuccessResponse) {
          setState(() {
            count = response.message;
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
        } else {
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

  Future<void> _isRead() async {
    final isReadCommand = IsReadCommand(IsReadService());
    try {
      final response = await isReadCommand.execute();
      if (mounted) {
        if (response is SuccessResponse) {
          showDialog(
            context: context,
            builder: (context) => AutoClosePopup(
              child: const SuccessAnimationWidget(),
              message: response.message,
            ),
          );
          if (response.statusCode == 200) {
            _reload();
          }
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

  Future<void> fetchNotifications() async {
    if (_isLoading || !_hasMorePages || !mounted) return;

    final id = await _storage.read(key: 'user') ?? '';

    if (mounted) {
      setState(() {
        _isLoading = true;
      });
    }

    filters['page'] = widget.page.toString();
    if (widget.type != null){
      filters['type'] = widget.type;
    } else{
      filters['receiver_user_id'] = id.toString();
    }

    final nofiticationCommand = NotificationCommandIndex(NotificationIndex(), filters);

    try {
      var response = await nofiticationCommand.execute();

      if (!mounted) return;

      if (response is NotificationsModel) {
        setState(() {
          notifications.addAll(response.results.data);
          _hasMorePages = response.next != null && response.next!.isNotEmpty;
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
      } else {
        if (mounted) {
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
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => PopupWindow(
            title: 'Error de Flutter',
            message: 'Espera un poco, pronto lo solucionaremos.',
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _isInitialLoading = false;
          _isAddButtonVisible = true;
        });
      }
    }
  }

Future<bool> _callNotification(int notificationId_) async {
  bool response = false;
  try {
    final postCommand = NotificationCommandShow(NotificationShow(), notificationId_);
    final notificationResponse = await postCommand.execute();

    if (mounted) {
      if (notificationResponse is NotificationModel) {
        if (notificationId_ != 0) {
          setState(() {
            _notification = notificationResponse;
            int notificationIndex = notifications.indexWhere(
                (notification) => notification.id == notificationId_);
            if (notificationIndex >= 0 && notificationIndex < notifications.length) {
              if (_notification?.data.attributes.isRead != null) {
                notifications[notificationIndex].attributes.isRead =
                    _notification!.data.attributes.isRead;
              }

              if (_notification?.data.relationships.user?.groupId != null &&
                  notifications[notificationIndex].relationships.user?.groupId != null &&
                  _notification!.data.relationships.user!.groupId!.isNotEmpty) {
                notifications[notificationIndex].relationships.user!.groupId![0] =
                    _notification!.data.relationships.user!.groupId![0];
              }

              if (_notification?.data.relationships.user?.profilePhotoUrl != null) {
                notifications[notificationIndex].relationships.user?.profilePhotoUrl =
                    _notification!.data.relationships.user!.profilePhotoUrl;
              }

              if (_notification?.data.relationships.user?.username != null) {
                notifications[notificationIndex].relationships.user?.username =
                    _notification!.data.relationships.user!.username;
              }
            }
          });
        }
        response = true;
      } else if (response is ApiError){
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) => AutoClosePopup(
              child: const ApiErrorAnimationWidget(),
              message: notificationResponse.message,
            ),
          );
      } else {
        setState(() {
          notifications.removeWhere(
              (notification) => notification.id == notificationId_);
        });
        response = false;
      }
    }
  } catch (e) {
    if (mounted) {
      showDialog(
        context: context,
        builder: (context) => PopupWindow(
          title: 'Error de Flutter',
          message: e.toString(),
        ),
      );
    }
  } finally {
    if (mounted) {
      setState(() {
        notificationId_ = 0;
      });
    }
    return response;
  }
}

Future<void> _deleteNotification(int id) async {
    try {
      var response = await DeleteCommandNotification(NotificationDelete()).execute(id: id);

      if (response is SuccessResponse) {
        setState(() {
          notifications.removeWhere((notification) => notification.id == id);
        });
        // await showDialog(
        //   context: context,
        //   builder: (context) => AutoClosePopup(
        //     child: const SuccessAnimationWidget(),
        //     message: response.message,
        //   ),
        // );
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
          message: 'Espera un poco, pronto lo solucionaremos.',
        ),
      );
    }
  }

Future<void> redirect(BuildContext context, datum) async {
    if (_submitting) return;
    setState(() {
      _submitting = true;
    });

    switch (datum.attributes.type) {
      case 'reaction_comment':
        final int commentId = datum.relationships.reaction!.attributes.objectId;
        Navigator.pushNamed(
          context,
          'nested-comments',
          arguments: {
            'commentId': commentId,
            'message': 'Reacción a tu comentario',
          },
        ).then((_) {
          _callNotification(datum.id);
          setState(() {
            _submitting = false;
          });
        });
        break;

      case 'reaction_post':
        Navigator.pushNamed(
          context,
          'show-post',
          arguments: {
            'id': datum.relationships.reaction!.attributes.objectId,
          },
        ).then((_) {
          _callNotification(datum.id);
          setState(() {
            _submitting = false;
          });
        });
        break;

      case 'follower':
        Navigator.pushNamed(
          context,
          'navigator-follow',
          arguments: {
            'userId': datum.attributes.receiverUserId,
            'initialTab': 'follower',
            'highlightId': datum.attributes.objectId,
          },
        ).then((_) {
          _callNotification(datum.id);
          setState(() {
            _submitting = false;
          });
        });
        break;

      case 'comment_post':
        Navigator.pushNamed(
          context,
          'index-comments',
          arguments: {
            'postId': datum.relationships.comment!.attributes.postId,
            'highlightId': datum.relationships.comment!.id,
            'message': 'Presiona para ir a la',
          },
        ).then((_) {
          _callNotification(datum.id);
          setState(() {
            _submitting = false;
          });
        });
        break;

      case 'comment_reply':
        final int commentId = datum.relationships.comment.id;
        Navigator.pushNamed(
          context,
          'nested-comments',
          arguments: {
            'commentId': datum.relationships.comment.attributes.commentId,
            'message': 'Respuesta a tu comentario',
            'highlight_id': commentId,
          },
        ).then((_) {
          _callNotification(datum.id);
          setState(() {
            _submitting = false;
          });
        });
        break;

      case 'blocked_comment':
        Navigator.pushNamed(
          context,
          'show-comment',
          arguments: {
            'commentId': datum.attributes.objectId,
          },
        ).then((_) {
          _deleteNotification(datum.id);
          setState(() {
            _submitting = false;
          });
        });
        break;

      case 'report_comment':
        Navigator.pushNamed(
          context,
          'show-report-comment',
          arguments: {
            'commentId': datum.attributes.objectId,
          },
        ).then((_) {
          _callNotification(datum.id);
          setState(() {
            _submitting = false;
          });
        });
        break;

      case 'repost':
        Navigator.pushNamed(
          context,
          'show-post',
          arguments: {
            'id': datum.attributes.objectId,
          },
        ).then((_) {
          _callNotification(datum.id);
          setState(() {
            _submitting = false;
          });
        });
        break;

      case 'notification_escuchamos':
        Navigator.pushNamed(
          context,
          'show-post',
          arguments: {
            'id': datum.attributes.objectId,
          },
        ).then((_) {
          _callNotification(datum.id);
          setState(() {
            _submitting = false;
          });
        });
        break;

      case 'blocked_post':
        Navigator.pushNamed(
          context,
          'show-simple-post',
          arguments: {
            'postId': datum.attributes.objectId,
          },
        ).then((_) {
          _deleteNotification(datum.id);
          setState(() {
            _submitting = false;
          });
        });
        break;

      case 'report_post':
        Navigator.pushNamed(
          context,
          'show-report-post',
          arguments: {
            'postId': datum.attributes.objectId,
          },
        ).then((_) {
          _callNotification(datum.id);
          setState(() {
            _submitting = false;
          });
        });
        break;

      case 'share':
        Navigator.pushNamed(
          context,
          'show-share',
          arguments: {
            'id': datum.attributes.objectId,
          },
        ).then((_) {
          _callNotification(datum.id);
          setState(() {
            _submitting = false;
          });
        });
        break;

      case 'blocked_comment_report':
        Navigator.pushNamed(
          context,
          'show-comment',
          arguments: {
            'commentId': datum.attributes.objectId,
          },
        ).then((_) {
          _deleteNotification(datum.id);
          setState(() {
            _submitting = false;
          });
        });
        break;

      case 'resolved_comment':
        Navigator.pushNamed(
          context,
          'nested-comments',
          arguments: {
            'commentId': datum.attributes.objectId,
            'message': 'Comentario sin problemas',
          },
        ).then((_) {
          _deleteNotification(datum.id);
          setState(() {
            _submitting = false;
          });
        });
        break;

      case 'resolved_post':
        Navigator.pushNamed(
          context,
          'show-post',
          arguments: {
            'id': datum.attributes.objectId,
          },
        ).then((_) {
          _deleteNotification(datum.id);
          setState(() {
            _submitting = false;
          });
        });
        break;

      default:
        print('𓃡, guau guau');
        setState(() {
          _submitting = false;
        });
        break;
    }
  }

  @override
  void dispose() {
    notification.removeListener(_onNotificationChange);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.whiteapp,
      body: Stack(
        children: [
          Center(
            child: Column(
              children: <Widget>[
                if (_isAddButtonVisible)
                  if (widget.type == null) 
                    Row(
                      children: [
                        const Spacer(),
                        const Text(
                          'Marcar todas como leídas',
                          style: TextStyle(
                            fontSize: AppFond.notificationLabel,
                            fontWeight: FontWeight.w800,
                            color: AppColors.black,
                          ),
                          textScaleFactor: 1.0,
                        ),
                        IconButton(
                          onPressed: () {
                            _isRead();
                          },
                          icon: const Icon(
                            MaterialIcons.checkCircle,
                            color: AppColors.grey,
                            size: AppFond.iconSize,
                          ),
                        ),
                        const SizedBox(width: 5)
                      ],
                    )
                  else if (widget.reports == true && count != 0) 
                    Column( // Usamos un Column para manejar el espacio vertical
                    children: [
                      const SizedBox(height: 8.0), // Espacio arriba
                      Row(
                        children: [
                          const Spacer(),
                          const Text(
                            'Reportes sin resolver: ',
                            style: TextStyle(
                              fontSize: AppFond.notificationLabel, // Ajusta el tamaño a lo que necesites
                              fontWeight: FontWeight.w800,
                              color: AppColors.black,
                            ),
                            textScaleFactor: 1.0,
                          ),
                          Text(
                            '${count.toString()} ',
                            style: const TextStyle(
                              fontSize: AppFond.notificationLabel,
                              fontWeight: FontWeight.w700,
                              color: AppColors.black,
                            ),
                            textScaleFactor: 1.0,
                          ),
                          const Icon(
                            MaterialIcons.gpp_maybe,
                            color: AppColors.errorRed,
                            size: AppFond.iconSize,
                          ),
                          const SizedBox(width: 12.0),
                        ],
                      ),
                      const SizedBox(height: 8.0), // Espacio abajo
                    ],
                  ),
                  if (showPopup) const SizedBox(height: 10),
                  Expanded(
                    child: _isInitialLoading
                      ? CustomLoadingIndicator(color: AppColors.primaryBlue)
                      : notifications.isEmpty
                        ? const Center(
                            child: Text(
                              'No hay notificaciones.',
                              style: TextStyle(
                                fontSize: AppFond.subtitle,
                                color: AppColors.black,
                              ),
                              textScaleFactor: 1.0,
                            ),
                          )
                        : CustomRefreshIndicator(
                            onRefresh: _reload, 
                            child: ListView.builder(
                            controller: _scrollController,
                            itemCount: notifications.length + (_isLoading ? 1 : 0),
                            itemBuilder: (context, index) {
                              if (index == notifications.length) {
                                return SizedBox(
                                  height: 60.0,
                                  child: Center(
                                    child: CustomLoadingIndicator(
                                        color: AppColors.primaryBlue),
                                  ),
                                );
                              }
                              final datum = notifications[index];
                              final user = datum.relationships.user;
                              bool isVerified = user?.groupId != null &&
                                  (user!.groupId!.contains(1) ||
                                      user.groupId!.contains(2));
                              return NotificationListView(
                                username: user?.username,
                                profileImage: user?.profilePhotoUrl,
                                message: datum.attributes.message,
                                isVerified: isVerified,
                                isRead: datum.attributes.isRead,
                                receiverUser: datum.relationships.receiverUser?.username,
                                createdAt: datum.attributes.createdAt,
                                onDeleteTap: () {
                                  if (widget.type == null) {
                                    _deleteNotification(datum.id);
                                  }
                                },
                                onPressed: () async {
                                  if (datum.attributes.isRead == false && widget.type == null) {
                                    _submitting = true;
                                    String model = datum.attributes.modelName;
                                    int objectId = datum.attributes.objectId;
                                    int id = datum.id;
                                    _youSaw(model, objectId, id);
                                  }

                                  bool paste = await _callNotification(datum.id);

                                  if (paste == true) {
                                    await redirect(context, datum);
                                  }

                                  await _callNotification(datum.id);
                                },
                              );
                            },
                            padding: EdgeInsets.only(
                                bottom: _hasMorePages ? 0 : 70.0),
                          ),
                        )
                  ),
              ],
            ),
          ),
          if (showPopup && widget.type == null)
            Positioned(
              top: 5,
              left: 0,
              right: 0,
              child: NotificationPopup(
                message: '¡Tienes nuevas notificaciones!',
                onDismiss: () {
                  _reload();
                },
              ),
            ),
        ],
      ),
    );
  }
}
