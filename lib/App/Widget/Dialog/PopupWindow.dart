import 'package:flutter/material.dart';
import 'package:escuchamos_flutter/Constants/Constants.dart';

/// Un widget de ventana emergente que muestra un cuadro de diálogo con un título y un mensaje.
///
/// Este widget se utiliza para mostrar una ventana emergente personalizada
/// en la interfaz de usuario. Acepta un título y un mensaje a través de su
/// constructor, que se muestran en el cuadro de diálogo.
class PopupWindow extends StatelessWidget {
  final String title; // Título del cuadro de diálogo
  final String message; // Mensaje del cuadro de diálogo
  final Color titleColor; // Color del título
  final Color messageColor; // Color del mensaje
  final Color buttonColor; // Color del botón
  final Color backgroundColor; // Color de fondo del diálogo

  /// Constructor del widget PopupWindow.
  ///
  /// [title] El título que se mostrará en el cuadro de diálogo.
  /// [message] El mensaje que se mostrará en el cuerpo del cuadro de diálogo.
  /// [titleColor] El color del texto del título.
  /// [messageColor] El color del texto del mensaje.
  /// [buttonColor] El color del texto del botón.
  /// [backgroundColor] El color de fondo del cuadro de diálogo.
  PopupWindow({
    this.title = '', // Valor por defecto
    required this.message,
    this.titleColor = AppColors.black,
    this.messageColor = AppColors.inputDark,
    this.buttonColor = AppColors.primaryBlue,
    this.backgroundColor = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return  MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0), // Mantiene el tamaño del texto
      child: AlertDialog(
      title: Text(
        title,
        style: TextStyle(
          fontSize: AppFond.title, // Tamaño de la fuente del título
          fontWeight: FontWeight.bold, // Opcional: para hacer el título negrita
          color: titleColor, // Aplicar color al título
        ),
      ),
      content: Padding(
        padding: const EdgeInsets.only(
            top: 8.0), // Espacio entre el título y el mensaje
        child: Text(
          message,
          style: TextStyle(
            fontSize: AppFond.subtitle, // Tamaño de la fuente del mensaje
            color: messageColor, // Aplicar color al mensaje
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          style: TextButton.styleFrom(
            foregroundColor: AppColors.primaryBlue, // Color del texto blanco
            backgroundColor:
                backgroundColor.withOpacity(0.1), // Fondo sutil del botón
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8), // Esquinas redondeadas
            ),
            padding: const EdgeInsets.symmetric(
                vertical: 8, horizontal: 16), // Relleno del botón
          ),
          child: const Text(
            'Aceptar',
            style: TextStyle(
              color: AppColors.black,
              fontSize: AppFond.subtitle,
            ),
          ),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
      ],
      backgroundColor: backgroundColor, // Aplicar color de fondo al diálogo
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(
            30), // Esquinas redondeadas del cuadro de diálogo
      ),
      contentPadding: const EdgeInsets.all(20), // Espacio interno del contenido
      )
    );
  }
}

/////////////////////////////////////

class AutoClosePopup extends StatelessWidget {
  final String? title; // Permitir que el título sea nulo
  final String message;
  final Color titleColor;
  final Color messageColor;
  final Color backgroundColor;
  final Widget? child; // Añadir el parámetro child opcional

  AutoClosePopup({
    this.title,
    required this.message,
    this.titleColor = Colors.black,
    this.messageColor = Colors.black54,
    this.backgroundColor = Colors.white,
    this.child, // Inicializa el child
  });

  @override
  Widget build(BuildContext context) {
    // Programar el cierre del diálogo después de 4 segundos
    Future.delayed(Duration(milliseconds: 1850), () {
      Navigator.of(context).pop(); // Cerrar el diálogo automáticamente
    });

    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0), // Mantiene el tamaño del texto
      child: AlertDialog(
      title: (title != null &&
              title!
                  .isNotEmpty) // Verificar si el título no es nulo y no está vacío
          ? Text(
              title!,
              style: TextStyle(
                fontSize: AppFond.title,
                fontWeight: FontWeight.bold,
                color: titleColor,
              ),
            )
          : null, // Si es nulo o vacío, no se renderiza el título
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (child != null) ...[
            const SizedBox(height: 20),
            child!, // Mostrar el widget child si no es nulo
          ],
          const SizedBox(height: 5.0),
          Text(
            message,
            style: TextStyle(
              fontSize: AppFond.subtitle,
              color: messageColor,
            ),
            textAlign: TextAlign.center, // Centrar el texto del mensaje
          ),
          const SizedBox(height: 37.0),
        ],
      ),
      backgroundColor: backgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(30),
      ),
      contentPadding: const EdgeInsets.all(20),
      )
    );
  }
}

////////////////////////////////////////////////////
class AutoClosePopupFail extends StatelessWidget {
  final String? title; // Permitir que el título sea nulo
  final String message;
  final Color titleColor;
  final Color messageColor;
  final Color backgroundColor;
  final Widget? child; // Añadir el parámetro child opcional

  AutoClosePopupFail({
    this.title,
    required this.message,
    this.titleColor = Colors.black,
    this.messageColor = Colors.black54,
    this.backgroundColor = Colors.white,
    this.child, // Inicializa el child
  });

  @override
  Widget build(BuildContext context) {
    // Programar el cierre del diálogo después de 4 segundos
    Future.delayed(Duration(milliseconds: 1850), () {
      Navigator.of(context).pop(); // Cerrar el diálogo automáticamente
    });

    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0), // Mantiene el tamaño del texto
      child: AlertDialog(
      title: (title != null &&
              title!
                  .isNotEmpty) // Verificar si el título no es nulo y no está vacío
          ? Text(
              title!,
              style: TextStyle(
                fontSize: AppFond.title,
                fontWeight: FontWeight.bold,
                color: titleColor,
              ),
            )
          : null, // Si es nulo o vacío, no se renderiza el título
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (child != null) ...[
            const SizedBox(height: 20),
            child!, // Mostrar el widget child si no es nulo
          ],
          SizedBox(height: 5.0),
          Text(
            message,
            style: TextStyle(
              fontSize: AppFond.subtitle,
              color: messageColor,
            ),
            textAlign: TextAlign.center, // Centrar el texto del mensaje
          ),
          SizedBox(height: 37.0),
        ],
      ),
      backgroundColor: backgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(30),
      ),
      contentPadding: const EdgeInsets.all(20),
      )
    );
  }
}
