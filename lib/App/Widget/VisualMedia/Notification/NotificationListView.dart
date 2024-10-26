import 'package:flutter/material.dart';
import 'package:escuchamos_flutter/App/Widget/VisualMedia/ProfileAvatar.dart';
import 'package:escuchamos_flutter/Constants/Constants.dart';
import 'package:escuchamos_flutter/App/Widget/VisualMedia/Icons.dart';

class NotificationListView extends StatelessWidget {
  final String? username;
  final String? receiverUser;
  final String? profileImage;
  final String message;
  final VoidCallback? onPressed;
  final bool isVerified;
  final bool isRead;

  const NotificationListView({
    Key? key,
    this.username,
    this.receiverUser,
    required this.message,
    this.profileImage,
    this.onPressed,
    this.isVerified = false,
    this.isRead = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
        padding: const EdgeInsets.all(12.0),
        decoration: BoxDecoration(
          color: receiverUser == null
              ? AppColors.greyLigth // Fondo gris claro si receiverUser es null
              : (isRead ? AppColors.greyLigth : AppColors.greyDark),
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
                    TextSpan(
                      text: message, // Mensaje completo
                      style: TextStyle(
                        fontWeight: username != null
                            ? FontWeight.normal
                            : FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
                softWrap: true, // Permite el ajuste de líneas
              ),
            ),
          ],
        ),
      ),
    );
  }
}
