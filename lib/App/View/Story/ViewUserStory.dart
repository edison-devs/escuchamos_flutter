import 'package:escuchamos_flutter/Api/Command/StoryCommand.dart';
import 'package:escuchamos_flutter/Api/Model/StoryViewModels.dart';
import 'package:escuchamos_flutter/Api/Response/ErrorResponse.dart';
import 'package:escuchamos_flutter/Api/Response/InternalServerError.dart';
import 'package:escuchamos_flutter/Api/Service/StoryService.dart';
import 'package:escuchamos_flutter/App/Widget/Dialog/PopupWindow.dart';
import 'package:escuchamos_flutter/App/Widget/Dialog/SuccessAnimation.dart';
import 'package:escuchamos_flutter/App/Widget/VisualMedia/Loading/LoadingBasic.dart';
import 'package:escuchamos_flutter/App/Widget/VisualMedia/Story/UserInfo.dart';
import 'package:escuchamos_flutter/Constants/Constants.dart';
import 'package:flutter/material.dart';

class ViewUserStory extends StatefulWidget {
  final String? storyId; // Aceptar storyId en el constructor

  ViewUserStory({Key? key, this.storyId}) : super(key: key);
  @override
  _ViewUserStoryState createState() => _ViewUserStoryState();
}

class _ViewUserStoryState extends State<ViewUserStory> {
  List<Datum> storyViews = [];
  late ScrollController _scrollController;
  bool _isLoading = false;
  bool _hasMorePages = true;
  bool _isInitialLoading = true;
  int page = 1;

  final filters = {
    'pag': '10',
    'page': null,
    'story_id': null,
  };

    @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()
      ..addListener(() {
        if (_scrollController.position.pixels == _scrollController.position.maxScrollExtent) {
          if (_hasMorePages && !_isLoading) {
            fetchStoryViews();
          }
        }
      });
    fetchStoryViews();
  }

  Future<void> fetchStoryViews() async {
    if (_isLoading || !_hasMorePages) return;

    setState(() {
      _isLoading = true;
    });

    if (widget.storyId != null) {
      filters['story_id'] = widget.storyId?.toString();
    }

    filters['page'] = page.toString();

    final storyViewCommand = StoryViewCommandIndex(StoryViewIndex(), filters);

    try {
      var response = await storyViewCommand.execute();

      if (response is StoryViewsModel) {
        setState(() {
          storyViews.addAll(response.results.data);
          _hasMorePages = response.next != null && response.next!.isNotEmpty;
          page++;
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
            title: response is InternalServerError ? 'Error de servidor' : 'Error de conexión',
            message: response.message,
          ),
        );
      }
    } catch (e) {
      print(e);
        showDialog(
          context: context,
          builder: (context) => PopupWindow(
            title: 'Error de Flutter',
            message: 'Espera un poco, pronto lo solucionaremos.',
          ),
        );
      }
    finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _isInitialLoading = false;
        });
      }
    }
  }


  @override
  Widget build(BuildContext context) {
    final double screenHeight = MediaQuery.of(context).size.height;
    final double statusBarHeight = MediaQuery.of(context).padding.top;
    final double maxHeight = (screenHeight - statusBarHeight) * 0.5;

    return DraggableScrollableSheet(
      initialChildSize: 0.5,
      minChildSize: 0.5,
      maxChildSize: maxHeight / screenHeight,
      builder: (context, scrollController) {
        return Container(
          decoration:const  BoxDecoration(
            color: AppColors.whiteapp,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24.0)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 8.0),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[400],
                  borderRadius: BorderRadius.circular(2.0),
                ),
              ),
              Expanded(
                child: _isInitialLoading // Verifica si estamos cargando
                  ? CustomLoadingIndicator(color: AppColors.primaryBlue) // Muestra el indicador de carga
                  : storyViews.isEmpty
                    ? const Center(
                        child: Text(
                          'No hay vistos.',
                          style: TextStyle(
                            fontSize: AppFond.subtitle,
                            color: AppColors.black,
                          ),
                          textScaleFactor: 1.0,
                        ),
                      )
                  : ListView.builder(
                  controller: scrollController,
                  itemCount: storyViews.length,
                  itemBuilder: (context, index) {
                    final view = storyViews[index];
                    return Padding(
                      padding: const EdgeInsets.only(left: 20.0, top: 8, bottom: 8), // Padding de 16 en izquierda y arriba
                      child: UserInfoWidget(
                        username: view.relationships.user.username,
                        profileAvatarUrl: view.relationships.user.profilePhotoUrl,
                        createdAt: view.attributes.createdAt,
                        isVerified: view.relationships.user.groupId?.contains(1) == true || view.relationships.user.groupId?.contains(2) == true, 
                        onProfileTap:  () {
                          int userId = view.relationships.user.id;
                          Navigator.pushNamed(
                            context,
                            'profile',
                            arguments: {'showShares': false, 'userId': userId},
                          );
                        }, 
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
