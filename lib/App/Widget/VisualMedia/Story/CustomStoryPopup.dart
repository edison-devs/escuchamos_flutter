import 'package:escuchamos_flutter/App/Widget/VisualMedia/Icons.dart';
import 'package:flutter/material.dart';
import 'package:escuchamos_flutter/Constants/Constants.dart';
import 'package:escuchamos_flutter/App/Widget/VisualMedia/Story/OptionCard.dart';

class DialogContent extends StatelessWidget {
  final String title;
  final VoidCallback onClose;
  final VoidCallback onOptionSelected;

  const DialogContent({
    Key? key,
    required this.title,
    required this.onClose,
    required this.onOptionSelected,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 300, // Ajusta el ancho según sea necesario
      child: Column(
        mainAxisSize: MainAxisSize.min, // Hace que el contenedor se ajuste al contenido
        children: [
          // Usar Stack para superponer el ícono en la esquina
          Stack(
            children: [
              Center(
                child: Text(
                  title,
                  textAlign: TextAlign.center, // Centrar el texto
                  style: const TextStyle(
                    fontSize: AppFond.title,
                    fontWeight: FontWeight.w800,
                    color: AppColors.black,
                  ),
                  textScaleFactor: 1.0,
                ),
              ),
              Positioned(
                right: -15, // Posición en la esquina derecha
                top: -10,
                bottom: 0,
                child: IconButton(
                  icon: const Icon(
                    Icons.close, // Icono de 'X'
                    color: AppColors.grey, // Color del ícono
                  ),
                  onPressed: onClose, // Llama a la función de cierre
                ),
              ),
            ],
          ),
          const SizedBox(height: 20.0), // Espacio entre el título y el contenido
          OptionCard(
            label: 'Multimedia',
            icon: MaterialIcons.addphoto,
            onTap: onOptionSelected, // Llama a la función cuando se selecciona
          ),
          const SizedBox(height: 20.0), // Espacio adicional
        ],
      ),
    );
  }
}
