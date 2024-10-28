import 'package:escuchamos_flutter/App/Widget/VisualMedia/Icons.dart';
import 'package:escuchamos_flutter/App/Widget/VisualMedia/ProfileAvatar.dart';
import 'package:escuchamos_flutter/Constants/Constants.dart';
import 'package:flutter/material.dart';

class UserInfoWidget extends StatelessWidget {
  final String username;
  final String? profileAvatarUrl;
  final DateTime createdAt; // Cambiado a DateTime
  final bool isVerified;
  final VoidCallback? onProfileTap;

  const UserInfoWidget({
    Key? key,
    required this.username,
    required this.profileAvatarUrl,
    required this.createdAt, // Cambiado a DateTime
    this.isVerified = false, // Cambiado a DateTime
    this.onProfileTap
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Establecer TextScaleFactor en 1.0
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),
      child: Row(
        children: [
          ProfileAvatar(
            avatarSize: AppFond.avatarSize,
            iconSize: AppFond.iconSize,
            imageProvider: profileAvatarUrl != null
                ? NetworkImage(profileAvatarUrl!)
                : null,
            onPressed: () {
              onProfileTap!();
            },
          ),
          const SizedBox(width: 8.0), // Espacio entre el avatar y el texto
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    username,
                    style: const TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                      fontSize: AppFond.label,
                    ),
                  ),
                  const SizedBox(width: 4), // Espacio entre el nombre y el ícono de verificación
                  if (isVerified) // Condición para mostrar el ícono de verificación
                    const Icon(
                      CupertinoIcons.checkmark_seal_fill,
                      size: AppFond.iconVerified,
                      color: AppColors.primaryBlue, // Cambia el color según prefieras
                    ),
                ],
              ),
              Text(
                timeAgoText(createdAt), // Usa la función para mostrar el tiempo
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: AppFond.date,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

  String timeAgoText(DateTime dateTime) {
    final Duration difference = DateTime.now().difference(dateTime);

    if (difference.inSeconds < 60) {
      return 'hace ${difference.inSeconds} ${difference.inSeconds == 1 ? 'segundo' : 'segundos'}';
    } else if (difference.inMinutes < 60) {
      return 'hace ${difference.inMinutes} ${difference.inMinutes == 1 ? 'minuto' : 'minutos'}';
    } else if (difference.inHours < 24) {
      return 'hace ${difference.inHours} ${difference.inHours == 1 ? 'hora' : 'horas'}';
    } else if (difference.inDays == 1) {
      return 'ayer, ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')} ${dateTime.hour < 12 ? 'AM' : 'PM'}';
    } else {
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}, ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')} ${dateTime.hour < 12 ? 'AM' : 'PM'}';
    }
  }

