import 'package:escuchamos_flutter/App/Widget/Dialog/ShowConfirmationDialog.dart';
import 'package:flutter/material.dart';
import 'package:escuchamos_flutter/Constants/Constants.dart';
import 'package:escuchamos_flutter/App/Widget/VisualMedia/Icons.dart';

class SettingsMenu extends StatelessWidget {
  final Future<void> Function() onEditProfile;
  final Future<void> Function()? onLogout;
  final bool isEnabled;

  SettingsMenu({
    required this.onEditProfile,
    required this.onLogout,
    this.isEnabled = true, // Valor predeterminado es true
  });

  void _showLogoutConfirmation(BuildContext context) {
    showConfirmationDialog(
      context,
      title: 'Cerrar Sesión',
      content: '¿Estás seguro de que quieres cerrar sesión?.',
      onConfirmTap: () {
        if (onLogout != null) {
          onLogout!(); // Llama a la función de eliminación
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      onSelected: (String result) async {
        if (result == 'edit') {
          await onEditProfile(); // Ejecuta la función de navegación al editar perfil
        } else if (result == 'logout') {
          if (isEnabled) {
            _showLogoutConfirmation(context); // Muestra el diálogo de confirmación
          }
        }
      },
      itemBuilder: (BuildContext context) => [
        const PopupMenuItem<String>(
          value: 'edit',
          child: Row(
            children: [
              Icon(CupertinoIcons.pencil, color: AppColors.black), // Puedes ajustar el color del ícono
              SizedBox(width: 8),
              Text(
                'Editar perfil',
                style: TextStyle(
                  fontSize: AppFond.subtitle, // Tamaño de fuente
                  fontWeight: FontWeight.w500, // Peso de la fuente
                  color: AppColors.black, // Color del texto
                ),
              textScaleFactor: 1.0
              ),
            ],
          ),
        ),
        const PopupMenuItem<String>(
          value: 'logout',
          child: Row(
            children: [
              Icon(CupertinoIcons.square_arrow_right, color: AppColors.errorRed), // Puedes ajustar el color del ícono
              SizedBox(width: 8),
              Text(
                'Cerrar sesión',
                style: TextStyle(
                  fontSize: AppFond.subtitle, // Tamaño de fuente
                  fontWeight: FontWeight.w500, // Peso de la fuente
                  color: AppColors.errorRed, // Color del texto
                ),
                textScaleFactor: 1.0
              ),
            ],
          ),
        ),
      ],
      color: AppColors.whiteapp, // Fondo blanco para el menú
    );
  }
}
