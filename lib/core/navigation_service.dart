import 'dart:async';

import 'package:flutter/material.dart';
import 'package:genie_mobile/ui/screens/signup_screen.dart';
import 'package:genie_mobile/ui/screens/login_screen.dart';
import 'package:genie_mobile/ui/screens/welcome_screen.dart';
import 'package:genie_mobile/ui/screens/settings_profile_screen.dart';
import 'package:genie_mobile/ui/screens/forgot_password_screen.dart';
import 'package:genie_mobile/ui/screens/reset_password_screen.dart';
import 'package:genie_mobile/ui/screens/change_password_screen.dart';
import 'package:genie_mobile/ui/screens/edit_profile_screen.dart';
import 'package:genie_mobile/features/saves/presentation/my_saves_page.dart';
import 'package:genie_mobile/features/collections/screens/collection_items_list_screen.dart';
import 'package:genie_mobile/features/saves/presentation/search/search_page.dart';
import 'package:genie_mobile/features/saves/domain/models/collection.dart';
import 'package:genie_mobile/features/collections/screens/collection_detail_screen.dart';
import 'package:genie_mobile/features/collections/screens/empty_collection_list_screen.dart';
import 'package:genie_mobile/features/products/screens/product_detail_screen.dart';
import 'package:genie_mobile/features/products/screens/edit_product_screen.dart';
import 'package:genie_mobile/features/collections/services/collection_service.dart';
import 'package:genie_mobile/features/links/screens/add_new_link_screen.dart';

class NavigationService {
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  static BuildContext? get currentContext => navigatorKey.currentContext;

  static Future<dynamic> navigateTo(String routeName, {Object? arguments}) {
    return navigatorKey.currentState!
        .pushNamed(routeName, arguments: arguments);
  }

  static Future<dynamic> navigateAndReplace(
    String routeName, {
    Object? arguments,
  }) {
    return navigatorKey.currentState!
        .pushReplacementNamed(routeName, arguments: arguments);
  }

  static Future<dynamic> navigateAndClear(
    String routeName, {
    Object? arguments,
  }) {
    return navigatorKey.currentState!.pushNamedAndRemoveUntil(
      routeName,
      (Route<dynamic> route) => false,
      arguments: arguments,
    );
  }

  static void goBack([dynamic result]) {
    navigatorKey.currentState!.pop(result);
  }

  static void goBackTo(String routeName) {
    navigatorKey.currentState!.popUntil(ModalRoute.withName(routeName));
  }

  // Specific navigation methods
  static void navigateToSignup() {
    unawaited(navigateTo('/signup'));
  }

  static void navigateToLogin() {
    unawaited(navigateTo('/login'));
  }

  static void navigateToWelcome() {
    unawaited(navigateAndReplace('/welcome'));
  }

  static void navigateToHome() {
    // Redirect to My Saves instead of HomeScreen
    unawaited(navigateAndReplace('/saves'));
  }

  static void navigateToMySaves() {
    unawaited(navigateAndReplace('/saves'));
  }
}

class AppRoutes {
  static const String welcome = '/welcome';
  static const String signup = '/signup';
  static const String login = '/login';
  static const String home = '/home';
  static const String settings = '/settings';
  static const String forgotPassword = '/forgot-password';
  static const String resetPassword = '/reset-password';
  static const String changePassword = '/change-password';
  static const String editProfile = '/edit-profile';
  static const String saves = '/saves';
  static const String savesSearch = '/saves/search';
  static const String collection = '/collection';
  static const String list = '/list';
  static const String productDetail = '/product/:id';
  static const String editProduct = '/edit-product';
  static const String addNewLink = '/add-new-link';
}

