import 'dart:async';
import 'package:escuchamos_flutter/Api/Command/StoryCommand.dart';
import 'package:escuchamos_flutter/Api/Model/StoryModels.dart';
import 'package:escuchamos_flutter/Api/Response/ErrorResponse.dart';
import 'package:escuchamos_flutter/Api/Response/InternalServerError.dart';
import 'package:escuchamos_flutter/Api/Response/SuccessResponse.dart';
import 'package:escuchamos_flutter/Api/Service/StoryService.dart';
import 'package:escuchamos_flutter/App/View/Story/ViewUserStory.dart';
import 'package:escuchamos_flutter/App/Widget/Dialog/PopupWindow.dart';
import 'package:escuchamos_flutter/App/Widget/Dialog/SuccessAnimation.dart';
import 'package:escuchamos_flutter/App/Widget/VisualMedia/Icons.dart';
import 'package:escuchamos_flutter/App/Widget/VisualMedia/Story/FullScreemStory.dart';
import 'package:flutter/material.dart';
import 'package:escuchamos_flutter/Constants/Constants.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

FlutterSecureStorage _storage = FlutterSecureStorage();
class ShowStory extends StatefulWidget {
  final int userId;

  ShowStory({required this.userId});

  @override
  _ShowStoryState createState() => _ShowStoryState();
}

class _ShowStoryState extends State<ShowStory> {
  StoryGroupedModel? _story;
  String? _username;
  String? _profilePhotoUrl;
  List<Story> _stories = [];
  int _currentStoryIndex = 0;
  Timer? _timer; // Para el temporizador
  List<double> _progressList = []; // Progreso de cada historia
  bool _isPaused = false; // Estado de pausa del temporizador
  int _id = 0;
  int? _userId;
  int count = 0;
  List<int> _storyIdsList = []; 
  bool _isVerified = false; // Estado de pausa del temporizador

  ValueNotifier<int> currentStoryId = ValueNotifier<int>(0);

  @override
  void initState() {
    super.initState();
    _getData();
    _callStory();
  }

  @override
  void dispose() {
    if (mounted) {
      _postStoryView(); // Llama a la función para registrar la vista de la historia
    }
    _timer?.cancel(); // Cancelar el temporizador cuando se destruya el widget
    currentStoryId.dispose(); // Limpiar el ValueNotifier
    super.dispose();
  }

  Future<void> _getData() async {
    final id = await _storage.read(key: 'user') ?? '';

    setState(() {
      _id = int.parse(id);
    });
  }

