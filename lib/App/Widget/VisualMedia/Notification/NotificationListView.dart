import 'package:escuchamos_flutter/App/Widget/Dialog/ShowConfirmationDialog.dart';
import 'package:escuchamos_flutter/App/Widget/VisualMedia/Icons.dart';
import 'package:flutter/material.dart';
import 'package:escuchamos_flutter/App/Widget/VisualMedia/ProfileAvatar.dart';
import 'package:escuchamos_flutter/Constants/Constants.dart';

class NotificationListView extends StatelessWidget {
  final String? username;
  final String? receiverUser;
  final String? profileImage;
  final String message;
  final VoidCallback? onPressed;
  final VoidCallback? onDeleteTap; // Nuevo parámetro
  final bool isVerified;
  final bool isRead;
  final DateTime createdAt;

  const NotificationListView({
    Key? key,
    this.username,
    this.receiverUser,
    required this.message,
    this.profileImage,
    this.onPressed,
    this.onDeleteTap, // Asignación del nuevo parámetro
    this.isVerified = false,
    this.isRead = true,
    required this.createdAt,
  }) : super(key: key);

  void _onDeleteItem(BuildContext context) {
    showConfirmationDialog(
      context,
      title: 'Confirmar eliminación',
      content:
          '¿Estás seguro de que quieres eliminarla? Esta acción no se puede deshacer.',
      onConfirmTap: () {
        if (onDeleteTap != null) {
          onDeleteTap!(); // Llama a la función de eliminación
        }
      },
    );
  }

  void _showOptionsModal(BuildContext context) {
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
                  leading: const Icon(CupertinoIcons.delete_solid,
                      color: AppColors.errorRed),
                  title: const Text(
                    'Eliminar',
                    style: TextStyle(
                        color: AppColors.errorRed, fontSize: AppFond.subtitle),
                    textScaleFactor: 1.0, // Escala de texto fija
                  ),
                  onTap: () {
                    Navigator.pop(context); // Cerrar el modal primero
                    _onDeleteItem(
                        context); // Mostrar el diálogo de confirmación
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      onLongPress: receiverUser != null
          ? () {
              _showOptionsModal(context);
            }
          : null, // Ejecuta onLongPress solo si receiverUser no es null
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
        padding: const EdgeInsets.all(12.0),
        decoration: BoxDecoration(
          color: receiverUser == null
              ? AppColors.greyLigth
              : (isRead ? AppColors.greyLigth : AppColors.greyDark),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            if (profileImage != null)
              ProfileAvatar(
                imageProvider: NetworkImage(profileImage!),
                avatarSize: AppFond.avatarSizeNotification,
                showBorder: true,
              )
            else if (username != null)
              ProfileAvatar(
                avatarSize: AppFond.avatarSizeNotification,
                showBorder: true,
              )
            else
              const Icon(
                Icons.admin_panel_settings,
                size: AppFond.avatarSizeNotification,
                color: AppColors.inputBasic,
              ),
            const SizedBox(width: 12.0),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RichText(
                    text: TextSpan(
                      style: const TextStyle(
                        fontSize: AppFond.subtitle,
                        color: AppColors.black,
                      ),
                      children: [
                        if (username != null && username!.isNotEmpty) ...[
                          TextSpan(
                            text: username,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: AppFond.username,
                            ),
                          ),
                          const WidgetSpan(child: SizedBox(width: 2)),
                          if (isVerified)
                            const WidgetSpan(
                              child: Icon(
                                Icons.verified,
                                size: AppFond.iconVerified,
                                color: AppColors.primaryBlue,
                              ),
                            ),
                          const WidgetSpan(child: SizedBox(width: 2)),
                        ],
                        TextSpan(
                          text: message,
                          style: TextStyle(
                            fontWeight: username != null
                                ? FontWeight.normal
                                : FontWeight.bold,
                            fontSize: AppFond.subtitle,
                          ),
                        ),
                      ],
                    ),
                    textScaleFactor: 1.0, // Escala de texto fija
                    softWrap: true,
                  ),
                  const SizedBox(height: 4.0),
                  Text(
                    _formatDate(createdAt),
                    style: const TextStyle(
                      color: AppColors.grey,
                      fontSize: AppFond.date,
                    ),
                    textScaleFactor: 1.0, // Escala de texto fija
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime createdAt) {
    final now = DateTime.now();
    final difference = now.difference(createdAt);

    if (difference.inSeconds < 60) {
      return difference.inSeconds == 1 ? "1 s" : "${difference.inSeconds} s";
    } else if (difference.inMinutes < 60) {
      return difference.inMinutes == 1 ? "1 min" : "${difference.inMinutes} min";
    } else if (difference.inHours < 24) {
      return difference.inHours == 1 ? "1 h" : "${difference.inHours} h";
    } else if (difference.inDays < 7) {
      return difference.inDays == 1 ? "1 d" : "${difference.inDays} d";
    } else if (difference.inDays < 30) {
      return "${createdAt.day} ${_getAbbreviatedMonthName(createdAt.month)}";
    } else {
      return "${createdAt.day} ${_getAbbreviatedMonthName(createdAt.month)} de ${createdAt.year}";
    }
  }

  String _getAbbreviatedMonthName(int month) {
    const monthNames = [
      "ene",
      "feb",
      "mar",
      "abr",
      "may",
      "jun",
      "jul",
      "ago",
      "sep",
      "oct",
      "nov",
      "dic"
    ];
    return monthNames[month - 1];
  }
}
