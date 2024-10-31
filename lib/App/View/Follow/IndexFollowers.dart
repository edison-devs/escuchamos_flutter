
import 'package:escuchamos_flutter/Api/Response/ErrorResponse.dart';
import 'package:escuchamos_flutter/App/Widget/Dialog/SuccessAnimation.dart';
import 'package:flutter/material.dart';
import 'package:escuchamos_flutter/Api/Response/InternalServerError.dart';
// import 'package:escuchamos_flutter/App/Widget/Ui/Button.dart';
import 'package:escuchamos_flutter/Api/Model/FollowModels.dart';
import 'package:escuchamos_flutter/App/Widget/Dialog/PopupWindow.dart';
import 'package:escuchamos_flutter/Api/Command/FollowCommand.dart';
import 'package:escuchamos_flutter/Api/Service/FollowService.dart';
import 'package:escuchamos_flutter/App/Widget/VisualMedia/User/UserListView.dart';
import 'package:escuchamos_flutter/Constants/Constants.dart';
import 'package:escuchamos_flutter/App/Widget/VisualMedia/Loading/LoadingBasic.dart';

class IndexFollowers extends StatefulWidget {
  String? searchFollowing_;
  int page = 1;
  int followedUserId;
  VoidCallback? onFetchFollowers;
  int? highlightId;

  IndexFollowers({
    this.searchFollowing_,
    this.onFetchFollowers,
    this.highlightId,
    required this.followedUserId
      });

  @override
  _IndexFollowersState createState() => _IndexFollowersState();
}

class _IndexFollowersState extends State<IndexFollowers> {
  final filters = {
    'pag': '10',
    'page': null,
    'search_following': null,
    'followed_user_id': null,
    'highlight_id':null,
  };

  List<Datum> follows = [];
  late ScrollController _scrollController;
  bool _isLoading = false;
  bool _hasMorePages = true;
  bool _isInitialLoading = true;

  void reloadView() {
    setState(() {
      widget.page = 1;
      follows.clear();
      _hasMorePages = true;
      _isInitialLoading = true;
    });
    fetchFollows();
  }

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()
      ..addListener(() {
        if (_scrollController.position.pixels ==
            _scrollController.position.maxScrollExtent) {
          if (!_isLoading && _hasMorePages) {
            setState(() {
              widget.page++;
              fetchFollows();
            });
          }
        }
      });
    fetchFollows();
  }

  Future<void> fetchFollows() async {
    if (_isLoading || !_hasMorePages) return;

    setState(() {
      _isLoading = true;
    });

    if (_isInitialLoading) {
      setState(() {
        _isInitialLoading = true;
      });
    }

    if (widget.searchFollowing_?.isNotEmpty ?? false) {
      filters['search_following'] = widget.searchFollowing_;
    }

    if(widget.highlightId != null) {
      filters['highlight_id'] = widget.highlightId.toString();
    }

    filters['page'] = widget.page.toString();
    filters['followed_user_id'] = widget.followedUserId.toString();

    final userCommand = FollowsCommandIndex(FollowsIndex(), filters);

    try {
      var response = await userCommand.execute();

      if (mounted) {
        if (response is FollowsModel) {
          setState(() {
            follows.addAll(response.results.data);
            _hasMorePages = response.next != null && response.next!.isNotEmpty;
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
    _scrollController.dispose();
    super.dispose();
  }

@override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.whiteapp,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Expanded(
              child: _isInitialLoading
                ? CustomLoadingIndicator(color: AppColors.primaryBlue)
                : follows.isEmpty
                  ? const Center(
                    child: Text(
                      'Sin resultados.',
                      style: TextStyle(
                        fontSize: AppFond.subtitle,
                        color: AppColors.black,
                      ),
                      textScaleFactor: 1.0
                    ),
                  )
                : ListView.builder(
                  controller: _scrollController,
                  itemCount: follows.length + (_isLoading ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index == follows.length) {
                      return SizedBox(
                        height: 60.0,
                        child: Center(
                          child: CustomLoadingIndicator(
                              color: AppColors.primaryBlue),
                        ),
                      );
                    }
                    final list = follows[index];
                    final followingUser = list.attributes.followingUser;
                    bool isVerified = followingUser.groupId != null && 
                      (followingUser.groupId!.contains(1) || followingUser.groupId!.contains(2));
                    return UserListView(
                      nameUser:
                          followingUser.name,
                      usernameUser: followingUser.username,
                      profilePhotoUser: followingUser.profilePhotoUrl ?? '',
                      onTap: () {
                        final userId = followingUser.id;
                        Navigator.pushNamed(
                          context,
                          'profile',
                          arguments: {'showShares': false, 'userId': userId},
                        );
                      },
                      onPhotoUserTap:() {
                        final userId = followingUser.id;
                        Navigator.pushNamed(
                          context,
                          'profile',
                          arguments: {'showShares': false, 'userId': userId},
                        );
                      },
                      isVerified: isVerified,
                    );
                  },
                  // padding: EdgeInsets.only(bottom: _hasMorePages ? 0 : 70.0),
                ),
            ),
          ],
        ),
      ),
    );
  }
}
