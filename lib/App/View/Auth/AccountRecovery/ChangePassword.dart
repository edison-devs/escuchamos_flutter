import 'package:escuchamos_flutter/App/Widget/Dialog/SuccessAnimation.dart';
import 'package:flutter/material.dart';
import 'package:escuchamos_flutter/App/Widget/VisualMedia/Logo.dart';
import 'package:escuchamos_flutter/Api/Command/AuthCommand.dart';
import 'package:escuchamos_flutter/Api/Service/AuthService.dart';
import 'package:escuchamos_flutter/Api/Response/SuccessResponse.dart';
import 'package:escuchamos_flutter/App/Widget/Ui/Button.dart';
import 'package:escuchamos_flutter/App/Widget/Ui/Input.dart';
import 'package:escuchamos_flutter/Api/Response/ErrorResponse.dart';
import 'package:escuchamos_flutter/App/Widget/Dialog/PopupWindow.dart';
import 'package:escuchamos_flutter/Constants/Constants.dart';

class RecoverAccountChangePassword extends StatefulWidget {
  final String email;

  RecoverAccountChangePassword({required this.email});

  @override
  _RecoverAccountChangePasswordState createState() =>
      _RecoverAccountChangePasswordState();
}

class _RecoverAccountChangePasswordState
    extends State<RecoverAccountChangePassword> {
  bool _submitting = false;

  final Map<String, TextEditingController> _inputControllers = {
    'new_password': TextEditingController(),
  };

  final Map<String, Color> _borderColors = {
    'new_password': AppColors.inputBasic,
  };

  final Map<String, String?> _errorMessages = {
    'new_password': null,
  };

  Future<void> _call() async {
    setState(() {
      _submitting = true;
    });

    try {
      var response = await UserCommandUserRecoverAccountChangePassword(
              UserRecoverAccountChangePassword())
          .execute(
        widget.email,
        _inputControllers['new_password']!.text,
      );

      if (response is ValidationResponse) {
        if (response.key['new_password'] != null) {
          setState(() {
            _borderColors['new_password'] = AppColors.inputDark;
            _errorMessages['new_password'] = response.message('new_password');
          });
          Future.delayed(const Duration(seconds: 2), () {
            setState(() {
              _borderColors['new_password'] = AppColors.inputBasic;
              _errorMessages['new_password'] = null;
            });
          });
        }
      } else if (response is SuccessResponse) {
        showDialog(
          context: context,
          builder: (context) => AutoClosePopup(
            child: const SuccessAnimationWidget(), // Aquí se pasa la animación
            message: response.message,
          ),
        ).then((_) {
          Navigator.pushReplacementNamed(context, 'login');
        });
      } else if (response is ApiError){
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => AutoClosePopup(
            child: const ApiErrorAnimationWidget(),
            message: response.message,
          ),
        );
      } else {
        showDialog(
          context: context,
          builder: (context) => AutoClosePopupFail(
            child: const FailAnimationWidget(), // Aquí se pasa la animación
            message: response.message,
          ),
        );
      }
    } catch (e) {
      print(e);
      showDialog(
        context: context,
        builder: (context) => PopupWindow(
          title: 'Error de Flutter',
          message: 'Espera un poco, pronto lo solucionaremos.',
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _submitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.whiteapp,
      appBar: AppBar(
        backgroundColor: AppColors.whiteapp,
        automaticallyImplyLeading: false,
        title: LogoBanner(), // Aquí se inserta el LogoBanner en el AppBar
        centerTitle: true, // Para centrar el LogoBanner en el AppBar
      ),
      body: Padding(
        padding: const EdgeInsets.all(13.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Cambiar tu contraseña',
                style: TextStyle(
                  fontSize: AppFond.title,
                  fontWeight: FontWeight.bold, // Texto en negrita
                ),
                textScaleFactor: 1.0
              ),
              const SizedBox(height: 16.0),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  BasicInput(
                    text: 'Introduce tu contraseña nueva',
                    input: _inputControllers['new_password']!,
                    obscureText: true,
                    border: _borderColors['new_password']!,
                    error: _errorMessages['new_password'],
                  ),
                  const SizedBox(height: 8), // Espacio entre el input y el texto explicativo
                  const Text(
                    'Tu contraseña nueva debe incluir letras, números y tener al menos 8 caracteres.',
                    style: TextStyle(
                      color: AppColors.grey, // Color del texto explicativo
                      fontSize: AppFond.text, // Tamaño del texto
                      fontStyle: FontStyle.italic,
                    ),
                    textScaleFactor: 1.0
                  ),
                ],
              ),
              const SizedBox(height: 20.0),
              GenericButton(
                label: 'Guardar',
                onPressed: _call,
                isLoading: _submitting,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
