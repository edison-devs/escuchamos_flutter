import 'dart:async';
import 'package:escuchamos_flutter/Api/Command/StoryCommand.dart';
import 'package:escuchamos_flutter/Api/Model/StoryModels.dart';
import 'package:escuchamos_flutter/Api/Response/InternalServerError.dart';
import 'package:escuchamos_flutter/Api/Service/StoryService.dart';
import 'package:escuchamos_flutter/App/Widget/Dialog/PopupWindow.dart';
import 'package:escuchamos_flutter/App/Widget/VisualMedia/Story/FullScreemStory.dart';
import 'package:escuchamos_flutter/Constants/Constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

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
      _timer?.cancel(); // Cancelar el temporizador cuando se destruya el widget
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
        });
      } else {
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
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false; // Finaliza la carga
          _initialLoading = false;
        });
      }
    }
  }

  void _goToNextPage() {
    if (_hasMorePages) {
      setState(() {
        page++;
        fetchStories().then((_) {
          _currentStoryIndex = 0; // Reinicia el índice al cambiar de página
        });
      });
    }
  }

  void _goToPreviousPage() {
    if (_hasMorePagesPrevious && page > 1) {
      setState(() {
        page--;
        fetchStories().then((_) {
          _currentStoryIndex = 0; // Reinicia el índice al cambiar de página
        });
      });
    }
  }

  // void _resetTimer() {
  //   _startTimer(); // Reiniciar el temporizador
  // }

//   void _startTimer() {
//     _timer?.cancel(); // Cancelar el temporizador anterior
//     _progressList[_currentStoryIndex] = 0.0; // Reiniciar el progreso para la historia actual
//  // Llamar a la función para enviar la visualización de la historia

//     _timer = Timer.periodic(Duration(milliseconds: 50), (timer) {
//         if (_progressList[_currentStoryIndex] < 1.0) {
//           setState(() {
//             _progressList[_currentStoryIndex] += 0.01; // Incrementar el progreso
//           });
//         } else {
//           if (_currentStoryIndex < _stories.length - 1) {
//             setState(() {
//               _currentStoryIndex++; // Avanzar a la siguiente historia
//               _progressList[_currentStoryIndex] = 0.0; // Reiniciar el progreso para la nueva historia
//             });
//             // Actualizar el ID de la historia actual
//           } else {
//             _timer?.cancel(); // Cancelar el temporizador
//             Navigator.of(context).pop(); // Cerrar la vista cuando se terminen las historias
//           }
//         }
//     });
//   }

  void _nextStory() {
    if (_currentStoryIndex < _stories.length - 1) {
      setState(() {
        _currentStoryIndex++;
        // Verificar si está en la última historia para ocultar el botón de adelantar
      });
    } else if (_hasMorePages) {
      // Si no hay más historias pero hay más páginas, carga más historias
      _goToNextPage();
    } else {
      Navigator.of(context).pop(); // Cierra la vista si no hay más historias o páginas
    }
  }

  void _previousStory() {
    if (_currentStoryIndex > 0) {
      setState(() {
        _currentStoryIndex--;
        // Verificar si está en la primera historia para ocultar el botón de retroceder
      });
    } else if (_hasMorePagesPrevious && page > 1) {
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
        // Contenido de la historia actual
        Center(
          child: FullScreenStory(
            imageUrl: _stories[_currentStoryIndex].relationships.file.first.attributes.url, // Asume que hay una imagen
            username: _user?.username ?? '...', // Valor por defecto
            timestamp: _formatTimestamp(_stories[_currentStoryIndex].attributes.createdAt), // Proporciona un valor adecuado o por defecto
            profileAvatarUrl: _user?.profilePhotoUrl, // Valor por defecto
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
                        value: 1, // Valor del progreso específico de cada historia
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
        onPressed: onPressed,
        padding: EdgeInsets.zero, // Eliminar padding adicional
      ),
    );
  }

  String _formatTimestamp(DateTime createdAt) {
    final difference = DateTime.now().difference(createdAt);
    if (difference.inSeconds < 60) {
      return '${difference.inSeconds} segundos';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes} minutos';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} horas';
    } else {
      return '${difference.inDays} día';
    }
  }

}
