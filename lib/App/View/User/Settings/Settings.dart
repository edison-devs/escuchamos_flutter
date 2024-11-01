import 'package:escuchamos_flutter/Api/Response/ErrorResponse.dart';
import 'package:escuchamos_flutter/App/Widget/Dialog/ShowConfirmationDialog.dart';
import 'package:escuchamos_flutter/App/Widget/Dialog/SuccessAnimation.dart';
import 'package:flutter/material.dart';
import 'package:escuchamos_flutter/Constants/Constants.dart';
import 'package:escuchamos_flutter/Api/Command/UserCommand.dart';
import 'package:escuchamos_flutter/Api/Service/UserService.dart';
import 'package:escuchamos_flutter/Api/Model/UserModels.dart';
import 'package:escuchamos_flutter/App/Widget/Dialog/PopupWindow.dart';
import 'package:escuchamos_flutter/App/Widget/VisualMedia/Icons.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:escuchamos_flutter/Api/Command/AuthCommand.dart';
import 'package:escuchamos_flutter/Api/Service/AuthService.dart';
import 'package:escuchamos_flutter/Api/Response/SuccessResponse.dart';
import 'package:escuchamos_flutter/Api/Service/NotificationLive.dart';

class Settings extends StatefulWidget {
  @override
  _SettingsState createState() => _SettingsState();
}

class _SettingsState extends State<Settings> {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  UserModel? _user;
  String? name;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _callUser();
  }

  Future<void> _callUser() async {
    final user = await _storage.read(key: 'user') ?? '0';
    final id = int.parse(user);
    final userCommand = UserCommandShow(UserShow(), id);

    try {
      final response = await userCommand.execute();

      if (mounted) {
        if (response is UserModel) {
          setState(() {
            _user = response;
            name = _user!.data.attributes.name;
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
            builder: (context) => PopupWindow(
              title: 'Error', 
              message: response.message,
            ),
          );
        }
      }
    } catch (e) {
      print(e);
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => PopupWindow(
            title: 'Error de Flutter',
            message: 'Espera un poco, pronto lo solucionaremos.',
          ),
        );
      }
    }
  }

  Future<void> _logout(BuildContext context) async {
    setState(() {
      _submitting = true;
    });
    final userCommandLogout = UserCommandLogout(UserLogout());

    try {
      // Ejecutar el comando de cierre de sesión
      final response = await userCommandLogout.execute();

      if (response is SuccessResponse) {
        await showDialog(
          context: context,
          builder: (context) => AutoClosePopup(
            child: const LogoutAnimationWidget(), // Aquí se pasa la animación
            message: response.message,
          ),
        );
        // Elimina el token y otros datos del almacenamiento seguro
        await _storage.delete(key: 'token');
        await _storage.delete(key: 'session_key');
        await _storage.delete(key: 'user');
        await _storage.delete(key: 'groups');

        // Redirige al usuario a la pantalla de login
        Navigator.pushNamedAndRemoveUntil(
          context,
          'login',
          (route) => false,
        );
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
          builder: (context) => PopupWindow(
            title: 'Error',
            message: response.message,
          ),
        );
      }
    } catch (e) {
      print(e);
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => PopupWindow(
            title: 'Error de Flutter',
            message: 'Espera un poco, pronto lo solucionaremos.',
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _submitting = false;
        });
      }
    }
  }
  
  void _showLogoutConfirmation(BuildContext context) {
    showConfirmationDialog(
      context,
      title: 'Cerrar Sesión',
      content: '¿Estás seguro de que quieres cerrar sesión?.',
      onConfirmTap: () async {
        NotificationService().fetchNotifications(stop: true);
        await _logout(context); // Llama a la función de cierre de sesión
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.whiteapp,
      appBar: AppBar(
        backgroundColor: AppColors.whiteapp,
        centerTitle: true,
        title: 
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                name ?? '...',
                style: const TextStyle(
                  fontSize: AppFond.title,
                  fontWeight: FontWeight.w800,
                  color: AppColors.black,
                ),
                textScaleFactor: 1.0,
              ),
              const Text(
                'Configuración',
                style: TextStyle(
                  fontSize: AppFond.subtitle,
                  color: AppColors.black,
                  fontStyle: FontStyle.italic,
                ),
                textScaleFactor: 1.0
              ),
            ],
          ),
        ),
      body: Center(
        child: ListView(
          children: [
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(
                CupertinoIcons.person_fill,
                color: AppColors.black,
              ),
              title: const Text(
                'Información de la cuenta',
                style: TextStyle(
                  fontSize: AppFond.title,
                  fontWeight: FontWeight.w600,
                  color: AppColors.black,
                ),
                textScaleFactor: 1.0
              ),
              subtitle: const Text(
                'Ver y actualizar los detalles de tu cuenta',
                style: TextStyle(
                  fontSize: AppFond.text,
                  color: AppColors.black,
                  fontStyle: FontStyle.italic,
                ),
                textScaleFactor: 1.0
              ),
              onTap: () {
                Navigator.pushNamed(context, 'account-information');
              },
            ),
            ListTile(
              leading: const Icon(
                MaterialIcons.lock,
                color: AppColors.black,
              ),
              title: const Text(
                'Cambiar contraseña',
                style: TextStyle(
                  fontSize: AppFond.title,
                  fontWeight: FontWeight.w600,
                  color: AppColors.black,
                ),
                textScaleFactor: 1.0
              ),
              subtitle: const Text(
                'Actualiza tu contraseña de forma segura',
                style: TextStyle(
                  fontSize: AppFond.text,
                  color: AppColors.black,
                  fontStyle: FontStyle.italic,
                ),
                textScaleFactor: 1.0
              ),
              onTap: () {
                Navigator.pushNamed(context, 'user-change-password');
              },
            ),
            ListTile(
              leading: const Icon(
                MaterialIcons.cancel,
                color: AppColors.black,
              ),
              title: const Text(
                'Eliminar cuenta',
                style: TextStyle(
                  fontSize: AppFond.title,
                  fontWeight: FontWeight.w600,
                  color: AppColors.black,
                ),
                textScaleFactor: 1.0
              ),
              subtitle: const Text(
                'Tu cuenta será eliminada permanentemente.',
                style: TextStyle(
                  fontSize: AppFond.text,
                  color: AppColors.black,
                  fontStyle: FontStyle.italic,
                ),
                textScaleFactor: 1.0
              ),
              onTap: () {
                Navigator.pushNamed(context, 'delete-account');
              },
            ),
            ListTile(
              leading: const Icon(
                CupertinoIcons.square_arrow_right,
                color: AppColors.errorRed,
              ),
              title: const Text(
                'Cerrar sesión',
                style: TextStyle(
                  fontSize: AppFond.title,
                  fontWeight: FontWeight.w600,
                  color: AppColors.errorRed,
                ),
                textScaleFactor: 1.0
              ),
              onTap: _submitting
                ? null
                : () {
                    _showLogoutConfirmation(context); // Muestra el diálogo de confirmación
                  },
            ),
          ],
        ),
      ),
    );
  }
}
