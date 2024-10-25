import 'package:flutter/material.dart';
import 'package:escuchamos_flutter/App/Widget/Dialog/SuccessAnimation.dart';
import 'package:escuchamos_flutter/App/Widget/Dialog/PopupWindow.dart';
import 'package:escuchamos_flutter/Api/Response/SuccessResponse.dart';
import 'package:escuchamos_flutter/Api/Service/NotificationService.dart';
import 'package:escuchamos_flutter/Api/Command/NotificationCommand.dart';
import 'package:escuchamos_flutter/Api/Model/NotificationModels.dart';
import 'package:escuchamos_flutter/Api/Service/NotificationLive.dart';
import 'package:escuchamos_flutter/App/Widget/VisualMedia/NotificationPopup.dart';
import 'package:escuchamos_flutter/Constants/Constants.dart';
import 'package:escuchamos_flutter/App/Widget/VisualMedia/Loading/LoadingBasic.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:escuchamos_flutter/Api/Response/InternalServerError.dart';
import 'package:escuchamos_flutter/App/Widget/VisualMedia/Notification/NotificationListView.dart';
import 'package:escuchamos_flutter/App/Widget/VisualMedia/Loading/LoadingScreen.dart';
import 'package:escuchamos_flutter/App/Widget/VisualMedia/ProfileAvatar.dart';
import 'package:escuchamos_flutter/Api/Command/UserCommand.dart';
import 'package:escuchamos_flutter/Api/Service/UserService.dart';
import 'package:escuchamos_flutter/Api/Model/UserModels.dart' as user_model;

final FlutterSecureStorage _storage = FlutterSecureStorage();

class IndexNotifications extends StatefulWidget {
  int page = 1;
  String? type;

  IndexNotifications({
    this.type,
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
  user_model.UserModel? _user;
  String? imageProvider;

  @override
  void initState() {
    super.initState();
    _callUser();
    setState(() {
      widget.page = 1;
    });

    _IsSeen();  //quitar esto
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
    setState(() {
      widget.page = 1;
      notifications.clear();
      _hasMorePages = true;
      _isInitialLoading = true;
    });
    await fetchNotifications();
  }

  String? _getFileUrlByType(String type) {
    try {
      final file = _user?.data.relationships.files.firstWhere(
        (file) => file.attributes.type == type,
      );
      return file!.attributes.url;
    } catch (e) {
      return null; // Retorna null si no se encuentra el archivo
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
        } else {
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

  Future<void> _IsSeen() async {
    final isSeenCommand = IsSeenCommand(IsSeenService());
    try {
      final response = await isSeenCommand.execute();
      if (mounted) {
        if (response is SuccessResponse) {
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
    filters['receiver_user_id'] = id.toString();

    final nofiticationCommand = NotificationCommandIndex(NotificationIndex(), filters);

    try {
      var response = await nofiticationCommand.execute();

      if (!mounted) return;

      if (response is NotificationsModel) {
        setState(() {
          notifications.addAll(response.results.data);
          _hasMorePages = response.next != null && response.next!.isNotEmpty;
        });
      } else {
        if (mounted) {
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
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _isInitialLoading = false;
        });
      }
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
                  Container(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      mainAxisAlignment:
                          MainAxisAlignment.start, // Alinear al inicio
                      children: [
                        ProfileAvatar(
                          avatarSize: 30.0,
                          iconSize: 15.0,
                          imageProvider: imageProvider != null
                            ? NetworkImage(imageProvider!)
                            : null,
                          onPressed: () {
                          },
                        ),
                        const SizedBox(
                            width: 8.0),
                        const Text(
                          'Notificaciones',
                          style: TextStyle(
                            fontSize: AppFond.title,
                            fontWeight: FontWeight.w800,
                            color: AppColors.black,
                          ),
                          textScaleFactor: 1.0,
                        ),
                      ],
                    ),
                  ),
                  const Divider(
                    thickness: 1,
                    color: AppColors.inputLigth,
                    indent: 16,
                    endIndent: 16,
                  ),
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
                            : ListView.builder(
                                controller: _scrollController,
                                itemCount:
                                notifications.length + (_isLoading ? 1 : 0),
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
                                  );
                                },
                                padding: EdgeInsets.only(bottom: _hasMorePages ? 0 : 70.0),
                              ),
                  ),
                ],
              ),
            ),
            if (showPopup)
              Positioned(
                top: 6,
                left: 0,
                right: 0,
                child: NotificationPopup(
                  message: '¡Tienes nuevas notificaciones!',
                  onDismiss: () {
                    setState(() {
                      showPopup = false;
                    });
                  },
                ),
              ),
          ],
        ),
      );
    }
  }

