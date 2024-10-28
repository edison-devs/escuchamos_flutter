import 'dart:io';
import 'package:escuchamos_flutter/App/Widget/VisualMedia/Icons.dart';
import 'package:flutter/material.dart';
import 'package:escuchamos_flutter/App/Widget/Ui/Label.dart';
import 'package:escuchamos_flutter/App/Widget/VisualMedia/Loading/LoadingBasic.dart';
import 'package:escuchamos_flutter/App/Widget/VisualMedia/ProfileAvatar.dart';
import 'package:escuchamos_flutter/Constants/Constants.dart';

class FilePreviewStory extends StatefulWidget {
  final File? image;
  final String username;
  final String? profileAvatarUrl;
  final VoidCallback onConfirm;
  final VoidCallback onCancel;
  final bool isVerified;

  const FilePreviewStory({
    Key? key,
    required this.image,
    required this.username,
    this.profileAvatarUrl,
    required this.onConfirm,
    required this.onCancel,
    this.isVerified = false,
  }) : super(key: key);

  @override
  _FilePreviewStoryState createState() => _FilePreviewStoryState();
}

class _FilePreviewStoryState extends State<FilePreviewStory> {
  String buttonText = 'Confirmar';
  bool isUploading = false;

  void handleConfirm() async {
    setState(() {
      buttonText = 'Subiendo...';
      isUploading = true;
    });

    // Simulando un retraso para demostrar el cambio de estado
    await Future.delayed(Duration(seconds: 2));

    // Ejecuta la lógica de confirmación pasada
    widget.onConfirm();

    setState(() {
      isUploading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),
      child: Scaffold(
        backgroundColor: AppColors.whiteapp,
        body: SafeArea(
          child: Stack(
            children: [
              Center(
                child: Container(
                  width: MediaQuery.of(context).size.width * 0.8,
                  height: MediaQuery.of(context).size.height * 0.8,
                  child: widget.image != null
                      ? Image.file(
                          widget.image!,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: AppColors.greyLigth,
                              child: Center(
                                child: CustomLoadingIndicator(color: AppColors.primaryBlue),
                              ),
                            );
                          },
                        )
                      : Container(
                          color: AppColors.greyLigth,
                          child: Center(
                            child: CustomLoadingIndicator(color: AppColors.primaryBlue),
                          ),
                        ),
                ),
              ),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Container(
                  height: 100,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.black.withOpacity(0.7),
                        Colors.transparent,
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  height: 100,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.transparent,
                        Colors.black.withOpacity(0.7),
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 20,
                left: 16,
                child: Row(
                  children: [
                    ProfileAvatar(
                      avatarSize: 35.0,
                      iconSize: 30.0,
                      imageProvider: widget.profileAvatarUrl != null
                          ? NetworkImage(widget.profileAvatarUrl!)
                          : null,
                      onPressed: () {
                        print("Avatar de ${widget.username} tocado");
                      },
                    ),
                    const SizedBox(width: 8.0),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              widget.username,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: AppFond.label,
                              ),
                            ),
                            const SizedBox(width: 4), // Espacio entre el nombre y el ícono de verificación
                            if (widget.isVerified) // Condición para mostrar el ícono de verificación
                              const Icon(
                                CupertinoIcons.checkmark_seal_fill,
                                size: AppFond.iconVerified,
                                color: AppColors.primaryBlue, // Cambia el color según prefieras
                              ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Positioned(
                bottom: 20, // Ajusta la distancia desde el borde inferior
                left: 0,
                right: 0,
                child: Center( // Mantén el Center para centrar el botón
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 125), // Añadir padding para mejorar la apariencia
                    child: LabelAction(
                      text: buttonText,
                      onPressed: isUploading ? null : handleConfirm, // Desactivar botón cuando se está subiendo
                      style: const TextStyle(color: AppColors.whiteapp), // El texto se mantiene visible
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 20, // Alineado a la misma altura que el nombre de usuario
                right: 16, // Pegado al borde derecho
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () {
                        Navigator.of(context).pop(); // Cerrar la vista
                      },
                      child: const Icon(
                        Icons.close,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
