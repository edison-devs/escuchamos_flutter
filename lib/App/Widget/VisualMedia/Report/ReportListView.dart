import 'package:escuchamos_flutter/App/Widget/VisualMedia/FullScreenImage.dart';
import 'package:escuchamos_flutter/App/Widget/VisualMedia/Icons.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:escuchamos_flutter/Constants/Constants.dart';
import 'package:escuchamos_flutter/App/Widget/VisualMedia/ProfileAvatar.dart';
import 'package:escuchamos_flutter/App/Widget/VisualMedia/MediaCarousel.dart';
import 'package:url_launcher/url_launcher.dart';

String _formatDate(DateTime createdAt) {
  final now = DateTime.now();
  final difference = now.difference(createdAt);

  if (difference.inSeconds < 60) {
    return difference.inSeconds == 1 ? "1 s" : "${difference.inSeconds} s";
  } else if (difference.inMinutes < 60) {
    return difference.inMinutes == 1 ? "1 min" : "${difference.inMinutes} min";
  } else if (difference.inHours < 24) {
    return difference.inHours == 1 ? "1 h" : "${difference.inHours} h";
  } else if (difference.inDays < 7) {
    return difference.inDays == 1 ? "1 d" : "${difference.inDays} d";
  } else if (difference.inDays < 30) {
    return "${createdAt.day} ${_getAbbreviatedMonthName(createdAt.month)}";
  } else {
    return "${createdAt.day} ${_getAbbreviatedMonthName(createdAt.month)} de ${createdAt.year}";
  }
}

String _getAbbreviatedMonthName(int month) {
  const monthNames = [
    "ene", "feb", "mar", "abr", "may", "jun",
    "jul", "ago", "sep", "oct", "nov", "dic"
  ];
  return monthNames[month - 1];
}

class RepostSimpleWidget extends StatelessWidget {
  final String usernameUser;
  final String? profilePhotoUser;
  final DateTime createdAt;
  final String? body;
  final bool isVerified;

  //Repost
  final String? bodyRepost;
  final String usernameUserRepost;
  final DateTime createdAtRepost;
  final String? profilePhotoUserRepost;
  final List<String>? mediaUrlsRepost;
  final VoidCallback onRepostTap;
  final VoidCallback? onPostTap;
  final VoidCallback? onProfileTap;
  final bool isVerifiedRepost;

  RepostSimpleWidget({
    Key? key,
    required this.usernameUser,
    required this.createdAt,
    this.profilePhotoUser,
    this.body,
    this.isVerified = false,

    //Repost
    this.bodyRepost,
    required this.usernameUserRepost,
    this.profilePhotoUserRepost,
    required this.createdAtRepost,
    this.mediaUrlsRepost,
    required this.onRepostTap,
    this.onPostTap,
    this.onProfileTap,
    this.isVerifiedRepost = false,
  }) : super(key: key);

  Future<void> _launchURL(String url) async {
    if (await canLaunch(url)) {
      await launch(url);
    } else {
      throw 'No se pudo abrir $url';
    }
  }

