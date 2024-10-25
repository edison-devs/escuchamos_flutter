import 'package:flutter/material.dart';
import 'package:escuchamos_flutter/App/Widget/VisualMedia/ProfileAvatar.dart';
import 'package:escuchamos_flutter/Constants/Constants.dart';
import 'package:escuchamos_flutter/App/Widget/VisualMedia/Icons.dart';

class NotificationListView extends StatelessWidget {
  final String? username; // Cambiado a nullable
  final String? profileImage;
  final String message; // Mensaje a mostrar
  final VoidCallback? onTap;
  final bool isVerified;
  final bool isRead; // Nuevo parámetro

  const NotificationListView({
    Key? key,
    this.username, // Cambiado a nullable
    required this.message,
    this.profileImage,
    this.onTap,
    this.isVerified = false,
    this.isRead = true, // Valor por defecto
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
        padding: const EdgeInsets.all(12.0),
        decoration: BoxDecoration(
          color: isRead
              ? AppColors.greyLigth
              : AppColors.greyDark, // Cambia el color según isRead
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            if (profileImage != null)
              ProfileAvatar(
                imageProvider: NetworkImage(profileImage!),
                avatarSize: 55.0,
                showBorder: true,
              )
            else if (username != null)
              ProfileAvatar(
                avatarSize: 55.0,
                showBorder: true,
              )
            else
              const Icon(
                Icons.admin_panel_settings,
                size: 55.0,
                color: AppColors.inputBasic,
              ),
            const SizedBox(width: 12.0),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: RichText(
                      text: TextSpan(
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.black,
                        ),
                        children: [
                          if (username != null && username!.isNotEmpty) ...[
                            TextSpan(
                              text: username,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                            const WidgetSpan(child: SizedBox(width: 2)),
                            if (isVerified)
                              const WidgetSpan(
                                child: Icon(
                                  CupertinoIcons.checkmark_seal_fill,
                                  size: AppFond.iconVerified,
                                  color: AppColors.primaryBlue,
                                ),
                              ),
                            const WidgetSpan(child: SizedBox(width: 5)),
                          ],
                          if (username != null)
                            TextSpan(
                              text: message, // Mensaje
                              style: const TextStyle(
                                fontWeight: FontWeight.normal,
                                fontSize: 14,
                              ),
                            )
                          else
                            TextSpan(
                              text: message, // Mensaje
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                        ],
                      ),
                      overflow: TextOverflow.visible,
                      maxLines: 2,
                      softWrap: true,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

