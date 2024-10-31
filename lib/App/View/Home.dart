import 'dart:io';
import 'package:escuchamos_flutter/Api/Command/StoryCommand.dart';
import 'package:escuchamos_flutter/Api/Model/StoryModels.dart';
import 'package:escuchamos_flutter/Api/Response/ErrorResponse.dart';
import 'package:escuchamos_flutter/Api/Response/SuccessResponse.dart';
import 'package:escuchamos_flutter/Api/Service/StoryService.dart';
import 'package:escuchamos_flutter/App/Widget/Dialog/SuccessAnimation.dart';
import 'package:escuchamos_flutter/App/Widget/VisualMedia/Icons.dart';
import 'package:escuchamos_flutter/App/Widget/Dialog/PopupWindow.dart';
import 'package:escuchamos_flutter/App/Widget/VisualMedia/Loading/LoadingBasic.dart';
import 'package:escuchamos_flutter/App/Widget/VisualMedia/Story/CustomStoryPopup.dart';
import 'package:escuchamos_flutter/App/Widget/VisualMedia/Story/FilePreviewStory.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/material.dart';
import 'package:escuchamos_flutter/Api/Command/UserCommand.dart';
import 'package:escuchamos_flutter/Api/Service/UserService.dart';
import 'package:escuchamos_flutter/Api/Model/UserModels.dart' as user_model;
import 'package:escuchamos_flutter/Constants/Constants.dart';
import 'package:escuchamos_flutter/App/View/User/Profile/NavigatorUser.dart';
import 'package:escuchamos_flutter/App/Widget/VisualMedia/Story/StoryListView.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart'; // Actualiza con la ruta correcta
import 'package:image/image.dart' as img;

FlutterSecureStorage _storage = FlutterSecureStorage();

class Home extends StatefulWidget {
  @override
  _HomeState createState() => _HomeState();
}

class _HomeState extends State<Home> {
  user_model.UserModel? _user;
  int _id = 0;
  StoryGroupedModel? _story;
  String? _username;
  String? _profilePhotoUrl;
  bool _showAddIcon = false;
  bool _showBorder = false;
  bool? _isGradientBorder;
  List<Datum> stories = [];
  late ScrollController _scrollController;
  bool _isLoading = false;
  bool _hasMorePages = true;
  bool _initialLoading = true;
  int page = 1;
  bool submitting = false; // Variable para el checkbox
  bool _isVerified = false; // Variable para el checkbox

