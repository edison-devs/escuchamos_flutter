import 'package:escuchamos_flutter/App/View/Admin/Report/ReportGrouped.dart';
import 'package:escuchamos_flutter/App/View/Admin/Report/Show/ShowReportComment.dart';
import 'package:escuchamos_flutter/App/View/Admin/Report/Show/ShowReportPost.dart';
import 'package:escuchamos_flutter/App/View/Comment/Show.dart';
import 'package:escuchamos_flutter/App/View/Post/NewPost.dart';
import 'package:escuchamos_flutter/App/View/Post/NewRepost.dart';
import 'package:escuchamos_flutter/App/View/Post/Show.dart';
import 'package:escuchamos_flutter/App/View/Admin/Report/NavigatorReport.dart';
import 'package:escuchamos_flutter/App/View/Post/ShowSimple.dart';
import 'package:escuchamos_flutter/App/View/Share/Show.dart';
import 'package:escuchamos_flutter/App/View/Story/Index.dart';
import 'package:escuchamos_flutter/App/View/Story/Show.dart';
import 'package:escuchamos_flutter/NoConnectionScreen.dart';
import 'package:flutter/material.dart';
import 'package:escuchamos_flutter/App/View/Auth/Login.dart';
import 'package:escuchamos_flutter/App/View/Auth/Register.dart';
import 'package:escuchamos_flutter/App/View/Auth/VerifyCodeView.dart';
import 'package:escuchamos_flutter/App/View/Auth/AccountRecovery/RecoverAccount.dart';
import 'package:escuchamos_flutter/App/View/Auth/AccountRecovery/AccountVerification.dart';
import 'package:escuchamos_flutter/App/View/Auth/AccountRecovery/ChangePassword.dart';
import 'package:escuchamos_flutter/App/View/Home.dart';
import 'package:escuchamos_flutter/App/View/AboutScreen.dart';
import 'package:escuchamos_flutter/App/View/SearchUser.dart';
import 'package:escuchamos_flutter/App/View/BaseNavigator.dart';
import 'package:escuchamos_flutter/App/View/User/Profile/EditProfile.dart';
import 'package:escuchamos_flutter/App/View/User/Profile/Profile.dart';
import 'package:escuchamos_flutter/App/View/User/Settings/Settings.dart';
import 'package:escuchamos_flutter/App/View/User/Settings/DeleteAccount.dart';
import 'package:escuchamos_flutter/App/View/User/Settings/AccountInformation.dart';
import 'package:escuchamos_flutter/App/View/User/Settings/Account/EditAccount.dart';
import 'package:escuchamos_flutter/App/View/User/Settings/Account/PhoneUpdate.dart';
import 'package:escuchamos_flutter/App/View/User/Settings/Account/EmailUpdate.dart';
import 'package:escuchamos_flutter/App/View/User/Settings/Account/CountryUpdate.dart';
import 'package:escuchamos_flutter/App/View/User/Settings/Delete/Delete.dart';
import 'package:escuchamos_flutter/App/View/User/Settings/ChangePassword.dart';
import 'package:escuchamos_flutter/App/View/User/Index.dart';
import 'package:escuchamos_flutter/App/View/Follow/SearchFollowers.dart';
import 'package:escuchamos_flutter/App/View/Follow/SearchFollowed.dart';
import 'package:escuchamos_flutter/App/View/Follow/NavigatorFollow.dart';
import 'package:escuchamos_flutter/App/View/Reaction/Index.dart';
import 'package:escuchamos_flutter/App/View/Comment/Index.dart';
import 'package:escuchamos_flutter/App/View/Comment/NestedComment.dart';
import 'package:escuchamos_flutter/App/View/Admin/Users/ManageUsersView.dart';
import 'package:escuchamos_flutter/App/View/Notifications/Index.dart';
import '';

