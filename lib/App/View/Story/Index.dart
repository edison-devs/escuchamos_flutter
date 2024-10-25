import 'dart:async';
import 'package:escuchamos_flutter/Api/Command/StoryCommand.dart';
import 'package:escuchamos_flutter/Api/Model/StoryModels.dart';
import 'package:escuchamos_flutter/Api/Response/InternalServerError.dart';
import 'package:escuchamos_flutter/Api/Service/StoryService.dart';
import 'package:escuchamos_flutter/App/Widget/Dialog/PopupWindow.dart';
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
        fetchStories(); // Cargar más historias
      });
    }
  }

  void _goToPreviousPage() {
    if (_hasMorePagesPrevious && page > 1) { // Asegúrate de que la página no sea menor que 1
      setState(() {
        page--;
        fetchStories(); // Cargar historias anteriores
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: GestureDetector(
        onVerticalDragUpdate: (details) {
          if (details.delta.dy > 0) {
            Navigator.of(context).pop();
          }
        },
        child: _initialLoading
            ? const Center(child: CircularProgressIndicator(color: AppColors.primaryBlue)) // Mostrar un indicador de carga si se están cargando las historias
            : Stack(
                children: [
                  // Contenido del PageView en el fondo
                  PageView.builder(
                    itemCount: stories.length,
                    itemBuilder: (context, index) {
                      final story = stories[index];
                      return Center(
                        child: Text(
                          story.user.username, // Cambia esto al atributo que desees mostrar
                          style: const TextStyle(fontSize: 24),
                        ),
                      );
                    },
                  ),
                  // Botón "Atrás" a la izquierda
                  if (_hasMorePagesPrevious)
                    Positioned(
                      left: 0,
                      top: 0,
                      bottom: 0,
                      child: GestureDetector(
                        onTap: _isLoading ? null : _goToPreviousPage, // Deshabilitar botón si está cargando
                        child: Container(
                          color: Colors.grey.withOpacity(0.5), // Hacer el fondo transparente
                          width: 40, // Ajusta el ancho según tus necesidades
                        ),
                      ),
                    ),
                  // Botón "Adelante" a la derecha
                  if (_hasMorePages)
                    Positioned(
                      right: 0,
                      top: 0,
                      bottom: 0,
                      child: GestureDetector(
                        onTap: _isLoading ? null : _goToNextPage, // Deshabilitar botón si está cargando
                        child: Container(
                          color: Colors.grey.withOpacity(0.5), // Hacer el fondo transparente
                          width: 40, // Ajusta el ancho según tus necesidades
                        ),
                      ),
                    ),
                ],
              ),
      ),
    );
  }

}