  // Función para convertir el cuerpo del texto en un RichText
  Widget _buildBodyText(BuildContext context, String? body) {
    if (body == null || body.isEmpty) return SizedBox.shrink();

    // Expresión regular para detectar URLs
    final RegExp urlRegex = RegExp(
      r'(?:(?:https?://|www\.)[^\s]+)', // Acepta http/https y www
      caseSensitive: false,
      multiLine: false,
    );

    final List<TextSpan> textSpans = [];
    final Iterable<RegExpMatch> matches = urlRegex.allMatches(body);
    int lastMatchEnd = 0;

    for (final match in matches) {
      // Texto antes de la URL
      if (match.start > lastMatchEnd) {
        textSpans.add(TextSpan(
          text: body.substring(lastMatchEnd, match.start),
          style: const TextStyle(color: Colors.black, fontSize: AppFond.body), // Estilo del texto normal
        ));
      }
      // Texto de la URL
      final String url = match.group(0)!;
      textSpans.add(TextSpan(
        text: url,
        style: const TextStyle(
          color: AppColors.primaryBlue, // Color azul para subrayar
          decoration: TextDecoration.underline, // Subrayar el texto
        ),
        recognizer: TapGestureRecognizer() // Hacer clic en la URL
          ..onTap = () => _launchURL(url),
      ));
      lastMatchEnd = match.end;
    }
    // Texto después de la última URL
    if (lastMatchEnd < body.length) {
      textSpans.add(TextSpan(
        text: body.substring(lastMatchEnd),
        style: const TextStyle(color: Colors.black, fontSize: AppFond.body), // Estilo del texto normal
      ));
    }

    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),
        child: RichText(
          text: TextSpan(
            children: textSpans,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onRepostTap,
      child: Container(
        margin: const EdgeInsets.only(
          left: 16.0,
          right: 16.0,
          top: 8.0,
          bottom: 8.0,
        ),
        decoration: BoxDecoration(
          color: AppColors.greyLigth,
          borderRadius: BorderRadius.circular(25),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ProfileAvatar(
                    imageProvider: profilePhotoUser != null && profilePhotoUser!.isNotEmpty
                        ? NetworkImage(profilePhotoUser!)
                        : null,
                    avatarSize: AppFond.avatarSize,
                    showBorder: true,
                    onPressed: onProfileTap,
                  ),
                  const SizedBox(width: 12.0),
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween, // Distribuye espacio entre el nombre y el icono
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              constraints: const BoxConstraints(maxWidth: 230),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween, // Espacio entre los elementos
                                children: [
                                  // Nombre de usuario
                                  Expanded(
                                    child: Row(
                                      children: [
                                        Flexible(
                                          child: Text(
                                            usernameUser,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: AppFond.username,
                                            ),
                                            overflow: TextOverflow.ellipsis, // Recortar con puntos suspensivos si es demasiado largo
                                            maxLines: 1, // Limitar a una sola línea
                                            textScaleFactor: 1.0,
                                          ),
                                        ),
                                        const SizedBox(width: 4), // Espacio entre el nombre y el ícono de verificación
                                        if (isVerified)
                                          const Icon(
                                            CupertinoIcons.checkmark_seal_fill,
                                            size: AppFond.iconVerified,
                                            color: AppColors.primaryBlue, // Cambia el color según prefieras
                                          ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            // Fecha
                            Text(
                              _formatDate(createdAt),
                              style: const TextStyle(
                                color: AppColors.grey,
                                fontSize: AppFond.date,
                              ),
                              textScaleFactor: 1.0,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              _buildBodyText(context, body),
              // Agregar el PostWidget interno
              PostWidgetInternal(
                usernameUser: usernameUserRepost,
                profilePhotoUser: profilePhotoUserRepost,
                createdAt: createdAtRepost,
                mediaUrls: mediaUrlsRepost,
                body: bodyRepost,
                onTap: () {
                  onPostTap!();
                },
                isVerified: isVerifiedRepost,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// PostWidget interno simplificado
class PostWidgetInternal extends StatelessWidget {
  final String usernameUser;
  final String? profilePhotoUser;
  final DateTime createdAt;
  final String? body;
  final List<String>? mediaUrls;
  final VoidCallback onTap;
  final VoidCallback? onProfileTap;
  final Color? color;
  final EdgeInsetsGeometry? margin;
  final double avatarSize;
  final double iconSize;
  final bool isVerified;

  PostWidgetInternal({
    Key? key,
    required this.usernameUser,
    this.profilePhotoUser,
    required this.createdAt,
    this.body,
    this.mediaUrls,
    required this.onTap,
    this.onProfileTap,
    this.color,
    this.margin,
    this.avatarSize = 25.0,
    this.iconSize = 15.0,
    this.isVerified = false
  }) : super(key: key);

  Future<void> _launchURL(String url) async {
    if (await canLaunch(url)) {
      await launch(url);
    } else {
      throw 'No se pudo abrir $url';
    }
  }

  // Función para convertir el cuerpo del texto en un RichText
  Widget _buildBodyText(BuildContext context, String? body) {
    if (body == null || body.isEmpty) return SizedBox.shrink();

    // Expresión regular para detectar URLs
    final RegExp urlRegex = RegExp(
      r'(?:(?:https?://|www\.)[^\s]+)', // Acepta http/https y www
      caseSensitive: false,
      multiLine: false,
    );

    final List<TextSpan> textSpans = [];
    final Iterable<RegExpMatch> matches = urlRegex.allMatches(body);
    int lastMatchEnd = 0;

    for (final match in matches) {
      // Texto antes de la URL
      if (match.start > lastMatchEnd) {
        textSpans.add(TextSpan(
          text: body.substring(lastMatchEnd, match.start),
          style: const TextStyle(color: Colors.black, fontSize: AppFond.body), // Estilo del texto normal
        ));
      }
      // Texto de la URL
      final String url = match.group(0)!;
      textSpans.add(TextSpan(
        text: url,
        style: const TextStyle(
          color: AppColors.primaryBlue, // Color azul para subrayar
          decoration: TextDecoration.underline, // Subrayar el texto
        ),
        recognizer: TapGestureRecognizer() // Hacer clic en la URL
          ..onTap = () => _launchURL(url),
      ));
      lastMatchEnd = match.end;
    }
    // Texto después de la última URL
    if (lastMatchEnd < body.length) {
      textSpans.add(TextSpan(
        text: body.substring(lastMatchEnd),
        style: const TextStyle(color: Colors.black, fontSize: AppFond.body), // Estilo del texto normal
      ));
    }

    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 5),
      child: MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),
        child: RichText(
          text: TextSpan(
            children: textSpans,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: margin ?? const EdgeInsets.only(
          left: 0,
          right: 0,
          top: 16.0,
          bottom: 16.0,
        ),
        padding:const EdgeInsets.all(12.0),
        decoration: BoxDecoration(
          color: color ?? AppColors.whiteapp,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.whiteapp, // Color del borde
            width: 1, // Grosor del borde
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ProfileAvatar(
                  imageProvider: profilePhotoUser != null && profilePhotoUser!.isNotEmpty
                      ? NetworkImage(profilePhotoUser!)
                      : null,
                  avatarSize: avatarSize,
                  iconSize: iconSize,
                  onPressed: onProfileTap,
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween, // Distribuye espacio entre el nombre y el icono
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            constraints: const BoxConstraints(maxWidth: 230),
                            child: MediaQuery(
                              data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  Flexible(
                                    child: Text(
                                      usernameUser,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: AppFond.username,
                                      ),
                                      overflow: TextOverflow.ellipsis, // Recortar con puntos suspensivos si es demasiado largo
                                      maxLines: 1, // Limitar a una sola línea
                                    ),
                                  ),
                                  const SizedBox(width: 4), // Espacio entre el nombre y el ícono de verificación
                                  if (isVerified)
                                    const Icon(
                                      CupertinoIcons.checkmark_seal_fill,
                                      size: AppFond.iconVerified,
                                      color: AppColors.primaryBlue, // Cambia el color según prefieras
                                    ),
                                ],
                              ),
                            ),
                          ),
                          MediaQuery(
                            data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),
                            child: Text(
                              _formatDate(createdAt),
                              style: const TextStyle(
                                color: AppColors.grey,
                                fontSize: AppFond.date,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (mediaUrls != null && mediaUrls!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: MediaCarousel(mediaUrls: mediaUrls!),
              ),
            _buildBodyText(context, body),
          ],
        ),
      ),
    );
  }
}

class CommentSimpleWidget extends StatelessWidget {
  final String usernameUser;
  final String? profilePhotoUser;
  final DateTime createdAt;
  final String? body;
  final String? mediaUrl;
  final VoidCallback? onProfileTap;
  final VoidCallback? onCommentTap;
  final bool isVerified;

  CommentSimpleWidget({
    Key? key,
    required this.usernameUser,
    required this.createdAt,
    this.profilePhotoUser,
    this.body,
    this.mediaUrl,
    this.onProfileTap,
    this.onCommentTap,
    this.isVerified = false,
  }) : super(key: key);

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inSeconds < 60) {
      return '${difference.inSeconds} s'; // Segundos
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes} min'; // Minutos
    } else if (difference.inHours < 24) {
      return '${difference.inHours} h'; // Horas
    } else if (difference.inDays < 7) {
      return '${difference.inDays} d'; // Días (1 d, 2 d, ..., 7 d)
    } else {
      final weeks = (difference.inDays / 7).floor();
      return '$weeks sem'; // Semanas
    }
  }

    Future<void> _launchURL(String url) async {
    if (await canLaunch(url)) {
      await launch(url);
    } else {
      throw 'No se pudo abrir $url';
    }
  }

  // Función para convertir el cuerpo del texto en un RichText
  Widget _buildBodyText(BuildContext context, String? body) {
    if (body == null || body.isEmpty) return SizedBox.shrink();

    // Expresión regular para detectar URLs
    final RegExp urlRegex = RegExp(
      r'(?:(?:https?://|www\.)[^\s]+)', // Acepta http/https y www
      caseSensitive: false,
      multiLine: false,
    );

    final List<TextSpan> textSpans = [];
    final Iterable<RegExpMatch> matches = urlRegex.allMatches(body);
    int lastMatchEnd = 0;

    for (final match in matches) {
      // Texto antes de la URL
      if (match.start > lastMatchEnd) {
        textSpans.add(TextSpan(
          text: body.substring(lastMatchEnd, match.start),
          style: const TextStyle(color: Colors.black, fontSize: AppFond.body), // Estilo del texto normal
        ));
      }
      // Texto de la URL
      final String url = match.group(0)!;
      textSpans.add(TextSpan(
        text: url,
        style: const TextStyle(
          color: AppColors.primaryBlue, // Color azul para subrayar
          decoration: TextDecoration.underline, // Subrayar el texto
        ),
        recognizer: TapGestureRecognizer() // Hacer clic en la URL
          ..onTap = () => _launchURL(url),
      ));
      lastMatchEnd = match.end;
    }
    // Texto después de la última URL
    if (lastMatchEnd < body.length) {
      textSpans.add(TextSpan(
        text: body.substring(lastMatchEnd),
        style: const TextStyle(color: Colors.black, fontSize: AppFond.body), // Estilo del texto normal
      ));
    }

    return MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),
        child: RichText(
          text: TextSpan(
            children: textSpans,
          ),
        ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const double mediaHeight = 250.0;
    const double mediaWidth = double.infinity;
    return GestureDetector(
      onTap: onCommentTap,
      child: Stack(
        children: [
          Container(
            margin: const EdgeInsets.only(
              left: 56.0,
              right: 16.0,
              top: 8.0,
              bottom: 8.0,
            ),
            padding:
                const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
            decoration: BoxDecoration(
              color: AppColors.greyLigth,
              borderRadius: BorderRadius.circular(25.0),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Contenedor que incluye el nombre de usuario y el ícono de verificación
                    Row(
                      children: [
                        MediaQuery(
                          data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),
                          child: Text(
                            usernameUser,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: AppFond.username,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 4),
                        if (isVerified)
                          const Icon(
                            CupertinoIcons.checkmark_seal_fill,
                            size: AppFond.iconVerified,
                            color: AppColors.primaryBlue,
                          ),
                      ],
                    ),
                    const Spacer(), // Espacio entre el nombre de usuario y la fecha
                    // Aquí añadimos la fecha formateada
                    MediaQuery(
                      data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),
                      child: Text(
                        _formatDate(createdAt),
                        style: const TextStyle(
                          color: AppColors.grey,
                          fontSize: AppFond.date,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10.0),
                  if (mediaUrl != null) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(15),
                      child: GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  FullScreenImage(imageUrl: mediaUrl!),
                            ),
                          );
                        },
                        child: SizedBox(
                          height: mediaHeight,
                          width: mediaWidth,
                          child: Image.network(
                            mediaUrl!,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ),
                  ],
                  if (mediaUrl != null) const SizedBox(height: 10.0),
                  _buildBodyText(context, body),
                  if (body != null && body != '')
                    const SizedBox(height: 10),
                  ],
            ),
          ),
          Positioned(
            left: 8.0,
            top: 8.0,
            child: Container(
              width: 40.0,
              height: 40.0,
              child: ProfileAvatar(
                imageProvider:
                    profilePhotoUser != null && profilePhotoUser!.isNotEmpty
                        ? NetworkImage(profilePhotoUser!)
                        : null,
                avatarSize: 40.0,
                showBorder: true,
                onPressed: onProfileTap,
              ),
            ),
          ),
        ],
      )
    );
  }
}

class ReportUserWidget extends StatelessWidget {
  final String usernameUser;
  final String? profilePhotoUser;
  final DateTime createdAt;
  final String observation;
  final String report;
  final VoidCallback? onProfileTap;
  final bool isVerified;