class AppRouter {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.welcome:
        return MaterialPageRoute(
          builder: (_) => const WelcomeScreen(),
          settings: settings,
        );
      case AppRoutes.signup:
        return MaterialPageRoute(
          builder: (_) => const SignupScreen(),
          settings: settings,
        );
      case AppRoutes.login:
        return MaterialPageRoute(
          builder: (_) => const LoginScreen(),
          settings: settings,
        );
      case AppRoutes.home:
        // Redirect to My Saves instead of HomeScreen
        return MaterialPageRoute(
          builder: (_) => const MySavesPage(),
          settings: settings,
        );
      case AppRoutes.settings:
        return MaterialPageRoute(
          builder: (_) => const SettingsProfileScreen(),
          settings: settings,
        );
      case AppRoutes.forgotPassword:
        return MaterialPageRoute(
          builder: (_) => const ForgotPasswordScreen(),
          settings: settings,
        );
      case AppRoutes.resetPassword:
        // Extract token from arguments if passed
        final args = settings.arguments as Map<String, dynamic>?;
        final token = args?['token'] as String?;
        return MaterialPageRoute(
          builder: (_) => ResetPasswordScreen(resetToken: token),
          settings: settings,
        );
      case AppRoutes.changePassword:
        return MaterialPageRoute(
          builder: (_) => const ChangePasswordScreen(),
          settings: settings,
        );
      case AppRoutes.editProfile:
        return MaterialPageRoute(
          builder: (_) => const EditProfileScreen(),
          settings: settings,
          fullscreenDialog: true,
        );
      case AppRoutes.saves:
        return MaterialPageRoute(
          builder: (_) => const MySavesPage(),
          settings: settings,
        );
      case AppRoutes.savesSearch:
        return MaterialPageRoute(
          builder: (_) => const SearchCollectionsPage(),
          settings: settings,
        );
      case AppRoutes.collection:
        final args = settings.arguments as Map<String, dynamic>?;
        final collection = args?['collection'] as CollectionSection?;
        if (collection == null) {
          return MaterialPageRoute(
            builder: (_) => const WelcomeScreen(),
            settings: settings,
          );
        }
        if (collection.lists.isEmpty) {
          return MaterialPageRoute(
            builder: (_) => EmptyCollectionListScreen(collection: collection),
            settings: settings,
          );
        }
        return MaterialPageRoute(
          builder: (_) => CollectionDetailScreen(collection: collection),
          settings: settings,
        );
      case AppRoutes.list:
        final args = settings.arguments as Map<String, dynamic>?;
        final list = args?['list'] as SavedListCard?;
        final collectionId = args?['collectionId'] as String? ?? '';
        if (list == null) {
          return MaterialPageRoute(
            builder: (_) => const WelcomeScreen(),
            settings: settings,
          );
        }
        return MaterialPageRoute(
          builder: (_) => CollectionItemsListScreen(
            list: list,
            collectionId: collectionId,
          ),
          settings: settings,
        );
      case AppRoutes.productDetail:
        final args = settings.arguments as Map<String, dynamic>?;
        final productId = args?['productId'] as String? ??
            (settings.name?.split('/').last ?? '');
        return MaterialPageRoute(
          builder: (_) => ProductDetailScreen(
            productId: productId,
            collectionId: args?['collectionId'] as String?,
            listId: args?['listId'] as String?,
          ),
          settings: settings,
        );
      case AppRoutes.editProduct:
        final args = settings.arguments as Map<String, dynamic>?;
        final product = args?['product'] as CollectionItem?;
        if (product == null) {
          return MaterialPageRoute(
            builder: (_) => const WelcomeScreen(),
            settings: settings,
          );
        }
        return MaterialPageRoute(
          builder: (_) => EditProductScreen(product: product),
          settings: settings,
          fullscreenDialog: true,
        );
      case AppRoutes.addNewLink:
        return MaterialPageRoute(
          builder: (_) => const AddNewLinkScreen(),
          settings: settings,
        );
      default:
        return MaterialPageRoute(
          builder: (_) => const WelcomeScreen(),
          settings: settings,
        );
    }
  }
}
