import 'dart:async';
import 'package:escuchamos_flutter/Api/Command/StoryCommand.dart';
import 'package:escuchamos_flutter/Api/Model/StoryModels.dart';
import 'package:escuchamos_flutter/Api/Response/ErrorResponse.dart';
import 'package:escuchamos_flutter/Api/Service/StoryService.dart';
import 'package:escuchamos_flutter/App/Widget/Dialog/PopupWindow.dart';
import 'package:escuchamos_flutter/App/Widget/VisualMedia/Story/FullScreemStory.dart';
import 'package:escuchamos_flutter/Constants/Constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:escuchamos_flutter/Api/Response/SuccessResponse.dart';
import 'package:escuchamos_flutter/App/Widget/Dialog/SuccessAnimation.dart';

FlutterSecureStorage _storage = FlutterSecureStorage();

class IndexStory extends StatefulWidget {
  final int page;

  IndexStory({required this.page});
  @override
  _IndexStoryState createState() => _IndexStoryState();
}

class _IndexStoryState extends State<IndexStory> {
  List<Datum> stories = [];
  bool _isLoading = false;
  bool _hasMorePages = true;
  bool _hasMorePagesPrevious = false;
  bool _initialLoading = true;
  int page = 1;
  List<Story> _stories = [];
  User? _user;
  int _currentStoryIndex = 0;
  Timer? _timer; // Para el temporizador
  List<double> _progressList = [];
  bool _isPaused = false; // Estado de pausa del temporizador
  List<int> _storyIdsList = [];

  ValueNotifier<int> currentStoryId = ValueNotifier<int>(0);

  final filters = {
    'pag': '1',
    'page': null,
  };