  ReportUserWidget({
    Key? key,
    required this.usernameUser,
    required this.createdAt,
    this.profilePhotoUser,
    required this.observation,
    required this.report,
    this.onProfileTap,
    this.isVerified = false,
  }) : super(key: key);

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inSeconds < 60) {
      return '${difference.inSeconds} s'; // Segundos
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes} min'; // Minutos
    } else if (difference.inHours < 24) {
      return '${difference.inHours} h'; // Horas
    } else if (difference.inDays < 7) {
      return '${difference.inDays} d'; // Días (1 d, 2 d, ..., 7 d)
    } else {
      final weeks = (difference.inDays / 7).floor();
      return '$weeks sem'; // Semanas
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      child: Stack(
        children: [
          Container(
            margin: const EdgeInsets.only(
              left: 58.0,
              right: 16.0,
              top: 8.0,
              bottom: 8.0,
            ),
            padding:
                const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
            decoration: BoxDecoration(
              color: AppColors.greyLigth,
              borderRadius: BorderRadius.circular(25.0),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          MediaQuery(
                          data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),
                          child: Text(
                            usernameUser,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: AppFond.username,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 4),
                        if (isVerified)
                          const Icon(
                            CupertinoIcons.checkmark_seal_fill,
                            size: AppFond.iconVerified,
                            color: AppColors.primaryBlue,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8.0),
                    MediaQuery(
                      data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),
                      child: Text(
                        _formatDate(createdAt),
                        style: const TextStyle(
                          color: AppColors.grey,
                          fontSize: AppFond.date,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10.0),
                Text(
                  'Reporto ${report} por:', // Manejo de caso nulo
                  style: const TextStyle(
                    fontSize: AppFond.body,
                    fontStyle: FontStyle.italic,
                  ),
                  textScaleFactor: 1.0
                ),
                const SizedBox(height: 10.0),
                Text(
                  observation,
                  style: const TextStyle(
                    fontSize: AppFond.body,
                    fontWeight: FontWeight.w800,
                    color: AppColors.errorRed,
                  ),
                  textScaleFactor: 1.0
                ),
              ],
            ),
          ),
          Positioned(
            left: 8.0,
            top: 8.0,
            child: Container(
              width: 40.0,
              height: 40.0,
              child: ProfileAvatar(
                imageProvider:
                    profilePhotoUser != null && profilePhotoUser!.isNotEmpty
                        ? NetworkImage(profilePhotoUser!)
                        : null,
                avatarSize: AppFond.avatarSize,
                showBorder: true,
                onPressed: onProfileTap,
              ),
            ),
          ),
        ],
      ),
    );
  }
}