class AppRoutes {
  static final routes = {
    // Pantallas de autenticación
    'login': (context) => Login(),
    'register': (context) => Register(),
    'no-connection': (context) => NoConnectionScreen(),
    'verify-code': (context) {
      final args = ModalRoute.of(context)!.settings.arguments as String;
      return VerifyCodeView(email: args);
    },
    'recover-account': (context) => RecoverAccount(),
    'account-verification': (context) {
      final args = ModalRoute.of(context)!.settings.arguments as String;
      return RecoverAccountVerification(email: args);
    },
    'change-password': (context) {
      final args = ModalRoute.of(context)!.settings.arguments as String;
      return RecoverAccountChangePassword(email: args);
    },

    //Pantalla Base

    'base': (context) => BaseNavigator(),

    // Pantallas principales
    'home': (context) => Home(),
    'about': (context) => AboutScreen(),
    'search': (context) => SearchView(),

    // Pantallas de perfil y configuración de usuario
    'edit-profile': (context) => EditProfile(),
    'profile': (context) {
      final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
      final showShares = args['showShares'] as bool; // Extrae el ID
      final userId = args['userId'] as int; // Extrae el ID
      return Profile(showShares: showShares, userId: userId); // Pásalo a la vista
    },

    'user-change-password': (context) => UserChangePassword(),
    'settings': (context) => Settings(),
    'delete-account': (context) => DeleteAccount(),
    'delete': (context) => Delete(),
    'account-information': (context) => AccountInformation(),
    'edit-account': (context) {
      final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
      final text = args['text'] as String;
      final label = args['label'] as String;
      final textChanged = args['textChanged'] as bool;
      final field = args['field'] as String;
      return EditAccount(text: text, label: label, textChanged: textChanged, field: field);
    },
    'phone-update': (context) => PhoneUpdate(),
    'country-update': (context) => CountryUpdate(),
    'email-update': (context) => EmailUpdate(),

    //Usuario
    'index-user': (context) => IndexUser(),

    'navigator-follow': (context) {
      final args =
          ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
      final initialTab = args['initialTab'] as String;
      final userId = args['userId'] as int;
      final highlightId = args['highlightId'] as int?;
      return NavigatorFollow(
        initialTab: initialTab, userId: userId, highlightId: highlightId,
      );
    },

    // pantalla de comentarios
    'index-comments': (context) {
      final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
      final postId = args['postId'] as int;
      final highlightId = args['highlightId'] as int?;
      final message = args['message'] as String?;
      return IndexComment(postId: postId, highlightId: highlightId, message: message);
    },

    'show-post': (context) {
      final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
      final id = args['id'] as int;
      return Show(id: id);
    },
  
    'nested-comments': (context) {
      final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;

        final commentId = args['commentId'] as int;
        final highlightId = args['highlight_id'] as int?;
        final message = args['message'] as String?;

        return NestedComments(
          commentId: commentId,
          highlightId: highlightId,
          message: message,
        );
    },

    'show-comment': (context){
      final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
      final commentId = args['commentId'] as int;
      return ShowComment(commentId: commentId);
    },


    'index-reactions': (context) {
      final args =
          ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
      final model = args['model'] as String;
      final objectId = args['objectId'] as int;
      final highlightId = args['highlightId'] as int?;
      final appBar = args['appBar'] as String;

      return IndexReactions(
        model: model,
        objectId: objectId,
        appBar: appBar,
        highlightId: highlightId,
      );
    },


    'new-post': (context) => NewPost(),

    'new-repost': (context) {
      final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
      final postId = args['postId'] as int;
      return NewRepost(postId: postId);
    },

    'show-simple-post': (context){
      final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
      final postId = args['postId'] as int;
      return ShowSimplePost(postId: postId);
    },

    'show-share': (context) {
      final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
      final id = args['id'] as int;
      return ShowShare(id: id);
    },

    'show-story': (context) {
      final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
      final userId = args['userId'] as int;
      return ShowStory(userId: userId);
    },

    'index-stories': (context) {
      final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
      final page = args['page'] as int;
      return IndexStory(page: page);
    },

    //admin
    'navigator-report': (context){
      final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
      final initialTab = args['initialTab'] as String;
      return  NavigatorReport(initialTab: initialTab);
    },

    'manage-users-view': (context) => ManageUsersView(),

    'content-moderation': (context) => IndexReportGrouped(),

    //show
    'show-report-comment': (context){
      final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
      final commentId = args['commentId'] as int;
      return ShowReportComment(commentId: commentId);
    },

    'show-report-post': (context){
      final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
      final postId = args['postId'] as int;
      return ShowReportPost(postId: postId);
    },

    //pantalla de comentarios
    'notifications': (context) => IndexNotifications(),
  };
}