  @override
  void initState() {
    page = widget.page;
    super.initState();
    fetchStories(); // Carga las historias inicialmente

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

  Future<void> fetchStories() async {
    // Evita la carga si ya está en progreso o no hay más páginas
    if (_isLoading || (!_hasMorePages && !_hasMorePagesPrevious)) return;

    setState(() {
      _isLoading = true; // Indicar que se está cargando
    });

    filters['page'] = page.toString();

    final storyCommand = StoryCommandIndex(StoryIndex(), filters);

    try {
      var response = await storyCommand.execute();

      if (response is StoriesModel) {
        setState(() {
          stories = response.results.data; // Cargar las historias
          _hasMorePages = response.next != null && response.next!.isNotEmpty;
          _hasMorePagesPrevious = response.previous != null && response.previous!.isNotEmpty;
          _currentStoryIndex = 0;
          // Establecer _stories aquí antes de inicializar _progressList
          _stories = stories.expand((story) => story.stories).toList(); // Asegúrate de obtener la lista de historias correctamente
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
        _startTimer(); 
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
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false; // Finaliza la carga
          _initialLoading = false;
        });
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
          barrierDismissible: false,
          builder: (context) => AutoClosePopup(
            child: const ApiErrorAnimationWidget(),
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
  
  void _goToNextPage() {
    if (_hasMorePages) {
      setState(() {
        page++;
        fetchStories();
      });
    } else {
      Navigator.of(context).pop();
    }
  }

  void _goToPreviousPage() {
    if (_hasMorePagesPrevious && page > 1) {
      setState(() {
        page--;
        fetchStories();
      });
    }
  }

  void _resetTimer() {
    _startTimer(); // Reiniciar el temporizador
  }

  void _startTimer() {
    _timer?.cancel(); // Cancelar el temporizador anterior
    _progressList[_currentStoryIndex] = 0.0; // Reiniciar el progreso para la historia actual
    // Llamar a la función para enviar la visualización de la historia

    currentStoryId.value = _stories[_currentStoryIndex].id;
    
    // Agregar el ID a la lista solo si no ha sido leído
    if (!_stories[_currentStoryIndex].isRead && currentStoryId.value != 0 && !_storyIdsList.contains(currentStoryId.value)) {
    _storyIdsList.add(currentStoryId.value);
    }

    _timer = Timer.periodic(Duration(milliseconds: 50), (timer) {
      if (!_isPaused) { //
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
          } else {
            _timer?.cancel(); // Cancelar el temporizador
            _goToNextPage();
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

      // Solo registrar visualización de la nueva historia si no ha sido leída y no está ya en la lista
      if (!_stories[_currentStoryIndex].isRead && currentStoryId.value != 0 && !_storyIdsList.contains(currentStoryId.value)) {
        _storyIdsList.add(currentStoryId.value);
      }
      _resetTimer();
    } else{
      // Si no hay más historias pero hay más páginas, carga más historias
      _goToNextPage();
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

      _resetTimer();

    } else{
      // Si hay más historias anteriores, carga más historias de la página anterior
      _goToPreviousPage();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: _initialLoading
        ? const Center(child: CircularProgressIndicator(color: AppColors.primaryBlue)) // Mostrar un indicador de carga si se están cargando las historias
        : Stack(
            children: [
              // Contenido del PageView en el fondo
              PageView.builder(
                itemCount: stories.length,
                itemBuilder: (context, index) {
                  final story = stories[index];
                  _stories = story.stories;
                  _user = story.user;
                  return _buildStoryPage(_stories, _user);
                },
              ),
              // Botón "Atrás" a la izquierda
              if (_hasMorePagesPrevious)
                Positioned(
                  left: 0,
                  top: 120,
                  bottom: 0,
                  child: GestureDetector(
                    onTap: _isLoading ? null : _goToPreviousPage, // Deshabilitar botón si está cargando
                    child: Container(
                      color: Colors.transparent, // Hacer el fondo transparente
                      width: 50, // Ajusta el ancho según tus necesidades
                    ),
                  ),
                ),
              // Botón "Adelante" a la derecha
              if (_hasMorePages)
                Positioned(
                  right: 0,
                  top: 120,
                  bottom: 0,
                  child: GestureDetector(
                    onTap: _isLoading ? null : _goToNextPage, // Deshabilitar botón si está cargando
                    child: Container(
                      color: Colors.transparent, // Hacer el fondo transparente
                      width: 50, // Ajusta el ancho según tus necesidades
                    ),
                  ),
                ),
                Positioned(
                  top: MediaQuery.of(context).size.height / 2 - 25, // Centra verticalmente los botones
                  left: 16, // Espacio a la izquierda para el botón de atrás
                  child: _currentStoryIndex > 0 || _hasMorePagesPrevious
                    ? _buildNavigationButton(Icons.arrow_back, _previousStory)
                    : SizedBox.shrink(), 
                ),

                Positioned(
                  top: MediaQuery.of(context).size.height / 2 - 25, // Centra verticalmente los botones
                  right: 16, // Espacio a la derecha para el botón de adelante
                  child: _currentStoryIndex < _stories.length - 1 || _hasMorePages
                    ? _buildNavigationButton(Icons.arrow_forward, _nextStory)
                    : SizedBox.shrink(), // Oculta el botón si no hay historias siguientes
                ),
            ],
          ),
    );
  }

  Widget _buildStoryPage(List<Story> _stories, User? _user) {
    return Stack(
      children: [
        GestureDetector(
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
          // Contenido de la historia actual
          child: Center(
            child: FullScreenStory(
              imageUrl: _stories[_currentStoryIndex].relationships.file.first.attributes.url, // Asume que hay una imagen
              username: _user?.username ?? '...', // Valor por defecto
              timestamp: _formatTimestamp(_stories[_currentStoryIndex].attributes.createdAt), // Proporciona un valor adecuado o por defecto
              profileAvatarUrl: _user?.profilePhotoUrl, // URL del avatar de perfil
              isVerified: _user?.groupId?.contains(1) == true || _user?.groupId?.contains(2) == true, // Verificación en línea
              onProfileTap: () {
                _isPaused = true;
                int userId = _user?.id ?? 0;
                Navigator.pushNamed(
                  context,
                  'profile',
                  arguments: {'showShares': false, 'userId': userId},
                ).then((_) {
                  _isPaused = false;
                  _resetTimer();
                });
              },           
            ),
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
                      width: (MediaQuery.of(context).size.width / _stories.length) - 16, // Ancho proporcional menos espacio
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
      ],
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
        onPressed: _isLoading ? null : onPressed,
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
