import 'package:escuchamos_flutter/App/Widget/VisualMedia/Icons.dart';
import 'package:escuchamos_flutter/Constants/Constants.dart';
import 'package:flutter/material.dart';

class NotificationPopup extends StatelessWidget {
  final String message;
  final VoidCallback onDismiss;

  const NotificationPopup({
    Key? key,
    required this.message,
    required this.onDismiss,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onDismiss, // Cierra el popup al hacer clic
      child: Container(
        padding: const EdgeInsets.all(15),
        margin: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: AppColors.primaryBlue,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                message,
                style: const TextStyle(color: AppColors.whiteapp),
                textScaleFactor: 1.0,
              ),
            ),
            const Icon(
              MaterialIcons.reload, // Cambia esto por el ícono que desees
              color: AppColors.whiteapp,
            ),
          ],
        ),
      ),
    );
  }
}