  final filters = {
    'pag': '10',
    'page': null,
  };

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()
      ..addListener(() {
        if (_scrollController.position.pixels == _scrollController.position.maxScrollExtent) {
          if (_hasMorePages && !_isLoading) {
            fetchStories();
          }
        }
      });
    _getData().then((_) {
      _callUser();
      _callStory();
    });
    fetchStories();
  }

  Future<void> reloadView() async {
    setState(() {
      page = 1;
      stories.clear();
      _hasMorePages = true;
      _initialLoading = true;
    });
  fetchStories();
  }

  Future<void> _getData() async {
    final id = await _storage.read(key: 'user') ?? '';

    setState(() {
      _id = int.parse(id);
    });
  }

  Future<void> _callUser() async {
    final userCommand = UserCommandShow(UserShow(), _id);

    try {
      final response = await userCommand.execute();

      if (mounted) {
        if (response is user_model.UserModel) {
          setState(() {
            _user = response;
            _username = _user!.data.attributes.username;
            _profilePhotoUrl = _getFileUrlByType('profile');
            _isVerified = _story?.data.user.groupId?.contains(1) == true ||
            _story?.data.user.groupId?.contains(2) == true; 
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

  String? _getFileUrlByType(String type) {
    try {
      final file = _user?.data.relationships.files.firstWhere(
        (file) => file.attributes.type == type,
      );
      return file?.attributes.url;
    } catch (e) {
      return null;
    }
  }


  Future<void> _callStory() async {
    final storyCommand = StoryGroupedCommandShow(StoryGroupedShow(), _id);
    try {
      final response = await storyCommand.execute();
      if (mounted) {
        if (response is StoryGroupedModel) {
          setState(() {
            _showBorder = true;
            _showAddIcon = false;
            _story = response; // Establecer _post aquí
            _isGradientBorder = _story?.data.allRead;
          });
        } else if (response is SimpleErrorResponse){
          setState(() {
            _showAddIcon = true;
            _showBorder = false;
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

  Future<void> fetchStories() async {
    if (_isLoading || !_hasMorePages) return;

    setState(() {
      _isLoading = true;
    });

    filters['page'] = page.toString();

    final storyCommand = StoryCommandIndex(StoryIndex(), filters);

    try {
      var response = await storyCommand.execute();

      if (response is StoriesModel) {
        setState(() {
          stories.addAll(response.results.data);
          _hasMorePages = response.next != null && response.next!.isNotEmpty;
          page++;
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
          showDialog(
            context: context,
            builder: (context) => PopupWindow(
              title: 'Error', 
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
          _initialLoading = false;
        });
      }
    }
  }

  Future<void> _pickMedia(BuildContext context) async {
    final ImagePicker _picker = ImagePicker(); // Inicializa el ImagePicker
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (BuildContext context) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.whiteapp,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24.0)),
          ),
          padding: EdgeInsets.zero,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(
                  CupertinoIcons.photo_camera_solid,
                  size: AppFond.iconShare,
                  color: AppColors.black,
                ),
                title: const Text(
                  'Tomar Foto',
                  style: TextStyle(fontSize: AppFond.subtitle, color: AppColors.black),
                  textScaleFactor: 1.0,
                ),
                onTap: () async {
                  // Abrir la cámara
                  final XFile? pickedFile = await _picker.pickImage(source: ImageSource.camera);
                  if (pickedFile != null) {
                    // Aquí puedes manejar la imagen capturada, por ejemplo, pasándola a tu widget ImagePreview
                    Navigator.pop(context); // Cierra el modal
                    Navigator.pop(context); // Cierra el modal
                    _showImagePreview(File(pickedFile.path)); // Llama a la función para mostrar la vista previa
                  }
                },
              ),
              ListTile(
                leading: const Icon(
                  CupertinoIcons.photo_fill,
                  size: AppFond.iconShare,
                  color: AppColors.black,
                ),
                title: const Text(
                  'Elegir Foto Existente',
                  style: TextStyle(fontSize: AppFond.subtitle, color: AppColors.black),
                  textScaleFactor: 1.0,
                ),
                onTap: () async {
                  // Abrir la galería
                  final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery);
                  if (pickedFile != null) {
                    // Aquí puedes manejar la imagen seleccionada
                    Navigator.pop(context); // Cierra el modal
                    Navigator.pop(context); // Cierra el modal
                    _showImagePreview(File(pickedFile.path)); // Llama a la función para mostrar la vista previa
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showImagePreview(File image) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FilePreviewStory(
          image: image,
          username: _username ?? '...', // Cambia esto según tus necesidades
          profileAvatarUrl: _profilePhotoUrl, // Cambia esto según tus necesidades
          onConfirm: ()  async {
            final compressedImage = await _compressImage(image);
            await _storyCreate(compressedImage);
          },
          onCancel: () {
            Navigator.pop(context); // Cierra el modal
          },
          isVerified: _isVerified,
        ),
      ),
    );
  }

  Future<File> _compressImage(File file) async {
    final originalImage = img.decodeImage(await file.readAsBytes());

    // Redimensionar la imagen
    final resizedImage =
        img.copyResize(originalImage!, width: 800); // Ajusta según necesites

    // Codificar la imagen redimensionada a bytes
    final compressedBytes =
        img.encodeJpg(resizedImage, quality: 80); // Ajusta la calidad

    // Crear un archivo temporal para la imagen comprimida
    final tempFile = File('${file.parent.path}/temp_compressed.jpg');
    await tempFile.writeAsBytes(compressedBytes);

    return tempFile; // Devuelve el archivo comprimido
  }

  Future<void> _storyCreate(File image) async {
    setState(() {
      submitting = true; // Activa el indicador de carga
    });
    try {

      var response = await StoryCommandCreate(StoryCreate()).execute(
        file: image,
      );

      if (response is SuccessResponse) {
        Navigator.pop(context); // Cierra el modal
        _callStory();
        // showDialog(
        //   context: context,
        //   builder: (context) => AutoClosePopup(
        //     child: SuccessAnimationWidget(), // Aquí se pasa la animación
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
      } else
        await showDialog(
          context: context,
          builder: (context) => AutoClosePopupFail(
            child: const FailAnimationWidget(), // Aquí se pasa la animación
            message: response.message,
          ),
        );
    } catch (e) {
      showDialog(
        context: context,
        builder: (context) => PopupWindow(
          title: 'Error',
          message: e.toString(),
        ),
      );
    } finally {
      setState(() {
        submitting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.whiteapp,
      body: CustomScrollView(
        slivers: [
          // Sección de historias desplazables horizontalmente
          SliverToBoxAdapter(
            child: Container(
              height: 100, // Ajusta la altura según lo necesites
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: ListView.builder(
                scrollDirection: Axis.horizontal, // Desplazamiento horizontal
                controller: _scrollController, // Controlador del scroll
                itemCount: stories.length + 1 + (_isLoading ? 1 : 0), // +1 para la historia personalizada del usuario
                itemBuilder: (context, index) {
                  if (index == 0) {
                    // Mostrar la historia personalizada del usuario (el primer elemento)
                    return StoryList(
                      profilePhotoUser: _profilePhotoUrl ?? '',
                      username: _username ?? '...',
                      showAddIcon: _showAddIcon,
                      isGradientBorder: _isGradientBorder ?? true,
                      showBorder: _showBorder,
                      isMyStory: true,
                      onIconTap: () {
                        showDialog(
                          context: context,
                          barrierDismissible: false,
                          builder: (BuildContext context) {
                            return AlertDialog(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24.0), // Bordes redondeados
                              ),
                              backgroundColor: AppColors.whiteapp,
                              contentPadding: const EdgeInsets.all(16.0),
                              content: DialogContent(
                                title: 'Crear Historia',
                                onClose: () {
                                  Navigator.of(context).pop(); // Cierra el diálogo
                                },
                                onOptionSelected: () {
                                  _pickMedia(context);
                                },
                              ),
                            );
                          },
                        );
                      },
                      onStoryTap: () async{
                        int userId = _id;
                        Navigator.pushNamed(
                          context,
                          'show-story',
                          arguments: {
                            'userId': userId,
                          }); 
                          await Future.delayed(Duration(seconds: 5));          
                          _callStory(); 
                      },
                    );
                  }
                  if (_initialLoading) {
                    return const SizedBox(); // Evita mostrar cualquier cosa durante la carga inicial.
                  }

                  if (index == stories.length + 1) {
                    // Mostrar un indicador de carga al final de la lista si está cargando más historias y no es la carga inicial
                    return SizedBox(
                      width: 60.0,
                      child: Center(
                        child: CustomLoadingIndicator(color: AppColors.primaryBlue),
                      ),
                    );
                  }
                  // Mostrar la historia correspondiente en cada índice después de la historia del usuario
                  final story = stories[index - 1]; // Restar 1 porque el primer elemento es la historia del usuario
                  return StoryList(
                    profilePhotoUser: story.user.profilePhotoUrl, 
                    username: story.user.username,
                    isGradientBorder: story.allRead,
                    onStoryTap: () async {
                      await Navigator.pushNamed(
                        context,
                        'index-stories',
                        arguments: {
                          'page': index,
                        },
                      );
                      await Future.delayed(Duration(milliseconds: 500));
                      reloadView(); 
                    },
                  );
                },
              ),
            ),
          ),
          // Espacio para el contenido principal
          SliverFillRemaining(
            child: NavigatorUser(
              initialTab: 'posts',
            ),
          ),
        ],
      ),
    );
  }

}