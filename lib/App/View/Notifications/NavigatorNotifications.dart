import 'package:escuchamos_flutter/Api/Response/ErrorResponse.dart';
import 'package:escuchamos_flutter/App/Widget/Dialog/SuccessAnimation.dart';
import 'package:flutter/material.dart';
import 'package:escuchamos_flutter/Constants/Constants.dart';
import 'package:escuchamos_flutter/Api/Command/UserCommand.dart';
import 'package:escuchamos_flutter/Api/Service/UserService.dart';
import 'package:escuchamos_flutter/Api/Model/UserModels.dart';
import 'package:escuchamos_flutter/App/Widget/Dialog/PopupWindow.dart';
import 'package:escuchamos_flutter/App/Widget/VisualMedia/ProfileAvatar.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:escuchamos_flutter/App/View/Notifications/Index.dart';

final FlutterSecureStorage _storage = FlutterSecureStorage();

class NavigatorNotifications extends StatefulWidget {
  final String? initialTab;
  NavigatorNotifications(this.initialTab);

  @override
  _NavigatorNotificationsState createState() => _NavigatorNotificationsState();
}

class _NavigatorNotificationsState extends State<NavigatorNotifications> {
  late int _initialIndex;
  UserModel? _user;
  String? username;
  bool _isUserCalled = false;
  int? groupId;
  bool isVerified = false;
  String? imageProvider;

  String? _getFileUrlByType(String type) {
    try {
      final file = _user?.data.relationships.files.firstWhere(
        (file) => file.attributes.type == type,
      );
      return file?.attributes.url;
    } catch (e) {
      print("Error retrieving file URL: $e");
      return null;
    }
  }

  Future<void> _callUser() async {
    final id = await _storage.read(key: 'user') ?? '';
    if (id.isEmpty) return;

    final userCommand = UserCommandShow(UserShow(), int.parse(id));

    try {
      final response = await userCommand.execute();
      if (mounted) {
        if (response is UserModel) {
          setState(() {
            _user = response;
            username = _user!.data.attributes.username;
            groupId = _user!.data.relationships.groups[0].id;
            isVerified = groupId == 1 || groupId == 2;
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
        } else {
          _showErrorDialog(response.message);
        }
      }
    } catch (e) {
      print("Error calling user: $e");
      if (mounted) {
        _showErrorDialog('Espera un poco, pronto lo solucionaremos.');
      }
    } finally {
      setState(() {
        _isUserCalled = true;
      });
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => PopupWindow(
        title: 'Error',
        message: message,
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _callUser();
    _initialIndex = widget.initialTab == 'notificaciones' ? 0 : 1;
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: isVerified ? 3 : 2,
      initialIndex: _initialIndex,
      child: Scaffold(
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(100.0),
          child: AppBar(
            backgroundColor: AppColors.whiteapp,
            elevation: 0,
            title: Row(
              children: [
                ProfileAvatar(
                  avatarSize: 30.0,
                  iconSize: 15.0,
                  imageProvider: imageProvider != null
                      ? NetworkImage(imageProvider!)
                      : null,
                  onPressed: () {
                    final userId = _user!.data.id;
                    Navigator.pushNamed(
                      context,
                      'profile',
                      arguments: {'showShares': false, 'userId': userId},
                    ).then((_) {
                      _callUser();
                    });
                  },
                ),
                const SizedBox(width: 8.0),
                const Expanded(
                  child: const Text(
                    'Notificaciones',
                    style: TextStyle(
                      fontSize: AppFond.title,
                      fontWeight: FontWeight.w800,
                      color: AppColors.black,
                    ),
                    textScaleFactor: 1.0,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            bottom: TabBar(
              isScrollable: false,
              labelColor: AppColors.primaryBlue,
              unselectedLabelColor: AppColors.black,
              indicator: const UnderlineTabIndicator(
                borderSide: BorderSide(
                  color: AppColors.primaryBlue,
                  width: 3.0,
                ),
                insets: EdgeInsets.symmetric(horizontal: 16.0),
              ),
              tabs: [
                const Tab(
                  child: Text(
                    'Tú',
                    style: TextStyle(
                      fontSize: 13.0,
                    ),
                    textScaleFactor: 1.0,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const Tab(
                  child: Text(
                    'EscuChamos',
                    style: TextStyle(
                      fontSize: 13.0,
                    ),
                    textScaleFactor: 1.0,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (isVerified)
                  const Tab(
                    child: Text(
                      'Reportes',
                      style: TextStyle(
                        fontSize: 13.0,
                      ),
                      textScaleFactor: 1.0,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
            ),
          ),
        ),
        body: _isUserCalled
            ? TabBarView(
                children: [
                  IndexNotifications(),
                  IndexNotifications(type: 'notification_escuchamos'),
                  if (isVerified) IndexNotifications(type: 'report_', reports: true),
                ],
              )
            : Container(
                color: AppColors.whiteapp,
              ),
      ),
    );
  }
}
