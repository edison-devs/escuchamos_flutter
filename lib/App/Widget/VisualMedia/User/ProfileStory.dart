import 'package:flutter/material.dart';
import 'package:escuchamos_flutter/App/Widget/VisualMedia/Icons.dart';
import 'package:escuchamos_flutter/Constants/Constants.dart';

class ProfileStory extends StatelessWidget {
  final String? profilePhotoUser;
  final bool isGradientBorder; // Para elegir el tipo de borde
  final bool showBorder; // Para controlar la visibilidad del borde
  final VoidCallback? onProfileTap;

  const ProfileStory({
    Key? key,
    required this.profilePhotoUser,
    this.isGradientBorder = false, // Por defecto, se utiliza el borde degradado
    this.showBorder = true, // Por defecto, el borde se muestra
    this.onProfileTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8.0),
        child: Column(
          children: [
            // Imagen circular de la historia con borde degradado o sólido
            Stack(
              children: [
                GestureDetector(
                  onTap: () {
                    onProfileTap!();
                    // if (isMyStory && !showAddIcon) {
                    //   _showStoryOptionsModal(context, profilePhotoUser, username);
                    // } else if (!showAddIcon) {
                    //   // Si no es su propia historia y no se muestra el ícono de agregar
                    //   onStoryTap!();
                    // }
                  },
                  child: Container(
                    width: 78,
                    height: 78,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      // Se añade la condición para mostrar el borde
                      gradient: showBorder && isGradientBorder == false
                          ? const LinearGradient(
                              colors: [
                                AppColors.primaryBlue,
                                AppColors.deepPurple,
                                AppColors.errorRed,
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            )
                          : null,
                      border: showBorder && isGradientBorder == true
                          ? Border.all(color: AppColors.grey, width: 2.0) // Borde sólido gris
                          : null,
                    ),
                    child: Center(
                      child: Container(
                        width: 74,
                        height: 74,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.whiteapp,
                        ),
                        child: Center(
                          child: Container(
                            width: 70,
                            height: 70,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              image: profilePhotoUser != null && profilePhotoUser!.isNotEmpty
                                  ? DecorationImage(
                                      image: NetworkImage(profilePhotoUser!),
                                      fit: BoxFit.cover,
                                    )
                                  : null,
                              color: AppColors.inputLigth, // Color de fondo si no hay imagen
                            ),
                            child: profilePhotoUser == null || profilePhotoUser!.isEmpty
                                ? const Icon(
                                    CupertinoIcons.person_fill, // Icono que se muestra si no hay imagen
                                    color: AppColors.inputDark,
                                    size: 30,
                                  )
                                : null,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
