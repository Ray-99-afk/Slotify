import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../services/auth_service.dart';
import '../ui/auth/welcome_screen.dart';
import '../ui/auth/login_screen.dart';
import '../ui/auth/splash_screen.dart';

import '../ui/shared/maintenance_screen.dart';
import '../ui/auth/pending_approval_screen.dart';
import '../services/settings_service.dart';
import '../ui/admin/admin_dashboard.dart';
import '../ui/admin/shop_approval_screen.dart';
import '../ui/admin/user_management_screen.dart';
import '../ui/admin/content_management_screen.dart';
import '../ui/shared/notifications_screen.dart';
import '../ui/admin/complaints_screen.dart';
import '../ui/admin/settings_screen.dart';

import '../ui/shopkeeper/shopkeeper_dashboard.dart';
import '../ui/shopkeeper/calendar_screen.dart';
import '../ui/shopkeeper/services_screen.dart';
import '../ui/shopkeeper/staff_screen.dart';
import '../ui/shopkeeper/business_profile_screen.dart';
import '../ui/shopkeeper/shop_setup_wizard_screen.dart';
// Note: Other screens will be imported later as they are built.

import '../ui/customer/customer_home_screen.dart';
import '../ui/customer/shop_details_screen.dart';
import '../ui/customer/booking_wizard_screen.dart';
import '../ui/customer/customer_appointments_screen.dart';
import '../ui/customer/customer_favorites_screen.dart';
import '../ui/customer/customer_profile_screen.dart';
import '../ui/onboarding/onboarding_screen.dart';
import '../models/shop_model.dart';
import '../models/service_model.dart';

class AppRouter {
  static final router = GoRouter(
    initialLocation: '/onboarding',
    redirect: (context, state) {
      final authService = Provider.of<AuthService>(context, listen: false);
      final isLoggedIn = authService.isLoggedIn;
      final isLoggingIn =
          state.matchedLocation == '/login' ||
          state.matchedLocation == '/welcome' ||
          state.matchedLocation == '/splash' ||
          state.matchedLocation == '/onboarding';

      final settingsService = Provider.of<SettingsService>(context, listen: false);
      final isMaintenanceMode = settingsService.maintenanceMode;

      // Handle Maintenance Mode
      if (isMaintenanceMode && authService.appUser?.role != 'admin') {
        if (state.matchedLocation != '/maintenance') {
          return '/maintenance';
        }
        return null; // Let them stay on the maintenance screen
      }
      if (!isMaintenanceMode && state.matchedLocation == '/maintenance') {
        return '/welcome';
      }

      if (!isLoggedIn && !isLoggingIn) {
        return '/welcome';
      }

      if (isLoggedIn && isLoggingIn) {
        if (authService.appUser != null) {
          final role = authService.appUser!.role;
          if (role == 'admin') return '/admin';
          if (role == 'shopkeeper') return '/shopkeeper';
          return '/customer';
        }
        return '/loading';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/welcome',
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      // Dummy routes to be replaced with actual screens later
      GoRoute(
        path: '/loading',
        builder: (context, state) =>
            const Scaffold(body: Center(child: CircularProgressIndicator())),
      ),
      GoRoute(
        path: '/admin',
        builder: (context, state) => const AdminDashboard(),
      ),
      GoRoute(
        path: '/admin/approvals',
        builder: (context, state) => const ShopApprovalScreen(),
      ),
      GoRoute(
        path: '/admin/users',
        builder: (context, state) => const UserManagementScreen(),
      ),
      GoRoute(
        path: '/admin/content',
        builder: (context, state) => const ContentManagementScreen(),
      ),
      GoRoute(
        path: '/admin/complaints',
        builder: (context, state) => const ComplaintsScreen(),
      ),
      GoRoute(
        path: '/admin/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/shopkeeper',
        builder: (context, state) => const ShopkeeperDashboard(),
      ),
      GoRoute(
        path: '/shopkeeper/calendar',
        builder: (context, state) => const CalendarScreen(),
      ),
      GoRoute(
        path: '/shopkeeper/services',
        builder: (context, state) => const ServicesScreen(),
      ),
      GoRoute(
        path: '/shopkeeper/staff',
        builder: (context, state) => const StaffScreen(),
      ),
      GoRoute(
        path: '/shopkeeper/profile',
        builder: (context, state) => const BusinessProfileScreen(),
      ),
      GoRoute(
        path: '/shopkeeper/setup',
        builder: (context, state) => const ShopSetupWizardScreen(),
      ),
      GoRoute(
        path: '/customer',
        builder: (context, state) => const CustomerHomeScreen(),
      ),
      GoRoute(
        path: '/customer/shop',
        builder: (context, state) {
          final shop = state.extra as ShopModel?;
          if (shop == null) return const CustomerHomeScreen();
          return ShopDetailsScreen(shop: shop);
        },
      ),
      GoRoute(
        path: '/customer/book',
        builder: (context, state) {
          final data = state.extra as Map<String, dynamic>?;
          if (data == null) return const CustomerHomeScreen();
          final service = data['service'] as ServiceModel;
          final shop = data['shop'] as ShopModel;
          return BookingWizardScreen(service: service, shop: shop);
        },
      ),
      GoRoute(
        path: '/customer/appointments',
        builder: (context, state) => const CustomerAppointmentsScreen(),
      ),
      GoRoute(
        path: '/customer/favorites',
        builder: (context, state) => const CustomerFavoritesScreen(),
      ),
      GoRoute(
        path: '/customer/profile',
        builder: (context, state) => const CustomerProfileScreen(),
      ),
      GoRoute(
        path: '/notifications',
        builder: (context, state) {
          final role = state.extra as String? ?? 'Customer';
          return NotificationsScreen(role: role);
        },
      ),
      // Maintenance & Pending Approval
      GoRoute(
        path: '/maintenance',
        builder: (context, state) => const MaintenanceScreen(),
      ),
      GoRoute(
        path: '/pending_approval',
        builder: (context, state) => const PendingApprovalScreen(),
      ),
    ],
  );
}
