import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../presentation/admin/add_product_screen.dart';
import '../../presentation/admin/admin_dashboard_screen.dart';
import '../../presentation/admin/admin_products_screen.dart';
import '../../presentation/auth/login_screen.dart';
import '../../presentation/auth/signup_screen.dart';
import '../../presentation/cart/cart_screen.dart';
import '../../presentation/categories/categories_screen.dart';
import '../../presentation/home/home_screen.dart';
import '../../presentation/notifications/notifications_screen.dart';
import '../../presentation/orders/orders_screen.dart';
import '../../presentation/products/product_detail_screen.dart';
import '../../presentation/products/products_screen.dart';
import '../../core/models/product_args.dart';
import '../../presentation/profile/profile_screen.dart';
import '../../presentation/settings/settings_screen.dart';
import '../../presentation/splash/splash_screen.dart';
import '../../presentation/wishlist/wishlist_screen.dart';
import '../../widgets/main_shell.dart';

// ── Route paths ────────────────────────────────────────────────────────────────

abstract final class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String home = '/home';
  static const String categories = '/categories';
  static const String products = '/products';
  static const String cart = '/cart';
  static const String wishlist = '/wishlist';
  static const String orders = '/orders';
  static const String profile = '/profile';
  static const String settings = '/settings';
  static const String notifications = '/notifications';
  static const String productDetail = '/product-detail';
  static const String adminDashboard = '/admin';
  static const String adminProducts = '/admin/products';
  static const String addProduct = '/admin/products/add';
}

// ── Auth change notifier ───────────────────────────────────────────────────────

class _AuthRefreshNotifier extends ChangeNotifier {
  _AuthRefreshNotifier() {
    _sub = FirebaseAuth.instance.authStateChanges().listen((_) => notifyListeners());
  }

  late final StreamSubscription<User?> _sub;

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}

// ── Router provider ────────────────────────────────────────────────────────────

final routerProvider = Provider<GoRouter>((ref) {
  final notifier = _AuthRefreshNotifier();
  ref.onDispose(notifier.dispose);

  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: notifier,
    redirect: (context, state) {
      final isAuthenticated = FirebaseAuth.instance.currentUser != null;
      final loc = state.uri.path;

      if (loc == AppRoutes.splash) return null;

      const publicRoutes = {AppRoutes.login, AppRoutes.signup};
      final isPublic = publicRoutes.contains(loc);

      if (!isAuthenticated && !isPublic) return AppRoutes.login;
      if (isAuthenticated && isPublic) return AppRoutes.home;

      return null;
    },
    routes: [
      // ── Public / unauthenticated ──────────────────────────────────────────
      GoRoute(path: AppRoutes.splash, builder: (_, _) => const SplashScreen()),
      GoRoute(path: AppRoutes.login, builder: (_, _) => const LoginScreen()),
      GoRoute(path: AppRoutes.signup, builder: (_, _) => const SignupScreen()),

      // ── Main shell (bottom nav tabs) ──────────────────────────────────────
      ShellRoute(
        builder: (_, _, child) => MainShell(child: child),
        routes: [
          GoRoute(path: AppRoutes.home, builder: (_, _) => const HomeScreen()),
          GoRoute(path: AppRoutes.categories, builder: (_, _) => const CategoriesScreen()),
          GoRoute(path: AppRoutes.cart, builder: (_, _) => const CartScreen()),
          GoRoute(path: AppRoutes.wishlist, builder: (_, _) => const WishlistScreen()),
          GoRoute(path: AppRoutes.profile, builder: (_, _) => const ProfileScreen()),
        ],
      ),

      // ── Secondary screens (no bottom nav) ─────────────────────────────────
      GoRoute(path: AppRoutes.products, builder: (_, _) => const ProductsScreen()),
      GoRoute(path: AppRoutes.orders, builder: (_, _) => const OrdersScreen()),
      GoRoute(path: AppRoutes.settings, builder: (_, _) => const SettingsScreen()),
      GoRoute(path: AppRoutes.notifications, builder: (_, _) => const NotificationsScreen()),
      GoRoute(
        path: AppRoutes.productDetail,
        builder: (_, state) =>
            ProductDetailScreen(args: state.extra as ProductArgs),
      ),
      GoRoute(
        path: AppRoutes.adminDashboard,
        builder: (_, _) => const AdminDashboardScreen(),
      ),
      GoRoute(
        path: AppRoutes.adminProducts,
        builder: (_, _) => const AdminProductsScreen(),
      ),
      GoRoute(
        path: AppRoutes.addProduct,
        builder: (_, state) =>
            AddProductScreen(editProduct: state.extra as Map<String, dynamic>?),
      ),
    ],
  );
});
