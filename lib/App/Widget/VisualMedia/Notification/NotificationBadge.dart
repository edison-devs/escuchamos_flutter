import 'package:escuchamos_flutter/Constants/Constants.dart';
import 'package:flutter/material.dart';

class NotificationBadge extends StatelessWidget {
  final String notificationText;

  const NotificationBadge({Key? key, required this.notificationText})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    double circleHeight = 16;

    final textPainter = TextPainter(
      text: TextSpan(
        text: notificationText,
        style: const TextStyle(
          color: AppColors.whiteapp,
          fontSize: AppFond.notification - 1,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
      textScaleFactor: 1.0,
    );
    textPainter.layout();

    double circleWidth = textPainter.size.width + 9;

    return Container(
      width: circleWidth,
      height: circleHeight,
      decoration: BoxDecoration(
        color: AppColors.errorRed,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Center(
        child: Text(
          notificationText,
          style: const TextStyle(
            color: AppColors.whiteapp,
            fontSize: AppFond.notification,
            fontWeight: FontWeight.bold,
          ),
          textScaleFactor: 1.0,
        ),
      ),
    );
  }
}
