import 'dart:io';
import 'package:escuchamos_flutter/App/Widget/Ui/Button.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class NoConnectionScreen extends StatelessWidget {
  void _retryConnection() {
    exit(0); // Cierra la app para que se reinicie en la próxima apertura
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // Fondo blanco para una apariencia limpia
      body: Padding(
        padding: const EdgeInsets.all(16.0), // Aplica un padding de 16
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Animación Lottie
              Lottie.asset(
                'assets/no_connection.json', // Asegúrate de añadir la animación Lottie en assets
                width: 300,
                height: 300,
                fit: BoxFit.cover,
              ),
              SizedBox(height: 20),
              // Texto indicando que no hay conexión
              Text(
                'No hay conexión a Internet',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[700],
                ),
              ),
              SizedBox(height: 10),
              // Texto adicional
              Text(
                'Por favor, revisa tu conexión e intenta más tarde.',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[600],
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 20),
              // Botón para recargar la aplicación utilizando el widget personalizado
              GenericButton(
                label: 'Salir',
                onPressed: _retryConnection,
                width: 250, // Ancho del botón
                height: 50, // Alto del botón
                size: 18.0, // Tamaño de la fuente
              ),
            ],
          ),
        ),
      ),
    );
  }
}