  Future<void> _callStory() async {
    final storyCommand = StoryGroupedCommandShow(StoryGroupedShow(), widget.userId);
      try {
          final response = await storyCommand.execute();
          if (mounted) {
              if (response is StoryGroupedModel) {
                  setState(() {
                      _story = response;
                      _userId = _story?.data.user.id;
                      _username = _story?.data.user.username;
                      _profilePhotoUrl = _story?.data.user.profilePhotoUrl;
                      _stories = _story?.data.stories ?? [];
                      _isVerified = _story?.data.user.groupId?.contains(1) == true ||
                      _story?.data.user.groupId?.contains(2) == true;
                      
                      // Inicializar lista de progreso
                      _progressList = List<double>.filled(_stories.length, 0.0); 

                       // Marcar las historias ya vistas en el progreso
                      for (int i = 0; i < _stories.length; i++) {
                        if (_stories[i].isRead) {
                          _progressList[i] = 1.0; // Marca como llena si ya fue vista
                        } else {
                          _progressList[i] = 0.0; // Asegúrate de que el progreso de las historias no vistas empiece en 0.0
                          // Aquí encontramos la primera historia no vista
                          _currentStoryIndex = i; // Establece el índice en la primera historia no vista
                          break; // Salimos del bucle una vez encontrado
                        }
                      }
                  });
                  // Iniciar el temporizador para cambiar historias
                  _startTimer();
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
                          title: response is InternalServerError ? 'Error' : 'Error de Conexión',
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

  Future<void> _postStoryView() async {
    try {
      var response = await StoryViewCommandPost(StoryViewPost()).execute(_storyIdsList);
      if (response is SuccessResponse) {
        print('Solicitud exitosa $response');
      } else if (response == 1) {
        print('Solicitud exitosa, pero sin contenido (204)');
      } else if (response is ApiError){
        showDialog(
          context: context,
          builder: (context) => AutoClosePopup(
            child: const ApiErrorAnimationWidget(),
            message: response.message,
          ),
        );
      }else {
        await showDialog(
          context: context,
          builder: (context) => AutoClosePopupFail(
            child: const FailAnimationWidget(),
            message: response.message,
          ),
        );
      }
    } catch (e) {
      print(e);
      showDialog(
        context: context,
        builder: (context) => PopupWindow(
          title: 'Error',
          message: e.toString(),
        ),
      );
    }
  }

  Future<void> _deleteStory(int id) async {
    try {
      var response = await DeleteCommandStory(StoryDelete()).execute(id: id);

      if (response is SuccessResponse) {
        _stories.removeWhere((story) => story.id == id);

        if (_stories.isEmpty) {
          // Si no quedan historias, cierra la vista actual
          Navigator.pop(context);
        } else {
          // Si aún quedan historias, ajustar el índice actual
          if (_currentStoryIndex >= _stories.length) {
            _currentStoryIndex = _stories.length - 1; // Ajustar a la última historia
          }
          currentStoryId.value = _stories[_currentStoryIndex].id; // Actualiza el ID de la historia actual
        }
        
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
          builder: (context) => AutoClosePopup(
            child: const ApiErrorAnimationWidget(),
            message: response.message,
          ),
        );
      }else {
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

  Future<void> _countStory() async {
    final countStoryCommand = CountStoryCommand(CountStoryService());
    try {
      final response = await countStoryCommand.execute(currentStoryId.value);
      if (mounted) {
        if (response is SuccessResponse) {
          setState(() {
            count = response.message;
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
  
  void _resetTimer() {
    _startTimer(); // Reiniciar el temporizador
  }

  void _startTimer() {
    _timer?.cancel(); // Cancelar el temporizador anterior
    _progressList[_currentStoryIndex] = 0.0; // Reiniciar el progreso para la historia actual

    // Actualizar el ID de la historia actual
    currentStoryId.value = _stories[_currentStoryIndex].id;

    // Agregar el ID a la lista solo si no ha sido leído
    if (!_stories[_currentStoryIndex].isRead && currentStoryId.value != 0 && !_storyIdsList.contains(currentStoryId.value)) {
      _storyIdsList.add(currentStoryId.value);
    }

    if (currentStoryId.value != 0) {
        _countStory();  // Asegúrate de que esta función esté correctamente definida como `async`
    }

    _timer = Timer.periodic(Duration(milliseconds: 50), (timer) {
      if (!_isPaused) { // Solo actualizar si no está pausado
        if (_progressList[_currentStoryIndex] < 1.0) {
          setState(() {
            _progressList[_currentStoryIndex] += 0.01; // Incrementar el progreso
          });
        } else {
          if (_currentStoryIndex < _stories.length - 1) {
            setState(() {
              _currentStoryIndex++; // Avanzar a la siguiente historia
              _progressList[_currentStoryIndex] = 0.0; // Reiniciar el progreso para la nueva historia
            });
            // Actualizar el ID de la historia actual
            currentStoryId.value = _stories[_currentStoryIndex].id;

            if (!_stories[_currentStoryIndex].isRead && currentStoryId.value != 0 && !_storyIdsList.contains(currentStoryId.value)) {
              _storyIdsList.add(currentStoryId.value);
            }

            if (currentStoryId.value != 0) {
              _countStory();  // Asegúrate de que esta función esté correctamente definida como `async`
            }
          } else {
            _timer?.cancel(); // Cancelar el temporizador
            Navigator.of(context).pop(); // Cerrar la vista cuando se terminen las historias
          }
        }
      }
    });
  }

  void _nextStory() {
    if (_currentStoryIndex < _stories.length - 1) {
      setState(() {
        _progressList[_currentStoryIndex] = 1.0; // Marca la historia anterior como llena
        _currentStoryIndex++;
        _progressList[_currentStoryIndex] = 0.0; // Reiniciar el progreso para la siguiente
      });
      
      // Actualizar el ID de la historia actual
      currentStoryId.value = _stories[_currentStoryIndex].id;

      if (!_stories[_currentStoryIndex].isRead && currentStoryId.value != 0 && !_storyIdsList.contains(currentStoryId.value)) {
        _storyIdsList.add(currentStoryId.value);
      }
      
      _resetTimer(); // Reiniciar el temporizador al navegar a la siguiente historia
    } else {
      Navigator.of(context).pop(); // Cerrar la vista si no hay más historias
    }
  }

  void _previousStory() {
    if (_currentStoryIndex > 0) {
      setState(() {
        _progressList[_currentStoryIndex] = 1.0; // Marca la historia actual como llena
        _currentStoryIndex--;
        _progressList[_currentStoryIndex] = 0.0; // Reiniciar el progreso para la historia anterior
      });

      // Actualizar el ID de la historia actual
      currentStoryId.value = _stories[_currentStoryIndex].id;

      if (!_stories[_currentStoryIndex].isRead && currentStoryId.value != 0 && !_storyIdsList.contains(currentStoryId.value)) {
        _storyIdsList.add(currentStoryId.value);
      }

      _resetTimer(); // Reiniciar el temporizador al navegar a la historia anterior
    }
  }

  void _pauseTimer() {
    setState(() {
      _isPaused = true; // Pausar el temporizador
    });
  }

  // Método para reanudar el temporizador
  void _resumeTimer() {
    setState(() {
      _isPaused = false; // Reanudar el temporizador
    });
    _resetTimer(); // Reiniciar el temporizador
  }

  void _showOptionsModal(BuildContext context) {
    _pauseTimer();
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),
          child: Container(
            decoration: const BoxDecoration(
              color: AppColors.whiteapp,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24.0)),
            ),
            padding: EdgeInsets.zero,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(CupertinoIcons.delete_solid, color: AppColors.errorRed),
                  title: const Text(
                    'Eliminar',
                    style: TextStyle(color: AppColors.errorRed, fontSize: AppFond.subtitle),
                  ),
                  onTap: () {
                    Navigator.pop(context); // Cerrar el modal primero
                    _deleteStory(currentStoryId.value);
                  },
                ),
              ],
            ),
          ),
        );
      },
    ).then((_) {
      // Este bloque se ejecuta cuando se cierra el modal
      _resumeTimer(); // Reanuda el temporizador
    });
  }

  void _showViewsModal(BuildContext context, String? storyId) {
    _pauseTimer();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return ViewUserStory(storyId: storyId); // Pasa el storyId aquí
      },
    ).then((_) {
      _resumeTimer();
    });
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.whiteapp,
      body: GestureDetector(
        onVerticalDragUpdate: (details) {
          if (details.delta.dy > 0) { // Detecta movimiento hacia abajo
            Navigator.of(context).pop(); // Cierra la vista
          }
        },
        onLongPressStart: (details) {
          setState(() {
            _isPaused = true; // Pausar el temporizador
          });
        },
        onLongPressEnd: (details) {
          setState(() {
            _isPaused = false; // Reanudar el temporizador
          });
        },
        child: _stories.isNotEmpty
            ? Stack(
                children: [
                  Center(
                    child: FullScreenStory(
                      imageUrl: _stories[_currentStoryIndex].relationships.file.first.attributes.url,
                      username: _username ?? '...',
                      timestamp: _formatTimestamp(_stories[_currentStoryIndex].attributes.createdAt),
                      profileAvatarUrl: _profilePhotoUrl,
                      showOptionsIcon: _id == _userId,
                      onIconTap: () {
                        _showOptionsModal(context);
                      },
                      showViews: count.toString(),
                      isVerified: _isVerified,
                      onShowTap: () {
                        _showViewsModal(context, currentStoryId.value.toString());
                      },
                    ),
                  ),
                  Positioned(
                    top: 40, // Ajusta esta posición para elevar las barras de progreso
                    left: 0,
                    right: 0,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center, // Centrar las barras de progreso
                      children: [
                        for (int i = 0; i < _stories.length; i++)
                          Row(
                            children: [
                              Container(
                                width: (MediaQuery.of(context).size.width / _stories.length) - 10, // Ancho proporcional menos espacio
                                height: 2, // Altura de la barra (más pequeña)
                                child: LinearProgressIndicator(
                                  value: _progressList[i], // Valor del progreso específico de cada historia
                                  backgroundColor: Colors.grey.withOpacity(0.5),
                                  valueColor: const AlwaysStoppedAnimation<Color>(AppColors.greyLigth), // Color de la barra
                                ),
                              ),
                              // Espacio entre las barras
                              if (i < _stories.length - 1) const SizedBox(width: 8), // Separación entre barras
                            ],
                          ),
                      ],
                    ),
                  ),
                  Positioned(
                    top: MediaQuery.of(context).size.height / 2 - 25, // Centra verticalmente los botones
                    left: 16, // Espacio a la izquierda para el botón de atrás
                    child: _currentStoryIndex > 0
                        ? _buildNavigationButton(Icons.arrow_back, _previousStory)
                        : SizedBox.shrink(), // Oculta el botón si no hay historias anteriores
                  ),
                  Positioned(
                    top: MediaQuery.of(context).size.height / 2 - 25, // Centra verticalmente los botones
                    right: 16, // Espacio a la derecha para el botón de adelante
                    child: _currentStoryIndex < _stories.length - 1
                        ? _buildNavigationButton(Icons.arrow_forward, _nextStory)
                        : SizedBox.shrink(), // Oculta el botón si no hay historias siguientes
                  ),
                ],
              )
            : const Center(child: CircularProgressIndicator(color: AppColors.primaryBlue)),
      ),
    );
  }

  Widget _buildNavigationButton(IconData icon, VoidCallback onPressed) {
    return Container(
      width: 40, // Ancho del contenedor
      height: 40, // Altura del contenedor
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.grey.withOpacity(0.5), // Color de fondo gris
      ),
      child: IconButton(
        icon: Icon(icon, color: AppColors.whiteapp), // Color del ícono
        onPressed: onPressed,
        padding: EdgeInsets.zero, // Eliminar padding adicional
      ),
    );
  }

  String _formatTimestamp(DateTime createdAt) {
    final difference = DateTime.now().difference(createdAt);
    if (difference.inSeconds < 60) {
      return difference.inSeconds == 1 ? "1 s" : "${difference.inSeconds} s";
    } else if (difference.inMinutes < 60) {
      return difference.inMinutes == 1 ? "1 min" : "${difference.inMinutes} min";
    } else if (difference.inHours < 24) {
      return difference.inHours == 1 ? "1 h" : "${difference.inHours} h";
    } else {
      return difference.inDays == 1 ? "1 d" : "${difference.inDays} d";
    }
  }

}
